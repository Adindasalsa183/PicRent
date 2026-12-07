import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'services/catalog_service.dart';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:video_player/video_player.dart';

// Homepage utama PicRent. Sesuaikan path jika file homepage berada di folder lain.
import 'homepage.dart';

/// PicRent - Katalog Jasa Fotografer
///
/// Alur: katalog -> detail fotografer -> checkout -> QRIS/tunai -> struk.
/// Video diambil dari assets/videos/fotografer_video.mp4.
class FotograferPage extends StatefulWidget {
  final String? email;
  final String? phone;
  final String? customerName;

  const FotograferPage({
    super.key,
    this.email,
    this.phone,
    this.customerName,
  });

  @override
  State<FotograferPage> createState() => _FotograferPageState();
}

class _FotograferPageState extends State<FotograferPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryLight = Color(0xFF8C75F5);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color purpleBorder = Color(0xFFE5DDFB);
  static const Color background = Color(0xFFF8F7FC);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  String get _apiUrl => kIsWeb
      ? 'http://localhost/PicRent_App/picrent_app/api_booking.php'
      : 'http://10.0.2.2/PicRent_App/picrent_app/api_booking.php';

  String _selectedSpecialty = 'Semua';
  VideoPlayerController? _videoController;
  bool _videoReady = false;
  bool _videoError = false;
  bool _videoMuted = true;

  final List<String> _specialties = const [
    'Semua',
    'Wisuda',
    'Pre-Wedding',
    'Event & Party',
    'Produk & Brand',
  ];

  final List<Map<String, dynamic>> _photographers = [
    {
      'name': 'Raka Pratama',
      'specialty': 'Wisuda',
      'experience': '5 Tahun Pengalaman',
      'gear': 'Sony A7 IV + 85mm f/1.4 GM',
      'deliverables': 'Unlimited Shoot • 40 Foto Edit Tone',
      'pricePerSession': 450000,
      'duration': '2 Jam Sesi',
      'rating': '5.0',
      'jobs': 210,
      'bio': 'Spesialis dokumentasi wisuda dengan gaya foto natural, '
          'komposisi rapi, dan arahan pose yang nyaman untuk setiap klien.',
      'avatar':
          'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=600',
      'portfolio':
          'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?q=80&w=1200',
      // Ganti 5 URL di bawah ini dengan foto portofolio milik fotografer.
      'portfolioImages': [
        'https://images.unsplash.com/photo-1523050854058-8df90110c9f1?q=80&w=900',
        'https://images.unsplash.com/photo-1511632765486-a01980e01a18?q=80&w=900',
        'https://images.unsplash.com/photo-1511988617509-a57c8a288659?q=80&w=900',
        'https://images.unsplash.com/photo-1527529482837-4698179dc6ce?q=80&w=900',
        'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=900',
      ],
    },
    {
      'name': 'Nadia Kusuma',
      'specialty': 'Pre-Wedding',
      'experience': '6 Tahun Pengalaman',
      'gear': 'Canon EOS R6 II + 50mm f/1.2L',
      'deliverables': 'Konsep Pose • 60 Foto High-Res Edit',
      'pricePerSession': 850000,
      'duration': '4 Jam Sesi',
      'rating': '4.9',
      'jobs': 164,
      'bio': 'Mengabadikan momen pasangan dengan pendekatan storytelling, '
          'warna hangat, dan konsep pemotretan yang disesuaikan dengan cerita Anda.',
      'avatar':
          'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=600',
      'portfolio':
          'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=1200',
      // Ganti 5 URL di bawah ini dengan foto portofolio milik fotografer.
      'portfolioImages': [
        'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=900',
        'https://images.unsplash.com/photo-1537633552985-df8429e8048b?q=80&w=900',
        'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?q=80&w=900',
        'https://images.unsplash.com/photo-1529636798458-92182e662485?q=80&w=900',
        'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?q=80&w=900',
      ],
    },
    {
      'name': 'Dimas Arya',
      'specialty': 'Event & Party',
      'experience': '4 Tahun Pengalaman',
      'gear': 'Sony A7 III + 24-70mm + Flash',
      'deliverables': 'Same-Day Preview • Google Drive',
      'pricePerSession': 600000,
      'duration': '3 Jam Sesi',
      'rating': '4.9',
      'jobs': 132,
      'bio': 'Berpengalaman mendokumentasikan acara, gathering, dan pesta. '
          'Fokus menangkap momen spontan tanpa mengganggu jalannya acara.',
      'avatar':
          'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=600',
      'portfolio':
          'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?q=80&w=1200',
      // Ganti 5 URL di bawah ini dengan foto portofolio milik fotografer.
      'portfolioImages': [
        'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?q=80&w=900',
        'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?q=80&w=900',
        'https://images.unsplash.com/photo-1506157786151-b8491531f063?q=80&w=900',
        'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?q=80&w=900',
        'https://images.unsplash.com/photo-150138?q=80&w=900',
      ],
    },
    {
      'name': 'Clarissa Putri',
      'specialty': 'Produk & Brand',
      'experience': '5 Tahun Pengalaman',
      'gear': 'Fujifilm X-T5 + Studio Lighting',
      'deliverables': '25 Foto Katalog Bersih & Estetik',
      'pricePerSession': 550000,
      'duration': '3 Jam Sesi',
      'rating': '4.8',
      'jobs': 98,
      'bio': 'Membantu brand menampilkan produk secara konsisten melalui '
          'foto katalog, pencahayaan studio, dan styling yang bersih.',
      'avatar':
          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=600',
      'portfolio':
          'https://images.unsplash.com/photo-1441986300917-64674bd600d8?q=80&w=1200',
      // Ganti 5 URL di bawah ini dengan foto portofolio milik fotografer.
      'portfolioImages': [
        'https://images.unsplash.com/photo-1441986300917-64674bd600d8?q=80&w=900',
        'https://images.unsplash.com/photo-1542291026-7eec264c27ff?q=80&w=900',
        'https://images.unsplash.com/photo-1523275335684-37898b6baf30?q=80&w=900',
        'https://images.unsplash.com/photo-1503602642458-232111445657?q=80&w=900',
        'https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?q=80&w=900',
      ],
    },
  ];

  List<Map<String, dynamic>> get _filteredList {
    if (_selectedSpecialty == 'Semua') return _photographers;
    return _photographers
        .where((p) => p['specialty'] == _selectedSpecialty)
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadAdminCatalog();
    _initVideo();
  }

  Future<void> _loadAdminCatalog() async {
    try {
      final rows = await CatalogService().getItems('FOTOGRAFER');
      if (!mounted || rows.isEmpty) return;
      setState(() {
        for (final row in rows) {
          final rawPrice = row['pricePerSession'] ?? row['price'] ?? 0;
          final parsedPrice = rawPrice is num
              ? rawPrice.toInt()
              : int.tryParse(rawPrice.toString()) ?? 0;
          final image = (row['image'] ?? '').toString().trim();
          final avatar = (row['avatar'] ?? image).toString().trim();
          final portfolio = (row['portfolio'] ?? image).toString().trim();
          final rawPortfolioImages = row['portfolioImages'];
          final portfolioImages = rawPortfolioImages is List
              ? rawPortfolioImages.where((e) => e != null && e.toString().trim().isNotEmpty).toList()
              : (portfolio.isNotEmpty ? [portfolio] : <String>[]);

          _photographers.removeWhere((e) => e['id'] == row['id']);
          _photographers.add({
            ...row,
            'name': (row['name'] ?? 'Fotografer PicRent').toString(),
            'specialty': (row['specialty'] ?? row['category'] ?? 'Fotografi').toString(),
            'experience': (row['experience'] ?? 'Fotografer PicRent').toString(),
            'gear': (row['gear'] ?? 'Peralatan profesional').toString(),
            'deliverables': (row['deliverables'] ?? 'Sesuai paket layanan').toString(),
            'duration': (row['duration'] ?? 'Sesuai kesepakatan').toString(),
            'rating': (row['rating'] ?? '5.0').toString(),
            'jobs': row['jobs'] is num ? (row['jobs'] as num).toInt() : int.tryParse('${row['jobs']}') ?? 0,
            'pricePerSession': parsedPrice,
            'bio': (row['bio'] ?? row['description'] ?? 'Layanan fotografi profesional untuk mengabadikan momen spesial.').toString(),
            'avatar': avatar.isNotEmpty ? avatar : portfolio,
            'portfolio': portfolio.isNotEmpty ? portfolio : avatar,
            'portfolioImages': portfolioImages,
          });
        }
      });
    } catch (e) { debugPrint('Katalog fotografer: $e'); }
  }

  Future<void> _initVideo() async {
    final controller = VideoPlayerController.asset(
      'assets/videos/fotografer_video.mp4',
    );
    _videoController = controller;
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.setVolume(0);
      if (!mounted) return;
      setState(() {
        _videoReady = true;
        _videoError = false;
      });
      await controller.play();
    } catch (_) {
      if (!mounted) return;
      setState(() => _videoError = true);
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  String _formatRupiah(int amount) {
    final value = amount.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      buffer.write(value[i]);
      final remaining = value.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
    }
    return 'Rp $buffer';
  }

  void _openDetail(Map<String, dynamic> photographer) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PhotographerDetailPage(
          photographer: photographer,
          apiUrl: _apiUrl,
          initialName: widget.customerName,
          initialEmail: widget.email,
          initialPhone: widget.phone,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredList;
    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 198,
            pinned: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: const Color(0xFFF8F7FC),
            foregroundColor: textDark,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.white,
                elevation: 1,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.maybePop(context),
                  child: const Icon(Icons.arrow_back_rounded, size: 20),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: Color(0xFFF0EEF4), width: 1),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(22, 82, 22, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECE7FF),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'PICRENT  /  CREATIVE SERVICE',
                        style: TextStyle(
                          color: primary,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Temukan Fotografer Terbaik',
                      maxLines: 2,
                      overflow: TextOverflow.visible,
                      style: TextStyle(
                        color: Color(0xFF201D2B),
                        fontSize: 25,
                        height: 1.12,
                        letterSpacing: -.65,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Abadikan momen penting bersama fotografer profesional.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Color(0xFF777386),
                        fontSize: 11.5,
                        height: 1.25,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // VIDEO PROMO
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
              child: _buildVideoCard(),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pilih spesialisasi',
                    style: TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 39,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _specialties.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final specialty = _specialties[index];
                        final active = _selectedSpecialty == specialty;
                        return ChoiceChip(
                          label: Text(specialty),
                          selected: active,
                          onSelected: (_) =>
                              setState(() => _selectedSpecialty = specialty),
                          selectedColor: primary,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: active ? primary : purpleBorder,
                          ),
                          labelStyle: TextStyle(
                            color: active ? Colors.white : textDark,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Fotografer pilihan',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    '${items.length} fotografer',
                    style: const TextStyle(
                      color: textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),

          if (items.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('Belum ada fotografer pada kategori ini.')),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 30),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Padding(
                    padding: const EdgeInsets.only(bottom: 15),
                    child: _buildPhotographerCard(items[index]),
                  ),
                  childCount: items.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _glassPill(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .18),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withValues(alpha: .25)),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      );

  Widget _buildVideoCard() {
    // Video dibuat lebih ringkas dan selalu landscape (16:9).
    // Lebar maksimum 360 px agar tidak memenuhi layar, termasuk di desktop.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 390),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: primaryDark.withValues(alpha: .12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 16 / 9,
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
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF34313D), Color(0xFF625B70)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: _videoError
                          ? const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.video_library_outlined,
                                    color: Colors.white, size: 30),
                                SizedBox(height: 7),
                                Text('Video belum dapat dimuat',
                                    style: TextStyle(color: Colors.white)),
                              ],
                            )
                          : const CircularProgressIndicator(
                              color: Colors.white),
                    ),
                  ),
                Positioned(
                  left: 10,
                  top: 9,
                  child: _glassPill('KENALI LAYANAN KAMI'),
                ),
                Positioned(
                  right: 5,
                  bottom: 5,
                  child: Material(
                    color: Colors.black.withValues(alpha: .48),
                    shape: const CircleBorder(),
                    child: IconButton(
                      iconSize: 20,
                      constraints: const BoxConstraints.tightFor(
                        width: 38,
                        height: 38,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: _videoMuted ? 'Aktifkan suara' : 'Matikan suara',
                      onPressed: () async {
                        final nextMuted = !_videoMuted;
                        setState(() => _videoMuted = nextMuted);
                        await _videoController?.setVolume(nextMuted ? 0 : 1);
                      },
                      icon: Icon(
                        _videoMuted ? Icons.volume_off : Icons.volume_up,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 5,
                  bottom: 5,
                  child: Material(
                    color: Colors.black.withValues(alpha: .48),
                    shape: const CircleBorder(),
                    child: IconButton(
                      iconSize: 20,
                      constraints: const BoxConstraints.tightFor(
                        width: 38,
                        height: 38,
                      ),
                      padding: EdgeInsets.zero,
                      tooltip: 'Putar / jeda video',
                      onPressed: () {
                        final controller = _videoController;
                        if (controller == null || !_videoReady) return;
                        setState(() {
                          controller.value.isPlaying
                              ? controller.pause()
                              : controller.play();
                        });
                      },
                      icon: Icon(
                        _videoController?.value.isPlaying == true
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotographerCard(Map<String, dynamic> p) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFECEAF0)),
        boxShadow: [
          BoxShadow(
            color: primaryDark.withValues(alpha: .055),
            blurRadius: 18,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 155,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  p['portfolio'] as String,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: lavender,
                    child: const Icon(Icons.photo_camera_rounded,
                        color: primary, size: 42),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [Color(0xAA171225), Colors.transparent],
                    ),
                  ),
                ),
                Positioned(
                  left: 13,
                  top: 13,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                    decoration: BoxDecoration(
                      color: primary,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      p['specialty'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 13,
                  top: 13,
                  child: _ratingPill(p),
                ),
                Positioned(
                  left: 15,
                  bottom: 13,
                  child: Text(
                    p['name'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(color: Colors.black45, blurRadius: 8)],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 14, 15, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 21,
                      backgroundColor: lavender,
                      backgroundImage: NetworkImage(p['avatar'] as String),
                      onBackgroundImageError: (_, __) {},
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['experience'] as String,
                            style: const TextStyle(
                              color: textMuted,
                              fontSize: 10.5,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${p['jobs']} sesi berhasil',
                            style: const TextStyle(
                              color: textDark,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.verified_rounded,
                        color: Color(0xFF28A879), size: 19),
                  ],
                ),
                const SizedBox(height: 13),
                _infoLine(Icons.camera_alt_outlined, 'Peralatan', p['gear']),
                const SizedBox(height: 8),
                _infoLine(Icons.auto_awesome_outlined, 'Hasil foto',
                    p['deliverables']),
                const SizedBox(height: 15),
                const Divider(height: 1, color: purpleBorder),
                const SizedBox(height: 13),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _formatRupiah(p['pricePerSession'] as int),
                            style: const TextStyle(
                              color: primary,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '/${p['duration']}',
                            style: const TextStyle(
                              color: textMuted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _openDetail(p),
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: const Text('Detail'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: primary,
                        side: const BorderSide(color: purpleBorder),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 13, vertical: 11),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _openDetail(p),
                      icon: const Icon(Icons.calendar_month_rounded, size: 16),
                      label: const Text('Sewa'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ratingPill(Map<String, dynamic> p) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .96),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded,
                color: Color(0xFFFFB547), size: 15),
            const SizedBox(width: 3),
            Text(
              '${p['rating']} (${p['jobs']})',
              style: const TextStyle(
                color: textDark,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      );

  Widget _infoLine(IconData icon, String title, dynamic value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primary, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: const TextStyle(
                  color: textDark,
                  fontSize: 11,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  TextSpan(text: value.toString()),
                ],
              ),
            ),
          ),
        ],
      );
}

class PhotographerDetailPage extends StatelessWidget {
  final Map<String, dynamic> photographer;
  final String apiUrl;
  final String? initialName;
  final String? initialEmail;
  final String? initialPhone;

  const PhotographerDetailPage({
    super.key,
    required this.photographer,
    required this.apiUrl,
    this.initialName,
    this.initialEmail,
    this.initialPhone,
  });

  static const Color primary = Color(0xFF6038E8);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color background = Color(0xFFF8F7FC);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color border = Color(0xFFE5DDFB);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  String _money(int amount) {
    final s = amount.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      b.write(s[i]);
      final left = s.length - i - 1;
      if (left > 0 && left % 3 == 0) b.write('.');
    }
    return 'Rp $b';
  }

  @override
  Widget build(BuildContext context) {
    final p = photographer;
    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 265,
            pinned: true,
            backgroundColor: primaryDark,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                p['name'] as String,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    p['portfolio'] as String,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: lavender),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xCC171225), Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(18),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Row(
                  children: [
                    _tag(p['specialty'] as String),
                    const SizedBox(width: 8),
                    _tag('★ ${p['rating']}'),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  p['bio'] as String,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 18),
                _sectionCard(
                  'Profil fotografer',
                  [
                    _detailRow(Icons.workspace_premium_outlined, 'Pengalaman',
                        p['experience']),
                    _detailRow(Icons.photo_camera_outlined, 'Peralatan',
                        p['gear']),
                    _detailRow(Icons.auto_awesome_outlined, 'Hasil foto',
                        p['deliverables']),
                    _detailRow(Icons.timelapse_rounded, 'Durasi sesi',
                        p['duration']),
                    _detailRow(Icons.event_available_outlined, 'Sesi selesai',
                        '${p['jobs']} sesi'),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  'Portofolio',
                  [
                    const Text(
                      'Contoh hasil karya fotografer',
                      style: TextStyle(color: textMuted, fontSize: 11),
                    ),
                    const SizedBox(height: 12),
                    // Ubah URL pada portfolioImages di data _photographers
                    // untuk mengganti kelima foto contoh ini.
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: (p['portfolioImages'] as List?)?.length ?? 0,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 1.18,
                      ),
                      itemBuilder: (context, index) {
                        final images = p['portfolioImages'] as List;
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(13),
                          child: Image.network(
                            images[index].toString(),
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) =>
                                progress == null
                                    ? child
                                    : Container(
                                        color: lavender,
                                        alignment: Alignment.center,
                                        child: const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: primary,
                                          ),
                                        ),
                                      ),
                            errorBuilder: (_, __, ___) => Container(
                              color: lavender,
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: primary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Harga paket',
                          style: TextStyle(
                            color: textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        _money(p['pricePerSession'] as int),
                        style: const TextStyle(
                          color: primary,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PhotographerCheckoutPage(
                            photographer: p,
                            apiUrl: apiUrl,
                            initialName: initialName,
                            initialEmail: initialEmail,
                            initialPhone: initialPhone,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.lock_outline_rounded),
                    label: const Text(
                      'Lanjut Booking & Pembayaran',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: lavender,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: primary,
            fontWeight: FontWeight.w900,
            fontSize: 11,
          ),
        ),
      );

  Widget _sectionCard(String title, List<Widget> children) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 13),
            ...children,
          ],
        ),
      );

  Widget _detailRow(IconData icon, String label, dynamic value) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: primary, size: 18),
            const SizedBox(width: 10),
            SizedBox(
              width: 105,
              child: Text(label,
                  style: const TextStyle(color: textMuted, fontSize: 11)),
            ),
            Expanded(
              child: Text(
                value.toString(),
                style: const TextStyle(
                  color: textDark,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
}

class PhotographerCheckoutPage extends StatefulWidget {
  final Map<String, dynamic> photographer;
  final String apiUrl;
  final String? initialName;
  final String? initialEmail;
  final String? initialPhone;

  const PhotographerCheckoutPage({
    super.key,
    required this.photographer,
    required this.apiUrl,
    this.initialName,
    this.initialEmail,
    this.initialPhone,
  });

  @override
  State<PhotographerCheckoutPage> createState() =>
      _PhotographerCheckoutPageState();
}

class _PhotographerCheckoutPageState extends State<PhotographerCheckoutPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color background = Color(0xFFF8F7FC);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color border = Color(0xFFE5DDFB);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _shootAddressController;
  final _promoController = TextEditingController();

  String _paymentMethod = 'QRIS';
  DateTime _sessionDate = DateTime.now().add(const Duration(days: 1));
  String _sessionTime = '09:00';
  String _sessionCity = 'Surabaya';
  static const List<String> _sessionTimes = [
    '08:00', '09:00', '10:00', '11:00', '13:00', '14:00', '15:00', '16:00'
  ];
  int get _transportFee =>
      (_sessionCity == 'Surabaya' || _sessionCity == 'Sidoarjo')
          ? 85000
          : 150000;
  String? _promoMessage;
  bool _promoApplied = false;
  bool _agree = false;
  bool _saving = false;

  int get _subtotal => widget.photographer['pricePerSession'] as int;
  int get _discount => _promoApplied ? (_subtotal * .10).round() : 0;
  int get _total => _subtotal - _discount + _transportFee;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _phoneController = TextEditingController(text: widget.initialPhone ?? '');
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
    _addressController = TextEditingController();
    _shootAddressController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _shootAddressController.dispose();
    _promoController.dispose();
    super.dispose();
  }

  String _money(int amount) {
    final s = amount.abs().toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      b.write(s[i]);
      final left = s.length - i - 1;
      if (left > 0 && left % 3 == 0) b.write('.');
    }
    return '${amount < 0 ? '- ' : ''}Rp $b';
  }

  String get _sessionDateLabel =>
      '${_sessionDate.day.toString().padLeft(2, '0')}/'
      '${_sessionDate.month.toString().padLeft(2, '0')}/${_sessionDate.year}';

  void _applyPromo() {
    final code = _promoController.text.trim().toUpperCase();
    setState(() {
      _promoApplied = code == 'PICRENTPRO';
      _promoMessage = _promoApplied
          ? 'Promo berhasil digunakan. Diskon 10% aktif.'
          : 'Kode promo tidak valid.';
    });
  }

  Future<void> _createBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Centang persetujuan terlebih dahulu.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final now = DateTime.now();
    final bookingCode = 'FO${now.millisecondsSinceEpoch}';
    final p = widget.photographer;

    final booking = <String, dynamic>{
      'booking_code': bookingCode,
      'customer_name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'customer_address': _addressController.text.trim(),
      'camera_name': 'Jasa Fotografer - ${p['name']}',
      'camera_brand': 'PicRent Photographer',
      'item_type': 'FOTOGRAFER',
      'item_name': p['name'],
      'item_brand': p['specialty'],
      'photographer_name': p['name'],
      'photographer_specialty': p['specialty'],
      'photographer_gear': p['gear'],
      'session_duration': p['duration'],
      'deliverables': p['deliverables'],
      'rental_days': 1,
      'start_date': _isoDate(_sessionDate),
      'return_date': _isoDate(_sessionDate),
      'pickup_time': _sessionTime,
      'pickup_city': _sessionCity,
      'pickup_address': _shootAddressController.text.trim(),
      'session_date': _isoDate(_sessionDate),
      'session_time': _sessionTime,
      'session_city': _sessionCity,
      'session_location': _shootAddressController.text.trim(),
      'transport_fee': _transportFee,
      'extra_battery': 0,
      'promo_code': _promoApplied ? 'PICRENTPRO' : '',
      'subtotal': _subtotal,
      'discount': _discount,
      'transport_fee': _transportFee,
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
      setState(() => _saving = false);
      final savedCode = decoded['booking_code']?.toString() ?? bookingCode;

      if (_paymentMethod == 'QRIS') {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PhotographerQrisPage(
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
            builder: (_) => PhotographerReceiptPage(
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
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pesanan belum tersimpan. Periksa koneksi/API PHP. $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.photographer;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Checkout Fotografer'),
        backgroundColor: Colors.white,
        foregroundColor: primaryDark,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            _sectionTitle('Data pemesan', 'Lengkapi informasi untuk booking.'),
            _panel(
              Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _input('Nama lengkap', Icons.person_outline),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Nama minimal 3 karakter.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _input('Nomor WhatsApp', Icons.phone_outlined),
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
                    decoration: _input('Email', Icons.email_outlined),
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
                    decoration: _input('Alamat domisili', Icons.home_outlined),
                    validator: (v) => (v == null || v.trim().length < 8)
                        ? 'Alamat minimal 8 karakter.'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle(
              'Jadwal & lokasi pemotretan',
              'Pilih tanggal, jam, dan lokasi sesi foto.',
            ),
            _panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Tanggal pemotretan',
                      style: TextStyle(
                          color: textDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 7),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                      alignment: Alignment.centerLeft,
                      foregroundColor: primaryDark,
                      side: const BorderSide(color: border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _sessionDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(
                          const Duration(days: 365),
                        ),
                      );
                      if (picked != null) {
                        setState(() => _sessionDate = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(_sessionDateLabel),
                  ),
                  const SizedBox(height: 13),
                  const Text('Jam mulai',
                      style: TextStyle(
                          color: textDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    value: _sessionTime,
                    decoration: _input('Pilih jam', Icons.access_time),
                    items: _sessionTimes
                        .map((time) => DropdownMenuItem(
                              value: time,
                              child: Text(time),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _sessionTime = value);
                      }
                    },
                  ),
                  const SizedBox(height: 13),
                  const Text('Kota / area pemotretan',
                      style: TextStyle(
                          color: textDark,
                          fontSize: 12,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 7),
                  DropdownButtonFormField<String>(
                    value: _sessionCity,
                    isExpanded: true,
                    decoration: _input('Pilih area', Icons.location_on_outlined),
                    items: const [
                      DropdownMenuItem(
                          value: 'Surabaya', child: Text('Surabaya')),
                      DropdownMenuItem(
                          value: 'Sidoarjo', child: Text('Sidoarjo')),
                      DropdownMenuItem(
                        value: 'Luar Surabaya & Sidoarjo',
                        child: Text('Luar Surabaya & Sidoarjo'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _sessionCity = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _shootAddressController,
                    minLines: 2,
                    maxLines: 3,
                    decoration: _input(
                      'Alamat lengkap lokasi pemotretan',
                      Icons.map_outlined,
                    ),
                    validator: (value) =>
                        (value == null || value.trim().length < 8)
                            ? 'Masukkan alamat lokasi pemotretan.'
                            : null,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F5FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_shipping_outlined,
                            color: primary, size: 20),
                        const SizedBox(width: 9),
                        const Expanded(
                          child: Text('Biaya transport fotografer',
                              style: TextStyle(
                                  color: textDark,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700)),
                        ),
                        Text(
                          _money(_transportFee),
                          style: const TextStyle(
                              color: primary,
                              fontWeight: FontWeight.w900,
                              fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Surabaya & Sidoarjo Rp85.000 • Di luar kedua area tersebut Rp150.000',
                    style: TextStyle(
                        color: textMuted, fontSize: 10, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Ringkasan layanan', 'Pastikan paket sudah sesuai.'),
            _panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p['name'] as String,
                    style: const TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text('${p['specialty']} • ${p['duration']}',
                      style: const TextStyle(color: textMuted, fontSize: 11)),
                  const Divider(height: 22, color: border),
                  _priceRow('Peralatan', p['gear'].toString()),
                  const SizedBox(height: 8),
                  _priceRow('Hasil foto', p['deliverables'].toString()),
                  const SizedBox(height: 8),
                  _priceRow('Harga paket', _money(_subtotal)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Kode promo / voucher',
                'Gunakan PICRENTPRO untuk diskon 10%.'),
            _panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promoController,
                          textCapitalization: TextCapitalization.characters,
                          decoration: _input(
                            'Kode promo',
                            Icons.confirmation_number_outlined,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _applyPromo,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 17),
                        ),
                        child: const Text('Gunakan'),
                      ),
                    ],
                  ),
                  if (_promoMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _promoMessage!,
                      style: TextStyle(
                        color: _promoApplied
                            ? Colors.green.shade700
                            : Colors.redAccent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Metode pembayaran',
                'Pilih QRIS atau pembayaran tunai di kasir.'),
            _panel(
              Column(
                children: [
                  _paymentOption(
                    'QRIS',
                    'QRIS',
                    'Lanjut ke halaman kode QR dengan batas waktu 5 menit.',
                    Icons.qr_code_2_rounded,
                  ),
                  const Divider(height: 1, color: border),
                  _paymentOption(
                    'TUNAI',
                    'Bayar Tunai di Kasir',
                    'Tunjukkan kode booking kepada petugas kasir.',
                    Icons.payments_outlined,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Rincian pembayaran',
                'Total biaya dihitung otomatis.'),
            _panel(
              Column(
                children: [
                  _priceRow('Paket fotografer', _money(_subtotal)),
                  const Divider(height: 20, color: border),
                  _priceRow('Subtotal paket', _money(_subtotal)),
                  _priceRow('Ongkir / transport', _money(_transportFee)),
                  if (_promoApplied)
                    _priceRow('Diskon promo 10%', _money(-_discount),
                        color: Colors.green.shade700),
                  const Divider(height: 20, color: border),
                  _priceRow('Total pembayaran', _money(_total),
                      color: primary, bold: true),
                ],
              ),
            ),
            CheckboxListTile(
              value: _agree,
              onChanged: (v) => setState(() => _agree = v ?? false),
              activeColor: primary,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Saya memastikan data yang diisi benar dan menyetujui syarat layanan PicRent.',
                style: TextStyle(
                    color: textDark, fontSize: 11.5, height: 1.4),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _saving ? null : _createBooking,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.lock_outline_rounded),
                label: Text(
                  _saving ? 'Menyimpan pesanan...' : 'Buat Pesanan',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pesanan disimpan ke database PicRent. Pembayaran QRIS harus diverifikasi oleh kasir/payment gateway.',
              textAlign: TextAlign.center,
              style: TextStyle(color: textMuted, fontSize: 10.5),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) => Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: textDark,
                    fontSize: 14,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(subtitle,
                style: const TextStyle(color: textMuted, fontSize: 10.5)),
          ],
        ),
      );

  Widget _panel(Widget child) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: border),
        ),
        child: child,
      );

  InputDecoration _input(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: primary, size: 19),
        filled: true,
        fillColor: background,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      );

  Widget _priceRow(String label, String value,
          {Color color = textDark, bool bold = false}) =>
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: bold ? FontWeight.w900 : FontWeight.w500)),
          ),
          const SizedBox(width: 10),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: color,
                    fontSize: 11.5,
                    fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
          ),
        ],
      );

  Widget _paymentOption(
      String value, String title, String subtitle, IconData icon) {
    final selected = _paymentMethod == value;
    return RadioListTile<String>(
      value: value,
      groupValue: _paymentMethod,
      onChanged: (v) => setState(() => _paymentMethod = v ?? 'QRIS'),
      activeColor: primary,
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: primary),
      title: Text(title,
          style: const TextStyle(
              color: textDark, fontSize: 12, fontWeight: FontWeight.w900)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: textMuted, fontSize: 10.5)),
      selected: selected,
    );
  }
}

