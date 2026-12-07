import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'riwayat_rental_page.dart';
import 'brand_detail_page.dart';
import 'chat_admin_page.dart';


/// Penyimpan data sesi user yang sedang login agar bisa diakses dari HomePage & Profile.
class UserSession {
  static String name = '';
  static String email = '';
  static String token = '';

  static void setFromApi(Map<String, dynamic> responseData, {String? fallbackEmail}) {
    final userMap = responseData['user'] is Map
        ? Map<String, dynamic>.from(responseData['user'])
        : responseData;

    final rawEmail = (userMap['email'] ?? fallbackEmail ?? '').toString().trim();
    final rawName = (userMap['name'] ?? '').toString().trim();

    email = rawEmail;
    token = (responseData['token'] ?? '').toString();

    if (rawName.isNotEmpty) {
      name = rawName;
    } else if (rawEmail.contains('@')) {
      name = rawEmail.split('@').first;
    } else {
      name = 'PicRent User';
    }
  }

  static void clear() {
    name = '';
    email = '';
    token = '';
  }
}

class HomePage extends StatefulWidget {
  final String? userName;
  final String? userEmail;

  const HomePage({
    super.key,
    this.userName,
    this.userEmail,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentNavIndex = 0;
  String _selectedLocation = 'Surabaya';
  final TextEditingController _searchController = TextEditingController();
  String? _editedProfileName;
  String? _editedProfileEmail;

  late final VideoPlayerController _promoVideoController =
      VideoPlayerController.asset('assets/videos/picrent_promo.mp4');

  bool _promoVideoReady = false;
  bool _promoVideoFailed = false;
  bool _promoVideoMuted = true;

  // Palet warna PicRent: soft purple, lavender, dan clean white.
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryLight = Color(0xFF8B6CFF);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color purpleSoft = Color(0xFFE7DEFF);
  static const Color purpleBorder = Color(0xFFE5DDFB);
  static const Color background = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);


  final List<Map<String, dynamic>> _services = [
    {
      'title': 'Sewa Kamera',
      'subtitle': 'Mirrorless & DSLR',
      'icon': Icons.photo_camera_rounded,
      'color': const Color(0xFF6038E8),
    },
    {
      'title': 'Sewa Lensa',
      'subtitle': 'Prime & Telezoom',
      'icon': Icons.camera_rounded,
      'color': const Color(0xFF8B6CFF),
    },
    {
      'title': 'Fotografer',
      'subtitle': 'Wisuda & Event',
      'icon': Icons.camera_enhance_rounded,
      'color': const Color(0xFFB18CFF),
    },
    {
      'title': 'Videografer',
      'subtitle': 'Reels & Cinematic',
      'icon': Icons.videocam_rounded,
      'color': const Color(0xFF6F64D8),
    },
  ];

  final List<Map<String, dynamic>> _brands = [
    {'name': 'SONY', 'series': 'Alpha & FX', 'color': const Color(0xFF1E1E24)},
    {'name': 'Canon', 'series': 'EOS R Series', 'color': const Color(0xFFC62828)},
    {'name': 'Nikon', 'series': 'Z Series', 'color': const Color(0xFFB38600)},
    {'name': 'FUJIFILM', 'series': 'X & GFX', 'color': const Color(0xFF1F6391)},
    {'name': 'DJI', 'series': 'Drone & Ronin', 'color': const Color(0xFF2F3744)},
    {'name': 'LUMIX', 'series': 'S & GH Series', 'color': const Color(0xFF1F7A68)},
  ];

  // Featured cameras mengikuti data dan nama aset yang digunakan di sewa_kamera_page.dart.
  // Harga, tipe, badge, dan gambar memakai katalog kamera yang sama.
  final List<Map<String, dynamic>> _cameras = [
    {
      'name': 'Sony Alpha A7 IV',
      'type': 'SONY • MIRRORLESS',
      'price': 350000,
      'rating': '4.8',
      'image': 'images/sony_a7iv.jpg',
      'tag': 'Terlaris',
    },
    {
      'name': 'Sony FX3 Cinema Line',
      'type': 'SONY • CINEMA',
      'price': 650000,
      'rating': '4.8',
      'image': 'images/sony_fx3.jpg',
      'tag': 'Cinema',
    },
    {
      'name': 'Sony Alpha A7 III',
      'type': 'SONY • MIRRORLESS',
      'price': 275000,
      'rating': '4.8',
      'image': 'images/sony_alpha7iii.jpg',
      'tag': 'Full-Frame',
    },
    {
      'name': 'Sony ZV-E10',
      'type': 'SONY • MIRRORLESS',
      'price': 180000,
      'rating': '4.8',
      'image': 'images/sony_zv.jpg',
      'tag': 'Vlogger',
    },
  ];

  // Getter nama tampilan user yang sedang login (otomatis huruf kapital di awal kata)
  String get _displayUserName {
    final raw = (_editedProfileName?.trim().isNotEmpty == true)
        ? _editedProfileName!.trim()
        : (widget.userName?.trim().isNotEmpty == true)
        ? widget.userName!.trim()
        : (UserSession.name.trim().isNotEmpty
            ? UserSession.name.trim()
            : 'PicRent User');

    return raw
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  // Getter email tampilan user yang sedang login
  String get _displayUserEmail {
    if (_editedProfileEmail?.trim().isNotEmpty == true) {
      return _editedProfileEmail!.trim();
    }
    if (widget.userEmail?.trim().isNotEmpty == true) {
      return widget.userEmail!.trim();
    }
    if (UserSession.email.trim().isNotEmpty) {
      return UserSession.email.trim();
    }
    return 'user@picrent.id';
  }

  // Khusus request riwayat rental: jangan kirim email contoh/placeholder.
  String? get _rentalUserEmail {
    final widgetEmail = widget.userEmail?.trim() ?? '';
    if (widgetEmail.isNotEmpty) return widgetEmail;

    final sessionEmail = UserSession.email.trim();
    if (sessionEmail.isNotEmpty) return sessionEmail;

    return null;
  }

  @override
  void initState() {
    super.initState();
    _initializePromoVideo();
  }

  Future<void> _initializePromoVideo() async {
    try {
      await _promoVideoController.initialize();
      await _promoVideoController.setLooping(true);
      await _promoVideoController.setVolume(0);
      await _promoVideoController.play();

      if (!mounted) return;
      setState(() => _promoVideoReady = true);
    } catch (e) {
      debugPrint('Gagal memuat video promosi: $e');
      if (!mounted) return;
      setState(() => _promoVideoFailed = true);
    }
  }

  @override
  void dispose() {
    _promoVideoController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openSearchPage() {
    FocusScope.of(context).unfocus();

    Navigator.pushNamed(
      context,
      '/items',
      arguments: _searchController.text.trim(),
    );
  }

  void _openServicePage(String title) {
    final routes = <String, String>{
      'Sewa Kamera': '/sewa-kamera',
      'Sewa Lensa': '/sewa-lensa',
      'Fotografer': '/fotografer',
      'Videografer': '/videografer',
    };

    final route = routes[title];
    if (route == null) {
      _showMessage('Halaman $title belum tersedia.');
      return;
    }

    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      extendBody: true,
      body: IndexedStack(
        index: _currentNavIndex,
        children: [
          _buildHomeTab(),
          RiwayatRentalPage(
            // Email diambil dari akun yang sedang login, bukan email placeholder.
            email: _rentalUserEmail,
            onNavigationSelected: (index) {
              if (!mounted) return;
              setState(() => _currentNavIndex = index);
            },
          ),
          const ChatAdminPage(),
          _buildAccountTab(),
        ],
      ),
      // RiwayatRentalPage sudah memiliki bottom navigation sendiri.
      // Sembunyikan navigasi HomePage saat tab Rental aktif agar tidak dobel.
      bottomNavigationBar:
          _currentNavIndex == 1 ? null : _buildFloatingBottomNav(),
    );
  }

  Widget _buildHomeTab() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              20,
              MediaQuery.of(context).padding.top + 14,
              20,
              18,
            ),
            decoration: const BoxDecoration(color: background),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopLocationBar(),
                const SizedBox(height: 16),
                _buildPromoVideoCard(),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildSearchBar()),
        SliverToBoxAdapter(child: _buildServiceSection()),
        SliverToBoxAdapter(child: _buildTopBrandsSection()),
        SliverToBoxAdapter(child: _buildClosestGearCard()),
        SliverToBoxAdapter(
          child: _buildCameraSectionHeader(),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.67,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildCameraCard(_cameras[index]),
              childCount: _cameras.length,
            ),
          ),
        ),
      ],
    );
  }

  // Header dengan sapaan nama user yang sedang login.
  Widget _buildTopLocationBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF0EBFF), Color(0xFFF9F7FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: purpleBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primaryLight, primary],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(0.20),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.camera_alt_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HI, WELCOME BACK',
                  style: TextStyle(
                    color: primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.35,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Hi, $_displayUserName 👋',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.35,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _showMessage('Belum ada notifikasi baru.'),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: primary,
                  size: 23,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromoVideoCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        width: double.infinity,
        height: 218,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_promoVideoReady && !_promoVideoFailed)
              FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: _promoVideoController.value.size.width,
                  height: _promoVideoController.value.size.height,
                  child: VideoPlayer(_promoVideoController),
                ),
              )
            else
              Container(
                color: const Color(0xFF24212D),
                child: Center(
                  child: Icon(
                    _promoVideoFailed
                        ? Icons.video_library_outlined
                        : Icons.movie_creation_outlined,
                    color: Colors.white54,
                    size: 46,
                  ),
                ),
              ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0xC9000000),
                      Color(0x45000000),
                      Color(0x08000000),
                    ],
                    stops: [0.0, 0.48, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 76,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.20),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.white38),
                    ),
                    child: const Text(
                      'PICRENT VISUAL EXPERIENCE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Every Frame Tells a Story.',
                    maxLines: 2,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Temukan gear terbaik untuk ceritamu.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Row(
                children: [
                  _videoControlButton(
                    icon: _promoVideoMuted
                        ? Icons.volume_off_rounded
                        : Icons.volume_up_rounded,
                    onTap: _togglePromoVideoSound,
                  ),
                  const SizedBox(width: 7),
                  _videoControlButton(
                    icon: _promoVideoReady &&
                            _promoVideoController.value.isPlaying
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    onTap: _togglePromoVideoPlayback,
                  ),
                ],
              ),
            ),
            if (!_promoVideoReady && !_promoVideoFailed)
              const Positioned(
                left: 18,
                top: 18,
                child: Text(
                  'Menyiapkan video...',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (_promoVideoFailed)
              const Positioned(
                left: 18,
                top: 18,
                right: 72,
                child: Text(
                  'Video belum dapat diputar. Periksa assets/videos/picrent_promo.mp4 dan pubspec.yaml.',
                  maxLines: 2,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _videoControlButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withOpacity(0.35),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      ),
    );
  }

  Future<void> _togglePromoVideoPlayback() async {
    if (!_promoVideoReady || _promoVideoFailed) return;

    if (_promoVideoController.value.isPlaying) {
      await _promoVideoController.pause();
    } else {
      await _promoVideoController.play();
    }

    if (mounted) setState(() {});
  }

  Future<void> _togglePromoVideoSound() async {
    if (!_promoVideoReady || _promoVideoFailed) return;

    _promoVideoMuted = !_promoVideoMuted;
    await _promoVideoController.setVolume(_promoVideoMuted ? 0 : 1);

    if (mounted) setState(() {});
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFF0ECFF), Color(0xFFF8F6FF)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: purpleBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: primary, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _openSearchPage(),
                decoration: const InputDecoration(
                  hintText: 'Cari nama kamera atau tipe kamera...',
                  hintStyle: TextStyle(fontSize: 12, color: textMuted),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
                style: const TextStyle(
                  fontSize: 13,
                  color: textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: primary,
              borderRadius: BorderRadius.circular(11),
              child: InkWell(
                borderRadius: BorderRadius.circular(11),
                onTap: _openSearchPage,
                child: const SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Jelajahi Layanan', 'See All'),
        SizedBox(
          height: 108,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _services.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final item = _services[index];
              final color = item['color'] as Color;

              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(19),
                child: InkWell(
                  borderRadius: BorderRadius.circular(19),
                  onTap: () => _openServicePage(
                    item['title'] as String,
                  ),
                  child: Container(
                    width: 130,
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(color: purpleBorder),
                      boxShadow: [
                        BoxShadow(
                          color: primary.withOpacity(0.045),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(
                            item['icon'] as IconData,
                            color: color,
                            size: 22,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['title'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item['subtitle'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTopBrandsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Top Brands', 'See All'),
        SizedBox(
          height: 86,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _brands.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final brand = _brands[index];
              final name = brand['name'] as String;
              final series = brand['series'] as String;
              final color = brand['color'] as Color;

              return Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BrandDetailPage(
                          brandName: name,
                          series: series,
                          brandColor: color,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 94,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: purpleBorder),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name,
                            style: TextStyle(
                              color: color,
                              fontSize: name == 'FUJIFILM' ? 13 : 16,
                              fontWeight: FontWeight.w900,
                              letterSpacing: name == 'SONY' ? 1.4 : -0.3,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          series,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 8.5,
                            color: textMuted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildClosestGearCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 4),
      child: Material(
        color: primaryDark,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _showLocationPicker,
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF281B50), Color(0xFF49318D)],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 84,
                  height: 58,
                  decoration: BoxDecoration(
                    color: lavender,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.map_rounded,
                        color: primary.withOpacity(0.25),
                        size: 42,
                      ),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: const BoxDecoration(
                          color: primaryDark,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Find Your Gear',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Kamera & kru terdekat',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        _selectedLocation,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String action) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: textDark,
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _showMessage('Menampilkan semua $title'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                action,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraCard(Map<String, dynamic> camera) {
    final imagePath = (camera['image'] as String?)?.trim() ?? '';
    final price = (camera['price'] as num?)?.toInt() ?? 0;
    final isNetworkImage = imagePath.startsWith('http://') || imagePath.startsWith('https://');

    Widget cameraImage() {
      if (imagePath.isEmpty) {
        return const Center(child: Icon(Icons.photo_camera_rounded, color: primary, size: 38));
      }
      if (isNetworkImage) {
        return Image.network(
          imagePath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Center(
            child: Icon(Icons.photo_camera_rounded, color: primary, size: 38),
          ),
        );
      }
      return Image.asset(
        imagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.photo_camera_rounded, color: primary, size: 38),
        ),
      );
    }


    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _openServicePage('Sewa Kamera'),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: purpleBorder),
            boxShadow: [
              BoxShadow(color: primaryDark.withOpacity(0.035), blurRadius: 14, offset: const Offset(0, 6)),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        color: const Color(0xFFF1EFF8),
                        padding: const EdgeInsets.all(10),
                        child: cameraImage(),
                      ),
                      Positioned(top: 9, left: 9, child: _cameraBadge((camera['tag'] as String?) ?? 'Pilihan')),
                      Positioned(
                        top: 9,
                        right: 9,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
                          decoration: BoxDecoration(color: Colors.white.withOpacity(0.95), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star_rounded, color: Color(0xFFFFB547), size: 12),
                              const SizedBox(width: 3),
                              Text((camera['rating'] ?? '4.8').toString(), style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, color: textDark)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text((camera['type'] ?? 'KAMERA').toString().toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 8, letterSpacing: 0.5, fontWeight: FontWeight.w800, color: textMuted)),
                            const SizedBox(height: 5),
                            Text((camera['name'] ?? 'Kamera').toString(), maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5, height: 1.15, fontWeight: FontWeight.w800, color: textDark)),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('${_formatCameraPrice(price)}', maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: primary)),
                                const Text('/hari', style: TextStyle(fontSize: 9, color: textMuted)),
                              ]),
                            ),
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(gradient: const LinearGradient(colors: [primaryLight, primary]), borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                            ),
                          ],
                        ),
                      ],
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

  String _formatCameraPrice(int price) {
    final digits = price.toString();
    final out = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      out.write(digits[i]);
      final remaining = digits.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) out.write('.');
    }
    return 'Rp ${out.toString()}';
  }


  Widget _buildCameraSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Kamera Pilihan', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, letterSpacing: -0.3, color: textDark)),
            SizedBox(height: 3),
            Text('Gear untuk kebutuhan foto dan video', style: TextStyle(fontSize: 10.5, color: textMuted)),
          ])),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _openServicePage('Sewa Kamera'),
            child: const Padding(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4), child: Text('Lihat Semua', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: primary))),
          ),
        ],
      ),
    );
  }

  Widget _cameraBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: primaryDark,
        ),
      ),
    );
  }

  Widget _buildFloatingBottomNav() {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: purpleBorder.withOpacity(0.7)),
          boxShadow: [
            BoxShadow(
              color: primaryDark.withOpacity(0.10),
              blurRadius: 22,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Row(
          children: [
            _navItem(0, Icons.home_rounded, 'Home'),
            _navItem(1, Icons.camera_alt_rounded, 'Rental'),
            _navItem(2, Icons.chat_bubble_rounded, 'Chat Admin'),
            _navItem(3, Icons.person_rounded, 'Profile'),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final active = _currentNavIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _currentNavIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            gradient: active
                ? const LinearGradient(
                    colors: [Color(0xFFF0EBFF), Color(0xFFE9E1FF)],
                  )
                : null,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 22,
                color: active ? primary : textMuted,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                  color: active ? primary : textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFakeStoreMap(String city) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: SizedBox(
                    width: 42,
                    child: Divider(thickness: 4, color: Color(0xFFE8E5EF)),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Lokasi PicRent $city',
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: SizedBox(
                    height: 245,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CustomPaint(painter: _FakeMapPainter()),
                        Positioned(
                          left: 18,
                          top: 18,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.94),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              city.toUpperCase(),
                              style: const TextStyle(
                                color: primaryDark,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                        const Align(
                          alignment: Alignment(0.12, -0.02),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.location_on_rounded, color: Color(0xFF6038E8), size: 48),
                              Icon(Icons.circle, color: Color(0xFF6038E8), size: 9),
                            ],
                          ),
                        ),
                        Positioned(
                          right: 14,
                          bottom: 14,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(.94),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.my_location_rounded, color: primary, size: 18),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F6FF),
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: purpleBorder),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: lavender,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(Icons.storefront_rounded, color: primary),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('PicRent Store', style: TextStyle(fontWeight: FontWeight.w800, color: textDark)),
                            SizedBox(height: 3),
                            Text('Ilustrasi lokasi toko', style: TextStyle(fontSize: 11, color: textMuted)),
                          ],
                        ),
                      ),
                      const Icon(Icons.verified_rounded, color: primary, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Peta ini merupakan ilustrasi tampilan aplikasi, bukan peta navigasi atau alamat toko sebenarnya.',
                  style: TextStyle(fontSize: 11, color: textMuted, height: 1.4),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLocationPicker() {
    const locations = <String>['Surabaya', 'Sidoarjo'];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: SizedBox(
                    width: 42,
                    child: Divider(thickness: 4, color: Color(0xFFE8E5EF)),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Pilih Lokasi Toko',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: textDark),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Pilih area untuk melihat ilustrasi lokasi PicRent.',
                  style: TextStyle(fontSize: 12, color: textMuted),
                ),
                const SizedBox(height: 14),
                ...locations.map(
                  (city) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F6FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: purpleBorder),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(13)),
                        child: const Icon(Icons.location_on_rounded, color: primary),
                      ),
                      title: Text(city, style: const TextStyle(color: textDark, fontWeight: FontWeight.w800)),
                      subtitle: const Text('Lihat peta ilustrasi', style: TextStyle(fontSize: 11, color: textMuted)),
                      trailing: const Icon(Icons.chevron_right_rounded, color: primary, size: 22),
                      onTap: () {
                        setState(() => _selectedLocation = city);
                        Navigator.pop(sheetContext);
                        _showFakeStoreMap(city);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSimpleTab({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF0EBFF), Color(0xFFE7DEFF)],
                ),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Icon(icon, color: primary, size: 38),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: textMuted, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 115),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [primaryLight, primary]),
              borderRadius: BorderRadius.circular(26),
            ),
            child: const Icon(Icons.person_rounded, color: Colors.white, size: 40),
          ),
          const SizedBox(height: 12),
          Text(_displayUserName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: textDark)),
          const SizedBox(height: 4),
          Text(_displayUserEmail, style: const TextStyle(color: textMuted, fontSize: 12)),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _showEditProfileDialog,
            icon: const Icon(Icons.edit_rounded, size: 17),
            label: const Text('Edit Profil'),
            style: OutlinedButton.styleFrom(
              foregroundColor: primary,
              side: const BorderSide(color: purpleBorder),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
            ),
          ),
          const SizedBox(height: 22),
          _accountMenu(Icons.receipt_long_rounded, 'Riwayat Sewa & Jasa', _openRentalHistory),
          _accountMenu(Icons.location_on_outlined, 'Alamat Lokasi Toko', _openAddressPage),
          _accountMenu(Icons.help_outline_rounded, 'Pusat Bantuan', _openChatAdmin),
          const SizedBox(height: 14),
          _buildChatAdminCard(),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _confirmLogout,
              icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
              label: const Text('Keluar Akun', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFFF2DADA)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _accountMenu(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: purpleBorder)),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(icon, color: primary),
          title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textDark)),
          trailing: const Icon(Icons.chevron_right_rounded, color: textMuted),
          onTap: onTap,
        ),
      ),
    );
  }


  Widget _buildChatAdminCard() {
    return Material(
      color: const Color(0xFFF1ECFF),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: _openChatAdmin,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: purpleBorder)),
          child: Row(children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.chat_rounded, color: primary)),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Butuh bantuan?', style: TextStyle(fontWeight: FontWeight.w800, color: textDark)),
              SizedBox(height: 3), Text('Hubungi Admin PicRent melalui chat', style: TextStyle(fontSize: 11, color: textMuted)),
            ])),
            const Icon(Icons.arrow_forward_rounded, color: primary),
          ]),
        ),
      ),
    );
  }


  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: _displayUserName);
    final emailController = TextEditingController(text: _displayUserEmail);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profil'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameController, textCapitalization: TextCapitalization.words, decoration: const InputDecoration(labelText: 'Nama')),
          const SizedBox(height: 12),
          TextField(controller: emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email')),
          const SizedBox(height: 8),
          const Text('Perubahan ini hanya tersimpan sementara di tampilan aplikasi.', style: TextStyle(fontSize: 11, color: textMuted)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          FilledButton(onPressed: () {
            final name = nameController.text.trim();
            final email = emailController.text.trim();
            if (name.isEmpty || email.isEmpty || !email.contains('@')) {
              _showMessage('Masukkan nama dan email yang valid.');
              return;
            }
            setState(() { _editedProfileName = name; _editedProfileEmail = email; });
            Navigator.pop(dialogContext);
            _showMessage('Profil tampilan berhasil diperbarui.');
          }, child: const Text('Simpan')),
        ],
      ),
    ).then((_) { nameController.dispose(); emailController.dispose(); });
  }


  void _openRentalHistory() {
    setState(() => _currentNavIndex = 1);
  }


  void _openChatAdmin() {
    setState(() => _currentNavIndex = 2);
  }


  void _openAddressPage() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const _PicRentAddressPage()));
  }


  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun PicRent?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Keluar', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      UserSession.clear();
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }


  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: primaryDark,
        ),
      );
  }
}

