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

/// PicRent - Katalog Jasa Videografer
///
/// Alur: katalog -> detail videografer -> checkout -> QRIS/tunai -> struk.
/// Video promo diambil dari assets/videos/wedding_cinema.mp4.
class VideograferPage extends StatefulWidget {
  final String? email;
  final String? phone;
  final String? customerName;

  const VideograferPage({
    super.key,
    this.email,
    this.phone,
    this.customerName,
  });

  @override
  State<VideograferPage> createState() => _VideograferPageState();
}

class _VideograferPageState extends State<VideograferPage> {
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
  int _selectedPromoIndex = 0;
  int _videoLoadToken = 0;

  final List<Map<String, String>> _promoVideos = const [
    {'title': 'PicRent Promo', 'asset': 'assets/videos/picrent_promo.mp4'},
    {'title': 'Wedding Cinema', 'asset': 'assets/videos/wedding_cinema.mp4'},
    {'title': 'Event Recap', 'asset': 'assets/videos/event_recap.mp4'},
    {'title': 'Drone Aerial', 'asset': 'assets/videos/drone_aerial.mp4'},
  ];

  final List<String> _specialties = const [
    'Semua',
    'Wedding Cinema',
    'Event Recap',
    'Drone Aerial',
  ];

  // Harga paket dibuat berdasarkan durasi liputan, kru, peralatan, dan hasil edit.
  // Seluruh data menggunakan struktur yang sama dengan halaman Fotografer.
  final List<Map<String, dynamic>> _photographers = [
    {
      'name': 'Alvaro & Studio Visual',
      'specialty': 'Wedding Cinema',
      'experience': '7 Tahun Pengalaman',
      'gear': 'Dual Camera Sony FX3 + Sony A7S III, lensa G-Master, gimbal DJI RS 3 Pro, wireless microphone',
      'deliverables': '1 Teaser 60 Detik + 1 Wedding Highlight 5–7 Menit, resolusi 4K, color grading cinematic',
      'pricePerSession': 2850000,
      'duration': '8 Jam Liputan',
      'rating': '4.9',
      'jobs': 112,
      'bio': 'Tim videografer wedding yang berfokus pada storytelling dan dokumentasi sinematik. Setiap momen penting direkam dengan multi-camera, audio yang jernih, serta proses editing dan color grading profesional.',
      'avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=600',
      'portfolio': 'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=1400',
      'coverAsset': 'assets/images/wedding_cinema_cover.jpg',
      'portfolioImages': [
        'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=1000',
        'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=900',
        'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?q=80&w=900',
        'https://images.unsplash.com/photo-1511795409834-ef04bbd61622?q=80&w=900',
      ],
    },
    {
      'name': 'Bagas Saputra Visual',
      'specialty': 'Event Recap',
      'experience': '5 Tahun Pengalaman',
      'gear': 'Sony A7S III, lensa 16–35mm GM, DJI Ronin RS 3, LED portable, dan audio recorder',
      'deliverables': '1 Aftermovie 2–3 Menit + 1 Highlight 30 Detik, format 4K siap publikasi',
      'pricePerSession': 1750000,
      'duration': '6 Jam Liputan',
      'rating': '4.9',
      'jobs': 140,
      'bio': 'Spesialis dokumentasi seminar, konser, gathering, dan acara perusahaan. Mengutamakan pengambilan gambar dinamis, momen utama acara, serta hasil video recap dengan tempo dan warna yang konsisten.',
      'avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=600',
      'portfolio': 'https://images.unsplash.com/photo-1492691527719-9d1e07e534b4?q=80&w=1200',
      'portfolioImages': [
        'https://images.unsplash.com/photo-1492691527719-9d1e07e534b4?q=80&w=900',
        'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?q=80&w=900',
        'https://images.unsplash.com/photo-1506157786151-b8491531f063?q=80&w=900',
        'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?q=80&w=900',
      ],
    },
    {
      'name': 'SkyFrame Aerial',
      'specialty': 'Drone Aerial',
      'experience': '6 Tahun Pengalaman',
      'gear': 'DJI Mavic 3 Pro Cine, kamera Hasselblad 4/3 CMOS, baterai cadangan, dan pilot drone berpengalaman',
      'deliverables': 'Raw Footage hingga 5.1K + 1 Video Aerial Cinematic 60–90 Detik',
      'pricePerSession': 1650000,
      'duration': '2 Jam Operasional',
      'rating': '4.8',
      'jobs': 95,
      'bio': 'Menyediakan pengambilan gambar udara untuk properti, venue, wisata, dan kebutuhan komersial. Pengambilan gambar menyesuaikan kondisi cuaca, area terbang, serta ketentuan keselamatan dan perizinan lokasi.',
      'avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?q=80&w=600',
      'portfolio': 'https://images.unsplash.com/photo-1508614589041-895b88991e3e?q=80&w=1200',
      'portfolioImages': [
        'https://images.unsplash.com/photo-1508614589041-895b88991e3e?q=80&w=900',
        'https://images.unsplash.com/photo-1473973266408-ed4e27abdd47?q=80&w=900',
        'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee?q=80&w=900',
        'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?q=80&w=900',
      ],
    },
    {
      'name': 'Nara Motion Studio',
      'specialty': 'Event Recap',
      'experience': '4 Tahun Pengalaman',
      'gear': 'Canon EOS R6 Mark II, RF 24–70mm, gimbal Zhiyun, lighting, dan shotgun microphone',
      'deliverables': '1 Video Dokumentasi 3–5 Menit + File Dokumentasi Terpilih Full HD/4K',
      'pricePerSession': 1350000,
      'duration': '5 Jam Liputan',
      'rating': '4.8',
      'jobs': 87,
      'bio': 'Mendokumentasikan acara komunitas, ulang tahun, peluncuran produk, dan kegiatan kampus. Paket mencakup pengambilan gambar, penyuntingan dasar, musik berlisensi, dan penyerahan file digital.',
      'avatar': 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?q=80&w=600',
      'portfolio': 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?q=80&w=1200',
      'portfolioImages': [
        'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?q=80&w=900',
        'https://images.unsplash.com/photo-1501386761578-eac5c94b800a?q=80&w=900',
        'https://images.unsplash.com/photo-1506157786151-b8491531f063?q=80&w=900',
        'https://images.unsplash.com/photo-1492684223066-81342ee5ff30?q=80&w=900',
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
      final rows = await CatalogService().getItems('VIDEOGRAFER');
      if (!mounted || rows.isEmpty) return;
      setState(() {
        for (final row in rows) {
          _photographers.removeWhere((e) => e['id'] == row['id']);
          _photographers.add({
            ...row,
            'experience': row['experience'] ?? 'Videografer PicRent',
            'gear': row['gear'] ?? 'Peralatan produksi video',
            'deliverables': row['deliverables'] ?? 'Sesuai paket layanan',
            'duration': row['duration'] ?? 'Sesuai kesepakatan',
            'rating': row['rating'] ?? '5.0',
            'jobs': row['jobs'] ?? 0,
            'avatar': row['avatar'] ?? row['image'],
            'portfolio': row['portfolio'] ?? row['image'],
            'portfolioImages': row['portfolioImages'] ?? [row['image']],
          });
        }
      });
    } catch (e) { debugPrint('Katalog videografer: $e'); }
  }

  Future<void> _initVideo() async => _loadPromoVideo(0);

  Future<void> _loadPromoVideo(int index) async {
    if (index < 0 || index >= _promoVideos.length) return;
    final token = ++_videoLoadToken;
    final previous = _videoController;
    _videoController = null;
    await previous?.dispose();
    if (!mounted || token != _videoLoadToken) return;

    setState(() {
      _selectedPromoIndex = index;
      _videoReady = false;
      _videoError = false;
    });

    final controller = VideoPlayerController.asset(_promoVideos[index]['asset']!);
    try {
      await controller.initialize();
      if (!mounted || token != _videoLoadToken) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(true);
      await controller.setVolume(_videoMuted ? 0 : 1);
      _videoController = controller;
      setState(() => _videoReady = true);
      await controller.play();
    } catch (_) {
      await controller.dispose();
      if (!mounted || token != _videoLoadToken) return;
      setState(() {
        _videoReady = false;
        _videoError = true;
      });
    }
  }

  @override
  void dispose() {
    _videoLoadToken++;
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
        builder: (_) => VideographerDetailPage(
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
            expandedHeight: 205,
            pinned: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: textDark,
            surfaceTintColor: Colors.transparent,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.white,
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
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                        color: lavender,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: const Text(
                        'PICRENT  /  CREATIVE SERVICE',
                        style: TextStyle(color: primary, fontSize: 9,
                          fontWeight: FontWeight.w900, letterSpacing: 1.1),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Temukan Videografer Terbaik',
                      style: TextStyle(color: Color(0xFF211D2C), fontSize: 25,
                        height: 1.16, letterSpacing: -.65, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Abadikan setiap momen dengan visual cinematic dan sentuhan profesional.',
                      style: TextStyle(color: Color(0xFF777386), fontSize: 11.5, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
                  child: _buildVideoCard(),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pilih jenis layanan', style: TextStyle(
                        color: textDark, fontWeight: FontWeight.w800, fontSize: 17)),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 42,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: _specialties.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 9),
                          itemBuilder: (context, index) {
                            final specialty = _specialties[index];
                            final active = _selectedSpecialty == specialty;
                            return ChoiceChip(
                              label: Text(specialty), selected: active,
                              onSelected: (_) => setState(() => _selectedSpecialty = specialty),
                              selectedColor: primary, backgroundColor: Colors.white,
                              side: BorderSide(color: active ? primary : purpleBorder),
                              labelStyle: TextStyle(color: active ? Colors.white : textDark,
                                fontSize: 11.5, fontWeight: FontWeight.w800),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              showCheckmark: true,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: Row(children: [
                    const Expanded(child: Text('Videografer pilihan', style: TextStyle(
                      color: textDark, fontSize: 18, fontWeight: FontWeight.w900))),
                    Text('${items.length} pilihan', style: const TextStyle(
                      color: textMuted, fontSize: 11, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          ),
          if (items.isEmpty)
            const SliverToBoxAdapter(child: Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Belum ada videografer pada kategori ini.')),
            ))
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 34),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 724),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 18),
                        child: _buildPhotographerCard(items[index]),
                      ),
                    ),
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
          color: Colors.white.withOpacity(.18),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: Colors.white.withOpacity(.25)),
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
    final title = _promoVideos[_selectedPromoIndex]['title']!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: primaryDark,
            borderRadius: BorderRadius.circular(21),
            boxShadow: [BoxShadow(color: primaryDark.withOpacity(.10), blurRadius: 18,
              offset: const Offset(0, 7))],
          ),
          clipBehavior: Clip.antiAlias,
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(fit: StackFit.expand, children: [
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
                  decoration: const BoxDecoration(gradient: LinearGradient(
                    colors: [Color(0xFF29213D), Color(0xFF7563A8)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight)),
                  child: Center(child: _videoError
                    ? const Column(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.movie_creation_outlined, color: Colors.white, size: 34),
                        SizedBox(height: 8),
                        Text('Video tidak dapat dimuat', style: TextStyle(color: Colors.white)),
                      ])
                    : const CircularProgressIndicator(color: Colors.white)),
                ),
              const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
                begin: Alignment.bottomCenter, end: Alignment.topCenter,
                colors: [Color(0x990D0A18), Colors.transparent], stops: [0, .7]))),
              Positioned(left: 16, top: 16, child: _glassPill('PICRENT • VIDEO SHOWCASE')),
              Positioned(left: 18, bottom: 18, child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title.toUpperCase(), style: const TextStyle(color: Colors.white,
                    fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: .8)),
                  const SizedBox(height: 3),
                  const Text('Visual storytelling untuk momen terbaik Anda',
                    style: TextStyle(color: Colors.white70, fontSize: 10.5)),
                ],
              )),
              Positioned(left: 10, bottom: 8, child: _videoControl(
                icon: _videoController?.value.isPlaying == true
                  ? Icons.pause_rounded : Icons.play_arrow_rounded,
                tooltip: 'Putar atau jeda video',
                onTap: () {
                  final c = _videoController;
                  if (c == null || !_videoReady) return;
                  setState(() => c.value.isPlaying ? c.pause() : c.play());
                },
              )),
              Positioned(right: 10, bottom: 8, child: _videoControl(
                icon: _videoMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                tooltip: 'Atur suara video',
                onTap: () async {
                  final next = !_videoMuted;
                  setState(() => _videoMuted = next);
                  await _videoController?.setVolume(next ? 0 : 1);
                },
              )),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Jelajahi video layanan', style: TextStyle(
          color: textDark, fontSize: 12.5, fontWeight: FontWeight.w800)),
        const SizedBox(height: 9),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _promoVideos.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final selected = _selectedPromoIndex == index;
              return ChoiceChip(
                label: Text(_promoVideos[index]['title']!),
                selected: selected,
                onSelected: (_) { if (!selected) _loadPromoVideo(index); },
                selectedColor: primary,
                backgroundColor: Colors.white,
                side: BorderSide(color: selected ? primary : purpleBorder),
                labelStyle: TextStyle(color: selected ? Colors.white : textDark,
                  fontSize: 11, fontWeight: FontWeight.w800),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                showCheckmark: true,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _videoControl({required IconData icon, required String tooltip, required VoidCallback onTap}) {
    return Material(
      color: Colors.black.withOpacity(.55),
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 21),
        tooltip: tooltip,
        onPressed: onTap,
        constraints: const BoxConstraints.tightFor(width: 38, height: 38),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildPhotographerCard(Map<String, dynamic> p) {
    final portfolio = p['portfolio'] as String;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFEAE6F2)),
        boxShadow: [BoxShadow(color: const Color(0xFF21163D).withOpacity(.07),
          blurRadius: 26, offset: const Offset(0, 10))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AspectRatio(
          aspectRatio: 16 / 8.7,
          child: Stack(fit: StackFit.expand, children: [
            (p['coverAsset'] != null
                ? Image.asset(
                    p['coverAsset'] as String,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    errorBuilder: (_, __, ___) => _portfolioFallback(),
                  )
                : Image.network(
                    portfolio,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    loadingBuilder: (context, child, progress) => progress == null
                      ? child
                      : Container(color: const Color(0xFFE8E1F2), alignment: Alignment.center,
                          child: const CircularProgressIndicator(strokeWidth: 2, color: primary)),
                    errorBuilder: (_, __, ___) => _portfolioFallback(),
                  )),
            const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.bottomCenter, end: Alignment.topCenter,
              colors: [Color(0xCC171225), Color(0x00171225)], stops: [0, .78]))),
            Positioned(left: 16, top: 16, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(color: primary, borderRadius: BorderRadius.circular(30)),
              child: Text(p['specialty'] as String, style: const TextStyle(
                color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
            )),
            Positioned(right: 16, top: 16, child: _ratingPill(p)),
            Positioned(left: 18, right: 18, bottom: 17, child: Text(
              p['name'] as String,
              maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 22,
                height: 1.1, letterSpacing: -.3, fontWeight: FontWeight.w900,
                shadows: [Shadow(color: Colors.black54, blurRadius: 12)]),
            )),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 17, 18, 18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(radius: 20, backgroundColor: lavender,
                child: const Icon(Icons.videocam_rounded, color: primary, size: 20)),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p['experience'] as String, style: const TextStyle(
                  color: textMuted, fontSize: 10.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text('${p['jobs']} proyek terselesaikan', style: const TextStyle(
                  color: textDark, fontSize: 11, fontWeight: FontWeight.w800)),
              ])),
              const Icon(Icons.verified_rounded, color: Color(0xFF27A879), size: 20),
              const SizedBox(width: 4),
              const Text('Terverifikasi', style: TextStyle(color: Color(0xFF278A68),
                fontSize: 10, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 17),
            _infoLine(Icons.camera_alt_outlined, 'Peralatan produksi', p['gear']),
            const SizedBox(height: 10),
            _infoLine(Icons.movie_creation_outlined, 'Hasil video', p['deliverables']),
            const SizedBox(height: 17),
            Container(height: 1, color: const Color(0xFFF0EDF5)),
            const SizedBox(height: 15),
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('MULAI DARI', style: TextStyle(color: textMuted,
                  fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(_formatRupiah(p['pricePerSession'] as int), style: const TextStyle(
                  color: primary, fontSize: 19, fontWeight: FontWeight.w900,
                  letterSpacing: -.4)),
                const SizedBox(height: 2),
                Text(p['duration'] as String, style: const TextStyle(
                  color: textMuted, fontSize: 10.5, fontWeight: FontWeight.w600)),
              ])),
              OutlinedButton(
                onPressed: () => _openDetail(p),
                style: OutlinedButton.styleFrom(foregroundColor: primary,
                  side: const BorderSide(color: purpleBorder),
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: const Text('Detail', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 9),
              ElevatedButton.icon(
                onPressed: () => _openDetail(p),
                icon: const Icon(Icons.calendar_month_rounded, size: 16),
                label: const Text('Pesan'),
                style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white,
                  elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _portfolioFallback() => Container(
        decoration: const BoxDecoration(gradient: LinearGradient(
          colors: [Color(0xFF302444), Color(0xFF8A739C)],
          begin: Alignment.topLeft, end: Alignment.bottomRight)),
        child: const Center(child: Icon(Icons.movie_filter_rounded,
          color: Colors.white70, size: 52)),
      );

  Widget _ratingPill(Map<String, dynamic> p) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.96),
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

class VideographerDetailPage extends StatelessWidget {
  final Map<String, dynamic> photographer;
  final String apiUrl;
  final String? initialName;
  final String? initialEmail;
  final String? initialPhone;

  const VideographerDetailPage({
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
                  p['coverAsset'] != null
                      ? Image.asset(p['coverAsset'] as String, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: lavender))
                      : Image.network(p['portfolio'] as String, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(color: lavender)),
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
                  'Profil videografer',
                  [
                    _detailRow(Icons.workspace_premium_outlined, 'Pengalaman',
                        p['experience']),
                    _detailRow(Icons.photo_camera_outlined, 'Peralatan produksi',
                        p['gear']),
                    _detailRow(Icons.auto_awesome_outlined, 'Hasil video',
                        p['deliverables']),
                    _detailRow(Icons.timelapse_rounded, 'Durasi liputan',
                        p['duration']),
                    _detailRow(Icons.event_available_outlined, 'Proyek selesai',
                        '${p['jobs']} liputan'),
                  ],
                ),
                const SizedBox(height: 14),
                _sectionCard(
                  'Portofolio',
                  [
                    const Text(
                      'Contoh hasil karya videografer',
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
                          builder: (_) => VideographerCheckoutPage(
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

class VideographerCheckoutPage extends StatefulWidget {
  final Map<String, dynamic> photographer;
  final String apiUrl;
  final String? initialName;
  final String? initialEmail;
  final String? initialPhone;

  const VideographerCheckoutPage({
    super.key,
    required this.photographer,
    required this.apiUrl,
    this.initialName,
    this.initialEmail,
    this.initialPhone,
  });

  @override
  State<VideographerCheckoutPage> createState() =>
      _VideographerCheckoutPageState();
}

class _VideographerCheckoutPageState extends State<VideographerCheckoutPage> {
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
    final bookingCode = 'VG${now.millisecondsSinceEpoch}';
    final p = widget.photographer;

    final booking = <String, dynamic>{
      'booking_code': bookingCode,
      'customer_name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'customer_address': _addressController.text.trim(),
      'camera_name': 'Jasa Videografer - ${p['name']}',
      'camera_brand': 'PicRent Videographer',
      'item_type': 'VIDEOGRAFER',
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
      'service_location': _sessionCity,
      'service_address': _shootAddressController.text.trim(),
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
            builder: (_) => VideographerQrisPage(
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
            builder: (_) => VideographerReceiptPage(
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
        title: const Text('Checkout Videografer'),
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
              'Pilih tanggal, jam, dan lokasi liputan foto.',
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
                          child: Text('Biaya transport videografer',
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
                  _priceRow('Peralatan produksi', p['gear'].toString()),
                  const SizedBox(height: 8),
                  _priceRow('Hasil video', p['deliverables'].toString()),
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
                  _priceRow('Paket videografer', _money(_subtotal)),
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

class VideographerQrisPage extends StatefulWidget {
  final String bookingCode;
  final int total;
  final String apiUrl;
  final Map<String, dynamic> bookingInfo;

  const VideographerQrisPage({
    super.key,
    required this.bookingCode,
    required this.total,
    required this.apiUrl,
    required this.bookingInfo,
  });

  @override
  State<VideographerQrisPage> createState() => _VideographerQrisPageState();
}

class _VideographerQrisPageState extends State<VideographerQrisPage> {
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
          builder: (_) => VideographerReceiptPage(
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

class VideographerReceiptPage extends StatefulWidget {
  final String bookingCode;
  final int total;
  final String apiUrl;
  final Map<String, dynamic> bookingInfo;
  final String initialStatus;

  const VideographerReceiptPage({
    super.key,
    required this.bookingCode,
    required this.total,
    required this.apiUrl,
    required this.bookingInfo,
    required this.initialStatus,
  });

  @override
  State<VideographerReceiptPage> createState() =>
      _VideographerReceiptPageState();
}

class _VideographerReceiptPageState extends State<VideographerReceiptPage> {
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
                _receiptRow('Nama videografer',
                    p['photographer_name']?.toString() ?? '-'),
                _receiptRow('Paket',
                    p['photographer_specialty']?.toString() ?? '-'),
                _receiptRow('Tanggal liputan',
                    p['session_date']?.toString() ?? p['start_date']?.toString() ?? '-'),
                _receiptRow('Jam liputan',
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
