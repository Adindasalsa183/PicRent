import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'services/catalog_service.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:video_player/video_player.dart';

/// PicRent - Sewa Lensa
///
/// Alur: katalog -> detail -> checkout -> QRIS/tunai -> struk.
/// Seluruh foto katalog, detail, dan checkout menggunakan gambar lokal dari asset.
class SewaLensaPage extends StatefulWidget {
  final String? initialBrand;
  final String? email;
  final String? phone;
  final String? customerName;

  const SewaLensaPage({
    super.key,
    this.initialBrand,
    this.email,
    this.phone,
    this.customerName,
  });

  @override
  State<SewaLensaPage> createState() => _SewaLensaPageState();
}

class _SewaLensaPageState extends State<SewaLensaPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryLight = Color(0xFF8B6CFF);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color purpleBorder = Color(0xFFE5DDFB);
  static const Color background = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  String get _apiUrl => kIsWeb
      ? 'http://localhost/PicRent_App/picrent_app/api_booking.php'
      : 'http://10.0.2.2/PicRent_App/picrent_app/api_booking.php';

  late String _selectedMount;
  String _searchQuery = '';
  VideoPlayerController? _videoController;
  bool _videoReady = false;
  bool _videoMuted = true;

  final List<Map<String, dynamic>> _mounts = const [
    {'name': 'Semua', 'series': 'All Mounts', 'color': primary},
    {'name': 'Sony', 'series': 'E-Mount', 'color': Color(0xFF6038E8)},
    {'name': 'Canon', 'series': 'RF Series', 'color': Color(0xFFC62828)},
    {'name': 'FUJIFILM', 'series': 'X Series', 'color': Color(0xFF1F6391)},
    {'name': 'Nikon', 'series': 'Z Series', 'color': Color(0xFFB38600)},
  ];

  // Seluruh judul lensa disesuaikan persis dengan 6 file gambar di asset Anda
  final List<Map<String, dynamic>> _lenses = [
    {
      'name': 'Sony FE 24-70mm f/2.8 GM II',
      'brand': 'Sony',
      'mount': 'Sony E-Mount',
      'mountBrand': 'Sony',
      'category': 'Standard Zoom • G Master',
      'spec': 'Full-Frame • f/2.8 konstan • G Master',
      'description':
          'Lensa zoom standar profesional dengan ketajaman tinggi dan aperture f/2.8 konstan. Cocok untuk wedding, event, portrait, dan kebutuhan komersial.',
      'price': 250000,
      'rating': '4.9',
      'reviews': 28,
      'badge': 'Terlaris',
      'image': 'assets/images/sony_FE 24-70mm.jpg',
      'focal': '24-70mm',
      'aperture': 'f/2.8 konstan',
      'weight': '695 gram',
      'filter': '82mm',
      'includes': [
        'Unit Sony FE 24-70mm f/2.8 GM II',
        'Lens Hood original',
        'UV Filter',
        'Front & Rear Lens Cap',
        'Pouch / tas pelindung lensa',
      ],
      'usage': 'Wedding, Event, Portrait',
    },
    {
      'name': 'Sony FE 85mm f/1.4 GM',
      'brand': 'Sony',
      'mount': 'Sony E-Mount',
      'mountBrand': 'Sony',
      'category': 'Prime Bokeh • Portrait',
      'spec': 'Full-Frame • f/1.4 • G Master',
      'description':
          'Lensa prime portrait dengan bukaan besar f/1.4 untuk menghasilkan bokeh lembut dan subjek yang menonjol. Ideal untuk wisuda, portrait, dan pre-wedding.',
      'price': 210000,
      'rating': '4.8',
      'reviews': 22,
      'badge': 'Portrait',
      'image': 'assets/images/sony_FE 85mm.jpg',
      'focal': '85mm',
      'aperture': 'f/1.4',
      'weight': '820 gram',
      'filter': '77mm',
      'includes': [
        'Unit Sony FE 85mm f/1.4 GM',
        'Lens Hood original',
        'UV Filter',
        'Front & Rear Lens Cap',
        'Pouch / tas pelindung lensa',
      ],
      'usage': 'Wisuda & Pre-Wedding',
    },
    {
      'name': 'Canon RF 15-35mm f/2.8L IS USM',
      'brand': 'Canon',
      'mount': 'Canon RF',
      'mountBrand': 'Canon',
      'category': 'Wide Angle • Landscape',
      'spec': 'Full-Frame • f/2.8 • Image Stabilizer',
      'description':
          'Lensa ultra wide zoom untuk landscape, arsitektur, interior, dan dokumentasi event. Memiliki aperture f/2.8 konstan dan stabilisasi gambar.',
      'price': 230000,
      'rating': '4.8',
      'reviews': 17,
      'badge': 'Wide',
      'image': 'assets/images/canon_RF 15-35mm.jpg',
      'focal': '15-35mm',
      'aperture': 'f/2.8 konstan',
      'weight': '840 gram',
      'filter': '82mm',
      'includes': [
        'Unit Canon RF 15-35mm f/2.8L IS USM',
        'Lens Hood',
        'UV Filter',
        'Front & Rear Lens Cap',
        'Pouch / tas pelindung lensa',
      ],
      'usage': 'Landscape & Architecture',
    },
    {
      'name': 'Fujifilm XF 35mm f/1.4 R',
      'brand': 'FUJIFILM',
      'mount': 'Fujifilm X',
      'mountBrand': 'FUJIFILM',
      'category': 'Prime • Street Photography',
      'spec': 'APS-C • 35mm • f/1.4',
      'description':
          'Lensa prime ringan dengan karakter warna dan rendering khas Fujifilm. Cocok untuk street photography, portrait, dan pemotretan harian.',
      'price': 120000,
      'rating': '4.7',
      'reviews': 19,
      'badge': 'Compact',
      'image': 'assets/images/fujifilm_XF 35mm.jpg',
      'focal': '35mm',
      'aperture': 'f/1.4',
      'weight': '187 gram',
      'filter': '52mm',
      'includes': [
        'Unit Fujifilm XF 35mm f/1.4 R',
        'Lens Hood',
        'UV Filter',
        'Front & Rear Lens Cap',
        'Pouch / tas pelindung lensa',
      ],
      'usage': 'Street & Daily',
    },
    {
      'name': 'NIKKOR Z 70-200mm f/2.8 VR S',
      'brand': 'Nikon',
      'mount': 'Nikon Z',
      'mountBrand': 'Nikon',
      'category': 'Telephoto • S-Line',
      'spec': 'Full-Frame • f/2.8 • VR',
      'description':
          'Lensa telephoto profesional untuk olahraga, event, wildlife, dan portrait jarak jauh dengan aperture f/2.8 konstan.',
      'price': 275000,
      'rating': '4.9',
      'reviews': 15,
      'badge': 'Telephoto',
      'image': 'assets/images/nikkor z 70-200mm.jpg',
      'focal': '70-200mm',
      'aperture': 'f/2.8 konstan',
      'weight': '1360 gram',
      'filter': '77mm',
      'includes': [
        'Unit NIKKOR Z 70-200mm f/2.8 VR S',
        'Lens Hood',
        'UV Filter',
        'Front & Rear Lens Cap',
        'Pouch / tas pelindung lensa',
      ],
      'usage': 'Sport & Event',
    },
    {
      'name': 'Canon RF 24-70mm f/2.8L IS USM',
      'brand': 'Canon',
      'mount': 'Canon RF',
      'mountBrand': 'Canon',
      'category': 'Standard Zoom • L Series',
      'spec': 'Full-Frame • f/2.8 • IS',
      'description':
          'Lensa zoom serbaguna seri L untuk kebutuhan foto dan video profesional, mulai dari dokumentasi, wedding, hingga komersial.',
      'price': 240000,
      'rating': '4.8',
      'reviews': 13,
      'badge': 'Professional',
      'image': 'assets/images/canon_RF 24-70mm.jpg',
      'focal': '24-70mm',
      'aperture': 'f/2.8 konstan',
      'weight': '900 gram',
      'filter': '82mm',
      'includes': [
        'Unit Canon RF 24-70mm f/2.8L IS USM',
        'Lens Hood',
        'UV Filter',
        'Front & Rear Lens Cap',
        'Pouch / tas pelindung lensa',
      ],
      'usage': 'Wedding & Commercial',
    },
  ];

  List<Map<String, dynamic>> get _filteredLenses {
    final query = _searchQuery.trim().toLowerCase();
    return _lenses.where((lens) {
      final mountMatches =
          _selectedMount == 'Semua' || lens['mountBrand'] == _selectedMount;
      final searchMatches = query.isEmpty ||
          lens['name'].toString().toLowerCase().contains(query) ||
          lens['brand'].toString().toLowerCase().contains(query) ||
          lens['mount'].toString().toLowerCase().contains(query) ||
          lens['category'].toString().toLowerCase().contains(query);
      return mountMatches && searchMatches;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    const supportedBrands = ['Sony', 'Canon', 'FUJIFILM', 'Nikon'];
    _selectedMount = supportedBrands.contains(widget.initialBrand)
        ? widget.initialBrand!
        : 'Semua';
    _loadAdminCatalog();
    _initPromoVideo();
  }

  Future<void> _loadAdminCatalog() async {
    try {
      final rows = await CatalogService().getItems('LENSA');
      if (!mounted || rows.isEmpty) return;
      setState(() {
        for (final row in rows) {
          _lenses.removeWhere((e) => e['id'] == row['id']);
          _lenses.add({
            ...row,
            'mount': row['mount'] ?? '',
            'mountBrand': row['brand'] ?? '',
            'category': row['category'] ?? 'Lensa',
            'spec': row['spec'] ?? '',
            'rating': row['rating'] ?? '5.0',
            'reviews': row['reviews'] ?? 0,
            'badge': row['badge'] ?? 'Baru',
            'focal': row['focal'] ?? '',
            'aperture': row['aperture'] ?? '',
            'weight': row['weight'] ?? '',
            'filter': row['filter'] ?? '',
            'includes': row['includes'] ?? ['Unit lensa', 'Lens cap', 'Pouch'],
            'usage': row['usage'] ?? row['category'] ?? 'Fotografi',
          });
        }
      });
    } catch (e) { debugPrint('Katalog lensa: $e'); }
  }

  Future<void> _initPromoVideo() async {
    const candidates = [
      'assets/videos/sewa_lensa_promo.mp4',
      'assets/videos/sewa_kamera_ad.mp4',
      'assets/videos/picrent_promo.mp4',
    ];
    for (final path in candidates) {
      final controller = VideoPlayerController.asset(path);
      try {
        await controller.initialize();
        await controller.setLooping(true);
        await controller.setVolume(0);
        await controller.play();
        if (!mounted) {
          await controller.dispose();
          return;
        }
        setState(() {
          _videoController = controller;
          _videoReady = true;
        });
        return;
      } catch (_) {
        await controller.dispose();
      }
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  String _rupiah(num amount) => _formatRupiah(amount.toInt());

  @override
  Widget build(BuildContext context) {
    final items = _filteredLenses;
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _header(context)),
            SliverToBoxAdapter(child: _promoBanner()),
            SliverToBoxAdapter(child: _mountSelector()),
            SliverToBoxAdapter(child: _searchField()),
            SliverToBoxAdapter(child: _catalogLabel()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
              sliver: items.isEmpty
                  ? const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: Text(
                            'Lensa dengan filter tersebut belum tersedia.',
                            style: TextStyle(color: textMuted, fontSize: 13),
                          ),
                        ),
                      ),
                    )
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _lensCard(items[index]),
                        ),
                        childCount: items.length,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 12,
        20,
        18,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF382078), Color(0xFF8060F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _circleButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.maybePop(context),
              ),
              const Spacer(),
              _brandMark(),
            ],
          ),
          const SizedBox(height: 26),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'PRIME & TELEZOOM LENSES',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: .6,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Sewa Lensa',
            style: TextStyle(
              color: Colors.white,
              fontSize: 29,
              fontWeight: FontWeight.w900,
              letterSpacing: -.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Lensa terawat, optik bersih, siap mendukung setiap momen.',
            style: TextStyle(color: Colors.white, fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  Widget _brandMark() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.camera_alt_rounded, color: primary, size: 19),
        ),
        const SizedBox(width: 7),
        const Text(
          'PicRent',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: -.3,
          ),
        ),
      ],
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.white.withValues(alpha: 0.20),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 46,
          height: 46,
          child: Icon(icon, color: Colors.white, size: 25),
        ),
      ),
    );
  }

  Widget _promoBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 205,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_videoReady && _videoController != null)
                FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: _videoController!.value.size.width,
                    height: _videoController!.value.size.height,
                    child: VideoPlayer(_videoController!),
                  ),
                )
              else
                _buildAssetImage(
                  'assets/images/sony_FE 24-70mm.jpg',
                  fit: BoxFit.cover,
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x22000000), Color(0xCC19172A)],
                  ),
                ),
              ),
              Positioned(
                left: 14,
                top: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '🔥 PROMO LENSA • DISKON 10%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              if (_videoReady && _videoController != null)
                Positioned(
                  right: 12,
                  top: 10,
                  child: Row(
                    children: [
                      _videoButton(
                        icon: _videoMuted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        onTap: () async {
                          if (_videoController == null) return;
                          setState(() => _videoMuted = !_videoMuted);
                          await _videoController!
                              .setVolume(_videoMuted ? 0 : 1);
                        },
                      ),
                      const SizedBox(width: 7),
                      _videoButton(
                        icon: (_videoController?.value.isPlaying ?? false)
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        onTap: () {
                          if (_videoController == null) return;
                          setState(() {
                            _videoController!.value.isPlaying
                                ? _videoController!.pause()
                                : _videoController!.play();
                          });
                        },
                      ),
                    ],
                  ),
                ),
              const Positioned(
                left: 18,
                right: 18,
                bottom: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sewa Lensa 2 Hari, Diskon 10%!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Gunakan kode PICRENTPRO untuk semua lensa.',
                      style: TextStyle(color: Colors.white, fontSize: 11.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _videoButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _mountSelector() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilih Mount Lensa',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 94,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _mounts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = _mounts[index];
                final selected = _selectedMount == item['name'];
                final color = item['color'] as Color;
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(
                    () => _selectedMount = item['name'] as String,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 124,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? lavender : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? primary : purpleBorder,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['name'] as String,
                          maxLines: 1,
                          style: TextStyle(
                            color: selected ? primary : color,
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          item['series'] as String,
                          style: const TextStyle(
                            color: textMuted,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        decoration: InputDecoration(
          hintText: 'Cari lensa yang kamu inginkan...',
          prefixIcon: const Icon(Icons.search_rounded, color: primary),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: purpleBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: purpleBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _catalogLabel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          const Text(
            'Katalog Lensa',
            style: TextStyle(
              color: textDark,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            '${_filteredLenses.length} produk',
            style: const TextStyle(color: textMuted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _lensCard(Map<String, dynamic> lens) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LensDetailPage(
            lens: lens,
            email: widget.email,
            phone: widget.phone,
            customerName: widget.customerName,
            apiUrl: _apiUrl,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: purpleBorder),
          boxShadow: [
            BoxShadow(
              color: primaryDark.withValues(alpha: 0.035),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Stack(
                children: [
                  _buildAssetImage(
                    lens['image'] as String,
                    width: 118,
                    height: 126,
                    fit: BoxFit.cover,
                  ),
                  if (lens['badge'] != null)
                    Positioned(
                      top: 7,
                      left: 7,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: primaryDark.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          lens['badge'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${lens['brand']} • ${lens['mount']}',
                          style: const TextStyle(
                            color: primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const Icon(Icons.star_rounded,
                          color: Color(0xFFFFB547), size: 15),
                      Text(
                        lens['rating'].toString(),
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    lens['name'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textDark,
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    lens['spec'] as String,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: textMuted, fontSize: 10.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${_rupiah(lens['price'] as int)} /hari',
                    style: const TextStyle(
                      color: primary,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Detail',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DETAIL LENSA - STRUKTUR SAMA DENGAN CameraDetailPage
// ============================================================

class LensDetailPage extends StatefulWidget {
  final Map<String, dynamic> lens;
  final String? email;
  final String? phone;
  final String? customerName;
  final String apiUrl;

  const LensDetailPage({
    super.key,
    required this.lens,
    required this.apiUrl,
    this.email,
    this.phone,
    this.customerName,
  });

  @override
  State<LensDetailPage> createState() => _LensDetailPageState();
}

class _LensDetailPageState extends State<LensDetailPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color purpleBorder = Color(0xFFE5DDFB);
  static const Color background = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  int _days = 1;
  DateTime _startDate =
      DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));

  String _rupiah(int amount) => _formatRupiah(amount);

  @override
  Widget build(BuildContext context) {
    final lens = widget.lens;
    final total = (lens['price'] as int) * _days;
    final includes = List<String>.from(lens['includes'] as List);

    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 270,
            pinned: true,
            backgroundColor: primaryDark,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.black.withValues(alpha: 0.4),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.maybePop(context),
                  child: const Icon(Icons.arrow_back_rounded,
                      color: Colors.white),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _buildAssetImage(
                    lens['image'] as String,
                    fit: BoxFit.cover,
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Color(0xCC19172A),
                          Colors.transparent,
                          Color(0x55000000),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 18,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      runSpacing: 8,
                      children: [
                        _detailBadge('${lens['brand']} • ${lens['mount']}'),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded,
                                  color: Color(0xFFFFB547), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${lens['rating']} (${lens['reviews']} ulasan)',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 125),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lens['name'] as String,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                      letterSpacing: -.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.location_on_rounded,
                              size: 15, color: primary),
                          SizedBox(width: 4),
                          Text('Sidoarjo / Surabaya',
                              style: TextStyle(
                                  fontSize: 12, color: textMuted)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F9EE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Unit Ready Hari Ini',
                          style: TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    lens['description'] as String,
                    style: const TextStyle(
                        fontSize: 13, height: 1.55, color: textDark),
                  ),
                  const SizedBox(height: 22),
                  const Text('Spesifikasi Teknis',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: textDark)),
                  const SizedBox(height: 10),
                  _panel(
                    Column(
                      children: [
                        _specRow(Icons.camera_outlined, 'Focal Length',
                            lens['focal'].toString()),
                        const Divider(height: 18),
                        _specRow(Icons.blur_on_rounded, 'Aperture',
                            lens['aperture'].toString()),
                        const Divider(height: 18),
                        _specRow(Icons.settings_input_component_outlined,
                            'Lens Mount', lens['mount'].toString()),
                        const Divider(height: 18),
                        _specRow(Icons.filter_alt_outlined, 'Filter Size',
                            lens['filter'].toString()),
                        const Divider(height: 18),
                        _specRow(Icons.monitor_weight_outlined, 'Bobot Unit',
                            lens['weight'].toString()),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text('Kelengkapan dalam Paket Sewa',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: textDark)),
                  const SizedBox(height: 10),
                  _panel(
                    Column(
                      children: includes
                          .map(
                            (item) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle_rounded,
                                      color: primary, size: 18),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(item,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: textDark,
                                            fontWeight: FontWeight.w500)),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text('Syarat & Pengaturan Jadwal',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: textDark)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: lavender,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: purpleBorder),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_user_rounded,
                            color: primary, size: 22),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Jaminan Mudah: KTP / SIM Aktif',
                            style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: primaryDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _panel(
                    Column(
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Tanggal Pengambilan',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                            ),
                            TextButton.icon(
                              onPressed: _chooseStartDate,
                              icon: const Icon(Icons.calendar_today_rounded,
                                  size: 16, color: primary),
                              label: Text(_date(_startDate),
                                  style: const TextStyle(
                                      color: primary,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                        const Divider(height: 16),
                        Row(
                          children: [
                            const Expanded(
                              child: Text('Durasi Sewa (24 Jam/Hari)',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13)),
                            ),
                            IconButton(
                              onPressed: _days > 1
                                  ? () => setState(() => _days--)
                                  : null,
                              icon: const Icon(Icons.remove_circle_outline),
                              color: primary,
                            ),
                            Text('$_days Hari',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14)),
                            IconButton(
                              onPressed: _days < 30
                                  ? () => setState(() => _days++)
                                  : null,
                              icon: const Icon(Icons.add_circle_outline),
                              color: primary,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: purpleBorder)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        'Total $_days Hari • ${_rupiah(lens['price'] as int)}/hari',
                        style: const TextStyle(
                            fontSize: 10.5, color: textMuted)),
                    const SizedBox(height: 3),
                    Text(_rupiah(total),
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: primary)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LensPaymentPage(
                        lens: lens,
                        days: _days,
                        startDate: _startDate,
                        apiUrl: widget.apiUrl,
                        email: widget.email,
                        phone: widget.phone,
                        customerName: widget.customerName,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.shopping_bag_outlined, size: 19),
                label: const Text('Sewa Sekarang',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _chooseStartDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate.isBefore(today) ? today : _startDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 90)),
    );
    if (picked != null && mounted) setState(() => _startDate = picked);
  }

  Widget _detailBadge(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: primary, borderRadius: BorderRadius.circular(10)),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w800)),
      );

  Widget _panel(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: purpleBorder),
        ),
        child: child,
      );

  Widget _specRow(IconData icon, String label, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 96,
            child: Text(label,
                style: const TextStyle(fontSize: 12, color: textMuted)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: textDark)),
          ),
        ],
      );

  String _date(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

// ============================================================
// CHECKOUT / PEMBAYARAN - STRUKTUR SAMA DENGAN CameraPaymentPage
// ============================================================

class LensPaymentPage extends StatefulWidget {
  final Map<String, dynamic> lens;
  final int days;
  final DateTime startDate;
  final String apiUrl;
  final String? email;
  final String? phone;
  final String? customerName;

  const LensPaymentPage({
    super.key,
    required this.lens,
    required this.days,
    required this.startDate,
    required this.apiUrl,
    this.email,
    this.phone,
    this.customerName,
  });

  @override
  State<LensPaymentPage> createState() => _LensPaymentPageState();
}

class _LensPaymentPageState extends State<LensPaymentPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color purpleBorder = Color(0xFFE5DDFB);
  static const Color background = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  final _addressController = TextEditingController();
  final _promoController = TextEditingController();

  String _city = 'Sidoarjo';
  String _pickupTime = '09:00';
  String _paymentMethod = 'QRIS';
  bool _promoApplied = false;
  bool _agree = false;
  bool _isSaving = false;
  String? _promoMessage;

  static const Map<String, String> pickupAddresses = {
    'Sidoarjo': 'Jl. Kahuripan, Kahuripan, Sidoarjo, Jawa Timur',
    'Surabaya': 'Jl. Ketintang, Ketintang, Surabaya, Jawa Timur',
  };

  List<String> get _pickupTimes {
    final times = <String>[];
    for (int minute = 9 * 60; minute <= 21 * 60; minute += 30) {
      final hour = (minute ~/ 60).toString().padLeft(2, '0');
      final min = (minute % 60).toString().padLeft(2, '0');
      times.add('$hour:$min');
    }
    return times;
  }

  int get _subtotal => (widget.lens['price'] as int) * widget.days;
  int get _discount => _promoApplied ? (_subtotal * 10 ~/ 100) : 0;
  int get _total => _subtotal - _discount;
  DateTime get _returnDate => widget.startDate.add(Duration(days: widget.days));

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.customerName?.trim() ?? '');
    _phoneController = TextEditingController(text: widget.phone?.trim() ?? '');
    _emailController = TextEditingController(text: widget.email?.trim() ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  String _date(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  InputDecoration _input(String label, IconData icon, {String? hint}) =>
      InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: primary, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: purpleBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: purpleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
      );

  Widget _panel(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: purpleBorder),
          boxShadow: [
            BoxShadow(
              color: primaryDark.withValues(alpha: 0.035),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: child,
      );

  Widget _sectionTitle(String title, String subtitle) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(subtitle,
                style: const TextStyle(color: textMuted, fontSize: 11.5)),
          ],
        ),
      );

  Widget _priceRow(String label, int value,
          {bool bold = false, Color? color}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      color: color ?? textMuted,
                      fontSize: 12.5,
                      fontWeight:
                          bold ? FontWeight.w800 : FontWeight.w500)),
            ),
            Text(_formatRupiah(value),
                style: TextStyle(
                    color: color ?? textDark,
                    fontSize: 12.5,
                    fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
          ],
        ),
      );

  Widget _paymentOption({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final selected = _paymentMethod == value;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: selected ? lavender : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? primary : purpleBorder,
              width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: primary, size: 25),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: textDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 13)),
                  const SizedBox(height: 3),
                  Text(subtitle,
                      style: const TextStyle(color: textMuted, fontSize: 11)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? primary : textMuted,
            ),
          ],
        ),
      ),
    );
  }

  void _applyPromo() {
    final code = _promoController.text.trim().toUpperCase();
    setState(() {
      _promoApplied = code == 'PICRENTPRO';
      _promoMessage = _promoApplied
          ? 'Kode promo berhasil! Diskon 10% diterapkan.'
          : (code.isEmpty
              ? 'Masukkan kode promo terlebih dahulu.'
              : 'Kode promo tidak valid.');
    });
  }

  Future<void> _createBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Centang persetujuan terlebih dahulu.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final bookingCode = 'LN${DateTime.now().millisecondsSinceEpoch}';
    final booking = <String, dynamic>{
      'booking_code': bookingCode,
      'customer_name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'customer_address': _addressController.text.trim(),
      'camera_name': widget.lens['name'],
      'camera_brand': widget.lens['brand'],
      'item_type': 'LENSA',
      'item_name': widget.lens['name'],
      'item_brand': widget.lens['brand'],
      'lens_mount': widget.lens['mount'],
      'rental_days': widget.days,
      'start_date': _isoDate(widget.startDate),
      'return_date': _isoDate(_returnDate),
      'pickup_time': _pickupTime,
      'pickup_city': _city,
      'pickup_address': pickupAddresses[_city],
      'extra_battery': 0,
      'promo_code': _promoApplied ? 'PICRENTPRO' : '',
      'subtotal': _subtotal,
      'discount': _discount,
      'total': _total,
      'payment_method': _paymentMethod,
      'payment_status': 'MENUNGGU_PEMBAYARAN',
    };

    try {
      final response = await http
          .post(
            Uri.parse(widget.apiUrl),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'create_booking',
              'booking': booking,
            }),
          )
          .timeout(const Duration(seconds: 20));

      final decoded = jsonDecode(response.body);
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded is! Map ||
          decoded['success'] != true) {
        final message =
            decoded is Map ? decoded['message']?.toString() : null;
        throw Exception(message ?? 'Gagal menyimpan pesanan ke server.');
      }

      if (!mounted) return;
      setState(() => _isSaving = false);
      final savedCode = decoded['booking_code']?.toString() ?? bookingCode;

      if (_paymentMethod == 'QRIS') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LensQrisPage(
              bookingCode: savedCode,
              total: _total,
              apiUrl: widget.apiUrl,
              bookingInfo: booking,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => LensReceiptPage(
              bookingCode: savedCode,
              total: _total,
              apiUrl: widget.apiUrl,
              bookingInfo: booking,
              initialStatus: 'MENUNGGU_PEMBAYARAN',
            ),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Pesanan belum tersimpan. Periksa koneksi/API PHP. Detail: $error'),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lens = widget.lens;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Pembayaran Sewa Lensa',
            style: TextStyle(fontWeight: FontWeight.w800)),
        backgroundColor: background,
        foregroundColor: textDark,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: _smallBrand(),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            _panel(
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildAssetImage(
                      lens['image'] as String,
                      width: 82,
                      height: 82,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lens['name'].toString(),
                            style: const TextStyle(
                                color: textDark,
                                fontSize: 14,
                                fontWeight: FontWeight.w900)),
                        Text('${lens['brand']} • ${lens['mount']}',
                            style: const TextStyle(
                                color: textMuted, fontSize: 11)),
                        const SizedBox(height: 5),
                        Text(
                            '${_formatRupiah(lens['price'] as int)}/hari',
                            style: const TextStyle(
                                color: primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Data Penyewa',
                'Masukkan informasi yang dapat dihubungi.'),
            _panel(
              Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _input('Nama lengkap', Icons.person_outline,
                        hint: 'Nama sesuai identitas'),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Nama minimal 3 karakter.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _input('Nomor WhatsApp', Icons.phone_outlined,
                        hint: '081234567890'),
                    validator: (v) {
                      final digits = (v ?? '').replaceAll(RegExp(r'\D'), '');
                      return digits.length < 10 || digits.length > 15
                          ? 'Nomor WhatsApp tidak valid.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _input('Email', Icons.email_outlined,
                        hint: 'nama@email.com'),
                    validator: (v) => (v == null ||
                            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(v.trim()))
                        ? 'Email tidak valid.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    minLines: 2,
                    maxLines: 3,
                    decoration: _input('Alamat domisili', Icons.home_outlined,
                        hint: 'Alamat lengkap tempat tinggal'),
                    validator: (v) => (v == null || v.trim().length < 8)
                        ? 'Alamat domisili wajib diisi.'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Lokasi dan Jadwal Pengambilan',
                'Pilih cabang dan jam kedatangan. Toko buka pukul 09.00–21.00.'),
            _panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _city,
                    isExpanded: true,
                    decoration: _input(
                        'Kota / cabang pengambilan', Icons.location_city),
                    items: pickupAddresses.keys
                        .map((city) => DropdownMenuItem(
                            value: city, child: Text(city)))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _city = value ?? 'Sidoarjo'),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                        color: lavender,
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on, color: primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(pickupAddresses[_city]!,
                              style: const TextStyle(
                                  color: primaryDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  height: 1.4)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.calendar_month_outlined,
                          color: primary, size: 19),
                      const SizedBox(width: 8),
                      const Text('Tanggal pengambilan',
                          style: TextStyle(color: textMuted, fontSize: 12)),
                      const Spacer(),
                      Text(_date(widget.startDate),
                          style: const TextStyle(
                              color: textDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ],
                  ),
                  const Divider(height: 20, color: purpleBorder),
                  Row(
                    children: [
                      const Icon(Icons.access_time_rounded,
                          color: primary, size: 19),
                      const SizedBox(width: 8),
                      const Expanded(
                          child: Text('Jam pengambilan',
                              style: TextStyle(
                                  color: textMuted, fontSize: 12))),
                      SizedBox(
                        width: 125,
                        child: DropdownButtonFormField<String>(
                          initialValue: _pickupTime,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            border: OutlineInputBorder(),
                          ),
                          items: _pickupTimes
                              .map((time) => DropdownMenuItem(
                                  value: time,
                                  child: Text(time,
                                      style: const TextStyle(fontSize: 12))))
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _pickupTime = value ?? '09:00'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                      'Pilihan jam tersedia setiap 30 menit, mulai 09.00 sampai 21.00.',
                      style: TextStyle(color: textMuted, fontSize: 10.5)),
                  const Divider(height: 20, color: purpleBorder),
                  Row(
                    children: [
                      const Text('Tanggal pengembalian',
                          style: TextStyle(color: textMuted, fontSize: 12)),
                      const Spacer(),
                      Text(_date(_returnDate),
                          style: const TextStyle(
                              color: textDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ],
                  ),
                  const Divider(height: 20, color: purpleBorder),
                  Row(
                    children: [
                      const Text('Durasi sewa',
                          style: TextStyle(color: textMuted, fontSize: 12)),
                      const Spacer(),
                      Text('${widget.days} hari',
                          style: const TextStyle(
                              color: textDark,
                              fontWeight: FontWeight.w800,
                              fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                      'Harap membawa KTP/SIM aktif saat mengambil lensa untuk verifikasi.',
                      style: TextStyle(
                          color: textMuted, fontSize: 10.5, height: 1.4)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Kode Promo / Voucher',
                'Gunakan kode PICRENTPRO untuk potongan 10%.'),
            _panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _promoController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: _input('Kode promo',
                              Icons.confirmation_number_outlined,
                              hint: 'PICRENTPRO'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _applyPromo,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white),
                          child: const Text('Gunakan'),
                        ),
                      ),
                    ],
                  ),
                  if (_promoMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_promoMessage!,
                          style: TextStyle(
                              fontSize: 11.5,
                              color: _promoApplied
                                  ? Colors.green.shade700
                                  : Colors.redAccent,
                              fontWeight: FontWeight.w700)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Metode Pembayaran',
                'Pilih pembayaran QRIS atau tunai di kasir.'),
            _panel(
              Column(
                children: [
                  _paymentOption(
                    value: 'QRIS',
                    title: 'QRIS',
                    subtitle:
                        'Lanjut ke halaman kode QR dengan batas waktu 5 menit.',
                    icon: Icons.qr_code_2_rounded,
                  ),
                  _paymentOption(
                    value: 'TUNAI',
                    title: 'Bayar Tunai di Kasir',
                    subtitle:
                        'Tunjukkan kode booking kepada petugas kasir.',
                    icon: Icons.payments_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Rincian Pembayaran',
                'Total biaya dihitung otomatis.'),
            _panel(
              Column(
                children: [
                  _priceRow('Sewa lensa (${widget.days} hari)', _subtotal),
                  const Divider(height: 20, color: purpleBorder),
                  _priceRow('Subtotal', _subtotal),
                  if (_promoApplied)
                    _priceRow('Diskon promo 10%', -_discount,
                        color: Colors.green.shade700),
                  const Divider(height: 20, color: purpleBorder),
                  _priceRow('Total pembayaran', _total,
                      bold: true, color: primary),
                ],
              ),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              value: _agree,
              onChanged: (value) =>
                  setState(() => _agree = value ?? false),
              activeColor: primary,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Saya memastikan data yang diisi benar dan menyetujui syarat penyewaan PicRent.',
                style: TextStyle(
                    color: textDark, fontSize: 11.5, height: 1.35),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _createBooking,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.lock_outline_rounded, size: 18),
                label: Text(
                    _isSaving ? 'Menyimpan pesanan...' : 'Buat Pesanan',
                    style: const TextStyle(
                        fontWeight: FontWeight.w900, fontSize: 14)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pesanan disimpan ke database PicRent. Pembayaran QRIS harus diverifikasi oleh kasir/payment gateway.',
              textAlign: TextAlign.center,
              style: TextStyle(color: textMuted, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallBrand() => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 27,
            height: 27,
            decoration: BoxDecoration(
                color: lavender, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.camera_alt_rounded,
                color: primary, size: 16),
          ),
          const SizedBox(width: 6),
          const Text('PicRent',
              style: TextStyle(
                  color: primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w900)),
        ],
      );
}

// ============================================================
// QRIS PAGE - POLA SAMA DENGAN CAMERA QRIS PAGE
// ============================================================

class LensQrisPage extends StatefulWidget {
  final String bookingCode;
  final int total;
  final String apiUrl;
  final Map<String, dynamic> bookingInfo;

  const LensQrisPage({
    super.key,
    required this.bookingCode,
    required this.total,
    required this.apiUrl,
    required this.bookingInfo,
  });

  @override
  State<LensQrisPage> createState() => _LensQrisPageState();
}

class _LensQrisPageState extends State<LensQrisPage> {
  Timer? _timer;
  int _secondsLeft = 300;
  bool _sending = false;
  bool _expired = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() {
          _secondsLeft = 0;
          _expired = true;
        });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _countdown =>
      '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(_secondsLeft % 60).toString().padLeft(2, '0')}';

  Future<void> _alreadyPaid() async {
    if (_expired || _sending) return;
    setState(() => _sending = true);
    try {
      final response = await http
          .post(
            Uri.parse(widget.apiUrl),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'action': 'notify_qris_paid',
              'booking_code': widget.bookingCode,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final decoded = jsonDecode(response.body);
      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          decoded is! Map ||
          decoded['success'] != true) {
        throw Exception(decoded is Map
            ? decoded['message'] ?? 'Gagal mengirim konfirmasi.'
            : 'Respons server tidak valid.');
      }

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => LensReceiptPage(
            bookingCode: widget.bookingCode,
            total: widget.total,
            apiUrl: widget.apiUrl,
            bookingInfo: widget.bookingInfo,
            initialStatus: 'MENUNGGU_VERIFIKASI',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Konfirmasi belum terkirim: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final payload = 'PICRENT-DEMO|${widget.bookingCode}|${widget.total}';
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: const Text('Pembayaran QRIS'),
        backgroundColor: const Color(0xFFF8F7FC),
        foregroundColor: const Color(0xFF19172A),
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Row(
              children: [
                Icon(Icons.camera_alt_rounded,
                    color: Color(0xFF6038E8), size: 18),
                SizedBox(width: 5),
                Text('PicRent',
                    style: TextStyle(
                        color: Color(0xFF6038E8),
                        fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Scan QR untuk membayar',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text('Kode booking: ${widget.bookingCode}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Color(0xFF89859E), fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE5DDFB))),
            child: Column(
              children: [
                const Text('TOTAL PEMBAYARAN',
                    style: TextStyle(
                        color: Color(0xFF89859E),
                        fontSize: 11,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 5),
                Text(_formatRupiah(widget.total),
                    style: const TextStyle(
                        color: Color(0xFF6038E8),
                        fontSize: 25,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 18),
                Container(
                  width: 230,
                  height: 230,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE5DDFB)),
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      QrImageView(
                        data: payload,
                        version: QrVersions.auto,
                        size: 178,
                        backgroundColor: Colors.white,
                      ),
                      const SizedBox(height: 3),
                      const Text('QR DEMO - BUKAN QRIS AKTIF',
                          style: TextStyle(
                              fontSize: 9,
                              color: Colors.red,
                              fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SelectableText(payload,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 9, color: Color(0xFF89859E))),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E5),
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    children: [
                      const Text('Selesaikan dalam',
                          style: TextStyle(
                              color: Color(0xFF8A5A12), fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(_countdown,
                          style: const TextStyle(
                              color: Color(0xFFB76A00),
                              fontSize: 28,
                              fontWeight: FontWeight.w900)),
                      if (_expired)
                        const Text(
                            'Waktu pembayaran habis. Buat pesanan baru atau hubungi kasir.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.red, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Catatan: QR ini adalah placeholder demo, bukan QRIS yang dapat dipindai untuk transfer. Untuk pembayaran sungguhan, gunakan QR dinamis dari penyedia payment gateway.',
            style: TextStyle(
                color: Color(0xFF89859E), fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: (_sending || _expired) ? null : _alreadyPaid,
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6038E8),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14))),
              child: _sending
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Sudah Bayar',
                      style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// STRUK - STATUS DICEK DARI API, BUKAN DIANGGAP LUNAS OTOMATIS
// ============================================================

class LensReceiptPage extends StatefulWidget {
  final String bookingCode;
  final int total;
  final String apiUrl;
  final Map<String, dynamic> bookingInfo;
  final String initialStatus;

  const LensReceiptPage({
    super.key,
    required this.bookingCode,
    required this.total,
    required this.apiUrl,
    required this.bookingInfo,
    required this.initialStatus,
  });

  @override
  State<LensReceiptPage> createState() => _LensReceiptPageState();
}

class _LensReceiptPageState extends State<LensReceiptPage> {
  String _status = '';
  Timer? _pollTimer;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _checkStatus();
    _pollTimer =
        Timer.periodic(const Duration(seconds: 8), (_) => _checkStatus());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    if (_loading) return;
    _loading = true;
    try {
      final uri = Uri.parse(widget.apiUrl).replace(queryParameters: {
        'action': 'status',
        'booking_code': widget.bookingCode,
      });
      final response =
          await http.get(uri).timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(response.body);
      if (response.statusCode == 200 &&
          decoded is Map &&
          decoded['success'] == true &&
          mounted) {
        final status = decoded['payment_status']?.toString() ?? _status;
        if (status != _status) setState(() => _status = status);
      }
    } catch (_) {
      // Tampilkan status terakhir bila jaringan terputus.
    } finally {
      _loading = false;
    }
  }

  Widget _receiptRow(String label, dynamic value, {bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 4,
              child: Text(label,
                  style: TextStyle(
                      color: bold
                          ? const Color(0xFF19172A)
                          : const Color(0xFF89859E),
                      fontSize: 11.5,
                      fontWeight:
                          bold ? FontWeight.w900 : FontWeight.w500)),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 6,
              child: Text(value?.toString() ?? '-',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                      color: const Color(0xFF19172A),
                      fontSize: 11.5,
                      fontWeight:
                          bold ? FontWeight.w900 : FontWeight.w700)),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final info = widget.bookingInfo;
    final paid = _status == 'LUNAS';
    final city = info['pickup_city']?.toString() ?? '-';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: const Text('Struk Penyewaan'),
        backgroundColor: const Color(0xFFF8F7FC),
        foregroundColor: const Color(0xFF19172A),
        elevation: 0,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Row(
              children: [
                Icon(Icons.camera_alt_rounded,
                    color: Color(0xFF6038E8), size: 18),
                SizedBox(width: 5),
                Text('PicRent',
                    style: TextStyle(
                        color: Color(0xFF6038E8),
                        fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE5DDFB))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Icon(
                          paid
                              ? Icons.check_circle
                              : Icons.receipt_long_rounded,
                          color: paid
                              ? Colors.green
                              : const Color(0xFF6038E8),
                          size: 48),
                      const SizedBox(height: 8),
                      Text(
                        paid ? 'PEMBAYARAN LUNAS' : 'PESANAN TERCATAT',
                        style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                            color: paid
                                ? Colors.green
                                : const Color(0xFF6038E8)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        paid
                            ? 'Pembayaran sudah dikonfirmasi.'
                            : 'Tunjukkan kode booking kepada kasir untuk proses pembayaran/verifikasi.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xFF89859E),
                            fontSize: 11,
                            height: 1.4),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 28),
                const Text('KODE BOOKING',
                    style: TextStyle(
                        color: Color(0xFF89859E),
                        fontSize: 10,
                        fontWeight: FontWeight.w800)),
                SelectableText(widget.bookingCode,
                    style: const TextStyle(
                        color: Color(0xFF6038E8),
                        fontSize: 22,
                        fontWeight: FontWeight.w900)),
                const Divider(height: 24),
                _receiptRow('Nama penyewa', info['customer_name']),
                _receiptRow('No. WhatsApp', info['phone']),
                _receiptRow('Lensa', info['item_name'] ?? info['camera_name']),
                _receiptRow(
                    'Brand', info['item_brand'] ?? info['camera_brand']),
                _receiptRow('Mount', info['lens_mount']),
                _receiptRow('Durasi', '${info['rental_days']} hari'),
                _receiptRow('Pengambilan',
                    '${info['start_date']} • ${info['pickup_time']}'),
                _receiptRow('Pengembalian', info['return_date']),
                _receiptRow('Lokasi', '$city — ${info['pickup_address']}'),
                _receiptRow(
                    'Metode',
                    info['payment_method'] == 'QRIS'
                        ? 'QRIS'
                        : 'Tunai di kasir'),
                const Divider(height: 24),
                _receiptRow(
                    'Subtotal', _formatRupiah(info['subtotal'] as int? ?? 0)),
                _receiptRow(
                    'Diskon', _formatRupiah(info['discount'] as int? ?? 0)),
                _receiptRow('TOTAL', _formatRupiah(widget.total), bold: true),
                const Divider(height: 24),
                Row(
                  children: [
                    const Text('Status pembayaran',
                        style: TextStyle(
                            color: Color(0xFF89859E), fontSize: 12)),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        _status.replaceAll('_', ' '),
                        textAlign: TextAlign.end,
                        style: TextStyle(
                            color: paid
                                ? Colors.green
                                : Colors.orange.shade800,
                            fontWeight: FontWeight.w900,
                            fontSize: 11),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!paid)
                  const Text(
                    'Status akan diperbarui otomatis setelah kasir mengonfirmasi pembayaran.',
                    style: TextStyle(
                        color: Color(0xFF89859E),
                        fontSize: 10.5,
                        height: 1.4),
                  ),
                if (paid)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Text(
                        'Simpan atau tunjukkan struk ini saat mengambil lensa.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Color(0xFF89859E), fontSize: 11),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _checkStatus,
            icon: const Icon(Icons.refresh),
            label: const Text('Perbarui status pembayaran'),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () => Navigator.of(context).popUntil((route) =>
                route.settings.name == '/' || route.isFirst),
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6038E8),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15)),
            child: const Text('Kembali ke Katalog'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// HELPERS & ASSET IMAGE LOADER
// ============================================================

Widget _buildAssetImage(
  String assetPath, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  final fileName = assetPath.split('/').last;
  if (assetPath.startsWith('http://') || assetPath.startsWith('https://')) {
    return Image.network(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => Container(
        width: width, height: height, color: const Color(0xFFF0EBFF),
        child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF6038E8)),
      ),
    );
  }
  return Image.asset(
    assetPath,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (_, __, ___) {
      // Fallback otomatis jika file gambar disimpan langsung di folder assets/
      return Image.asset(
        'assets/$fileName',
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => Container(
          width: width,
          height: height,
          color: const Color(0xFFF0EBFF),
          child: const Icon(
            Icons.camera_alt_rounded,
            color: Color(0xFF6038E8),
            size: 32,
          ),
        ),
      );
    },
  );
}

String _formatRupiah(num amount) {
  final negative = amount < 0;
  final digits = amount.abs().round().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    buffer.write(digits[i]);
    final remaining = digits.length - i - 1;
    if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
  }
  return '${negative ? '- ' : ''}Rp $buffer';
}

String _isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';