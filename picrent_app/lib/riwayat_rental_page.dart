import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

/// Halaman riwayat rental PicRent.
///
/// Pemanggilan contoh:
/// RiwayatRentalPage(
///   email: emailUserLogin,
///   phone: nomorHpUserLogin,
/// )
///
/// Pastikan email/phone berasal dari akun yang sedang login.
class RiwayatRentalPage extends StatefulWidget {
  final String? email;
  final String? phone;

  /// Callback navigasi bottom bar:
  /// 0 = Home, 1 = Rental, 2 = Wishlist, 3 = Profile.
  final ValueChanged<int>? onNavigationSelected;

  const RiwayatRentalPage({
    super.key,
    this.email,
    this.phone,
    this.onNavigationSelected,
  });

  @override
  State<RiwayatRentalPage> createState() => _RiwayatRentalPageState();
}

class _RiwayatRentalPageState extends State<RiwayatRentalPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color lightPurple = Color(0xFFEDE6FF);
  static const Color pageBackground = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF211D32);
  static const Color textMuted = Color(0xFF89859E);

  late Future<List<Map<String, dynamic>>> _historyFuture;

  String get _apiUrl {
    if (kIsWeb) {
      return 'http://localhost/PicRent_App/picrent_app/api_riwayat_rental.php';
    }

    // Android Emulator. Untuk perangkat fisik, ganti dengan IP LAN komputer.
    return 'http://10.0.2.2/PicRent_App/picrent_app/api_riwayat_rental.php';
  }

  @override
  void initState() {
    super.initState();
    _historyFuture = _fetchHistory();
  }

  Future<List<Map<String, dynamic>>> _fetchHistory() async {
    final email = widget.email?.trim() ?? '';
    final phone = widget.phone?.trim() ?? '';

    if (email.isEmpty && phone.isEmpty) {
      throw Exception(
        'Identitas pengguna belum tersedia. Kirim email atau nomor HP akun yang sedang login.',
      );
    }

    final query = <String, String>{};
    if (email.isNotEmpty) query['email'] = email;
    if (phone.isNotEmpty) query['phone'] = phone;

    final uri = Uri.parse(_apiUrl).replace(
      queryParameters: {
        'action': 'history',
        ...query,
      },
    );

    final response = await http
        .get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Server mengembalikan kode ${response.statusCode}.');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons server tidak valid.');
    }

    if (decoded['success'] != true) {
      throw Exception(
        decoded['message']?.toString() ?? 'Gagal mengambil riwayat rental.',
      );
    }

    final rawData = decoded['data'];
    if (rawData is! List) return [];

    return rawData
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  Future<void> _refresh() async {
    setState(() {
      _historyFuture = _fetchHistory();
    });
    try {
      await _historyFuture;
    } catch (_) {
      // Error ditampilkan oleh FutureBuilder.
    }
  }

  String _rupiah(dynamic value) {
    final amount = int.tryParse(value?.toString() ?? '') ?? 0;
    final digits = amount.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      final remaining = digits.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }
    return 'Rp $buffer';
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) return '-';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
  }

  int _intValue(dynamic value) =>
      int.tryParse(value?.toString() ?? '') ?? 0;

  void _onBottomTap(int index) {
    if (index == 1) return;
    widget.onNavigationSelected?.call(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _historyFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: primary),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildError(snapshot.error.toString());
                  }

                  final items = snapshot.data ?? [];
                  if (items.isEmpty) return _buildEmpty();

                  return RefreshIndicator(
                    color: primary,
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      children: [
                        _buildSummary(items),
                        const SizedBox(height: 18),
                        const Text(
                          'Transaksi Saya',
                          style: TextStyle(
                            color: textDark,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...items.map(_buildRentalCard),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: lightPurple,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.camera_alt_rounded, color: primary),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rental Saya',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Daftar kamera dan lensa yang pernah kamu sewa',
                  style: TextStyle(color: textMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Muat ulang',
            onPressed: _refresh,
            icon: const Icon(Icons.refresh_rounded, color: primary),
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(List<Map<String, dynamic>> items) {
    final totalSpent = items.fold<int>(
      0,
      (sum, item) => sum + _intValue(item['total']),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7049EF), Color(0xFF8D70F4)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Rental Berhasil',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 6),
                Text(
                  '${items.length} Transaksi',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Total pembayaran',
                  style: TextStyle(color: Colors.white70, fontSize: 11),
                ),
                const SizedBox(height: 3),
                Text(
                  _rupiah(totalSpent),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: Colors.white,
              size: 32,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRentalCard(Map<String, dynamic> item) {
    final bookingCode = item['booking_code']?.toString() ?? '-';
    final cameraName = item['camera_name']?.toString() ?? 'Peralatan rental';
    final brand = item['camera_brand']?.toString() ?? '';
    final rentalDays = _intValue(item['rental_days']);
    final startDate = _formatDate(item['start_date']);
    final returnDate = _formatDate(item['return_date']);
    final paymentMethod = item['payment_method']?.toString() ?? '-';
    final paidAt = _formatDate(item['paid_at']);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFEDE9F7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF30205B).withOpacity(0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: lightPurple,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: primary,
                  size: 27,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cameraName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (brand.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        brand,
                        style: const TextStyle(
                          color: textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4F8EB),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'LUNAS',
                        style: TextStyle(
                          color: Color(0xFF19834A),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(height: 1, color: Color(0xFFF0EDF6)),
          const SizedBox(height: 13),
          _infoRow('Kode Booking', bookingCode),
          _infoRow('Tanggal Sewa', '$startDate – $returnDate'),
          _infoRow('Durasi', '$rentalDays hari'),
          _infoRow('Metode Pembayaran', paymentMethod),
          _infoRow('Tanggal Pembayaran', paidAt),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFF0EDF6)),
              ),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total Pembayaran',
                    style: TextStyle(color: textMuted, fontSize: 12),
                  ),
                ),
                Text(
                  _rupiah(item['total']),
                  style: const TextStyle(
                    color: primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: textMuted, fontSize: 12),
            ),
          ),
          const Text(
            ': ',
            style: TextStyle(color: textMuted, fontSize: 12),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: textDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: lightPurple,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: primary,
                size: 45,
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Belum Ada Riwayat Rental',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textDark,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'Kamera atau lensa yang sudah kamu bayar akan muncul di halaman ini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: textMuted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: primary,
              size: 55,
            ),
            const SizedBox(height: 15),
            const Text(
              'Riwayat Belum Bisa Dimuat',
              style: TextStyle(
                color: textDark,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.replaceFirst('Exception: ', ''),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textMuted,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFEDE6FF)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF30205B).withOpacity(0.07),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          _navItem(0, Icons.home_rounded, 'Home'),
          _navItem(1, Icons.camera_alt_rounded, 'Rental'),
          _navItem(2, Icons.favorite_rounded, 'Wishlist'),
          _navItem(3, Icons.person_rounded, 'Profile'),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = index == 1;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _onBottomTap(index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? lightPurple : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: selected ? primary : textMuted,
                size: 23,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: selected ? primary : textMuted,
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