/// Peta dekoratif/fiktif untuk preview lokasi di aplikasi PicRent.
class _FakeMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFEAF0E8);
    canvas.drawRect(Offset.zero & size, bg);

    final park = Paint()..color = const Color(0xFFD6E8D2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * .04, size.height * .12, size.width * .28, size.height * .27), const Radius.circular(18)),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(size.width * .69, size.height * .58, size.width * .25, size.height * .27), const Radius.circular(18)),
      park,
    );

    final minor = Paint()
      ..color = Colors.white
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final major = Paint()
      ..color = const Color(0xFFF8DFA9)
      ..strokeWidth = 17
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final paths = <Path>[
      Path()..moveTo(-10, size.height * .72)..cubicTo(size.width * .25, size.height * .55, size.width * .55, size.height * .82, size.width + 10, size.height * .40),
      Path()..moveTo(size.width * .18, -10)..cubicTo(size.width * .30, size.height * .28, size.width * .52, size.height * .54, size.width * .42, size.height + 10),
      Path()..moveTo(size.width * .78, -10)..cubicTo(size.width * .62, size.height * .25, size.width * .83, size.height * .55, size.width * .72, size.height + 10),
      Path()..moveTo(-10, size.height * .25)..lineTo(size.width + 10, size.height * .83),
    ];
    canvas.drawPath(paths[0], major);
    for (final path in paths.skip(1)) {
      canvas.drawPath(path, minor);
    }

    _paintLabel(canvas, 'AREA KOMERSIAL', Offset(size.width * .07, size.height * .48));
    _paintLabel(canvas, 'JALAN UTAMA', Offset(size.width * .62, size.height * .18));
    _paintLabel(canvas, 'KAWASAN KOTA', Offset(size.width * .48, size.height * .88));
  }

  void _paintLabel(Canvas canvas, String text, Offset position) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: Color(0xFF829080),
          fontSize: 8,
          fontWeight: FontWeight.w700,
          letterSpacing: .5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}


class _PicRentAddressPage extends StatelessWidget {
  const _PicRentAddressPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(title: const Text('Alamat Lokasi Toko'), backgroundColor: Colors.white, foregroundColor: const Color(0xFF19172A)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity, padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE5DDFB))),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.location_on_rounded, color: Color(0xFF6038E8), size: 30),
              SizedBox(height: 10), Text('Lokasi Toko PicRent', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              SizedBox(height: 6), Text('Informasi lokasi toko PicRent akan ditampilkan di halaman ini.', style: TextStyle(color: Color(0xFF89859E), height: 1.4)),
            ]),
          ),
          const SizedBox(height: 14),
          const Text('Alamat lengkap toko belum dicantumkan. Pastikan informasi lokasi resmi tersedia sebelum pelanggan datang langsung.', style: TextStyle(color: Color(0xFF89859E), height: 1.45)),
        ]),
      ),
    );
  }
}