class PhotographerQrisPage extends StatefulWidget {
  final String bookingCode;
  final int total;
  final String apiUrl;
  final Map<String, dynamic> bookingInfo;

  const PhotographerQrisPage({
    super.key,
    required this.bookingCode,
    required this.total,
    required this.apiUrl,
    required this.bookingInfo,
  });

  @override
  State<PhotographerQrisPage> createState() => _PhotographerQrisPageState();
}

class _PhotographerQrisPageState extends State<PhotographerQrisPage> {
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

  String _money(int amount) {
    final s = amount.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      b.write(s[i]);
      final left = s.length - i - 1;
      if (left > 0 && left % 3 == 0) b.write('.');
    }
    return 'Rp $b';
  }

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
          builder: (_) => PhotographerReceiptPage(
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
    final payload =
        'PICRENT-DEMO|${widget.bookingCode}|${widget.total}';
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: const Text('Pembayaran QRIS'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF281B50),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5DDFB)),
            ),
            child: Column(
              children: [
                const Icon(Icons.qr_code_2_rounded,
                    color: Color(0xFF6038E8), size: 34),
                const SizedBox(height: 8),
                const Text('Total pembayaran',
                    style: TextStyle(color: Color(0xFF89859E))),
                const SizedBox(height: 5),
                Text(
                  _money(widget.total),
                  style: const TextStyle(
                    color: Color(0xFF6038E8),
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: 230,
                  height: 230,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFE5DDFB)),
                    borderRadius: BorderRadius.circular(12),
                  ),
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
                      const Text(
                        'QR DEMO - BUKAN QRIS AKTIF',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.red,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                SelectableText(
                  payload,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 9, color: Color(0xFF89859E)),
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text('Selesaikan dalam',
                          style: TextStyle(
                              color: Color(0xFF8A5A12), fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(
                        _countdown,
                        style: const TextStyle(
                          color: Color(0xFFB76A00),
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      if (_expired)
                        const Text(
                          'Waktu pembayaran habis. Buat pesanan baru atau hubungi kasir.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.red, fontSize: 11),
                        ),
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
                    borderRadius: BorderRadius.circular(14)),
              ),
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

class PhotographerReceiptPage extends StatefulWidget {
  final String bookingCode;
  final int total;
  final String apiUrl;
  final Map<String, dynamic> bookingInfo;
  final String initialStatus;

  const PhotographerReceiptPage({
    super.key,
    required this.bookingCode,
    required this.total,
    required this.apiUrl,
    required this.bookingInfo,
    required this.initialStatus,
  });

  @override
  State<PhotographerReceiptPage> createState() =>
      _PhotographerReceiptPageState();
}

class _PhotographerReceiptPageState extends State<PhotographerReceiptPage> {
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
        final status =
            decoded['payment_status']?.toString() ?? _status;
        if (status != _status) setState(() => _status = status);
      }
    } catch (_) {
      // Pertahankan status terakhir jika koneksi sementara terputus.
    } finally {
      _loading = false;
    }
  }

  String _money(int amount) {
    final s = amount.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      b.write(s[i]);
      final left = s.length - i - 1;
      if (left > 0 && left % 3 == 0) b.write('.');
    }
    return 'Rp $b';
  }

  @override
  Widget build(BuildContext context) {
    final paid = _status == 'LUNAS' || _status == 'PAID';
    final pendingVerification = _status == 'MENUNGGU_VERIFIKASI';
    final p = widget.bookingInfo;
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF281B50),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE5DDFB)),
            ),
            child: Column(
              children: [
                Icon(
                  paid
                      ? Icons.check_circle_rounded
                      : Icons.hourglass_top_rounded,
                  color: paid
                      ? Colors.green
                      : const Color(0xFFFFA726),
                  size: 48,
                ),
                const SizedBox(height: 10),
                Text(
                  paid
                      ? 'Pembayaran Terverifikasi'
                      : pendingVerification
                          ? 'Menunggu Verifikasi'
                          : 'Pesanan Berhasil Dibuat',
                  style: const TextStyle(
                    color: Color(0xFF19172A),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Status: $_status',
                  style: const TextStyle(
                      color: Color(0xFF89859E), fontSize: 11),
                ),
                const SizedBox(height: 18),
                _receiptRow('Kode booking', widget.bookingCode),
                _receiptRow('Nama fotografer',
                    p['photographer_name']?.toString() ?? '-'),
                _receiptRow('Paket',
                    p['photographer_specialty']?.toString() ?? '-'),
                _receiptRow('Tanggal sesi',
                    p['session_date']?.toString() ?? p['start_date']?.toString() ?? '-'),
                _receiptRow('Jam sesi',
                    p['session_time']?.toString() ?? p['pickup_time']?.toString() ?? '-'),
                _receiptRow('Lokasi',
                    '${p['session_city'] ?? p['pickup_city'] ?? '-'} • ${p['session_location'] ?? p['pickup_address'] ?? '-'}'),
                _receiptRow('Transport',
                    _money((p['transport_fee'] as num?)?.toInt() ?? 0)),
                _receiptRow('Metode pembayaran',
                    p['payment_method']?.toString() ?? '-'),
                const Divider(height: 24, color: Color(0xFFE5DDFB)),
                _receiptRow('Total pembayaran', _money(widget.total),
                    strong: true),
              ],
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Status akan diperbarui otomatis setiap 8 detik. Untuk pembayaran tunai, silakan tunjukkan kode booking kepada kasir.',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Color(0xFF89859E), fontSize: 11, height: 1.5),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _checkStatus,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Perbarui Status'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF6038E8),
              side: const BorderSide(color: Color(0xFFE5DDFB)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                // Hapus seluruh halaman katalog/detail/checkout/struk dari stack,
                // lalu buka homepage secara langsung agar tidak kembali ke login.
                final customerName = (widget.bookingInfo['customer_name'] ??
                        widget.bookingInfo['name'] ??
                        UserSession.name)
                    .toString();
                final customerEmail = (widget.bookingInfo['customer_email'] ??
                        widget.bookingInfo['email'] ??
                        UserSession.email)
                    .toString();

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => HomePage(
                      userName: customerName.isEmpty ? null : customerName,
                      userEmail: customerEmail.isEmpty ? null : customerEmail,
                    ),
                  ),
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6038E8),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Kembali ke Beranda',
                  style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _receiptRow(String label, String value, {bool strong = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(
                      color: Color(0xFF89859E), fontSize: 11)),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: const Color(0xFF19172A),
                  fontSize: 11,
                  fontWeight: strong ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      );
}

String _isoDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
