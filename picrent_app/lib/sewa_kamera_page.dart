import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:qr_flutter/qr_flutter.dart';


import 'package:flutter/material.dart';
import 'services/catalog_service.dart';
import 'package:video_player/video_player.dart';

// Pastikan homepage.dart berada pada folder lib yang sama dengan file ini.
import 'homepage.dart';

// ============================================================
// DATA KAMERA
// ============================================================

Map<String, dynamic> createCamera({
  required String name,
  required String brand,
  required String category,
  required String spec,
  required String sensor,
  required String videoSpec,
  required String mount,
  required String iso,
  required String weight,
  required String description,
  required int price,
  required String badge,
  required String image,
  String? location,
}) {
  String series;

  switch (brand) {
    case 'SONY':
      series = 'Alpha & FX';
      break;
    case 'Canon':
      series = 'EOS R Series';
      break;
    case 'Nikon':
      series = 'Z Series';
      break;
    case 'FUJIFILM':
      series = 'X & GFX';
      break;
    case 'DJI':
      series = 'Drone & Ronin';
      break;
    default:
      series = 'S & GH Series';
  }

  return {
    'name': name,
    'brand': brand,
    'series': series,
    'category': category,
    'spec': spec,
    'sensor': sensor,
    'videoSpec': videoSpec,
    'mount': mount,
    'iso': iso,
    'weight': weight,
    'location': location ?? 'Sidoarjo / Surabaya',
    'deposit': 'KTP / SIM Aktif',
    'includes': [
      'Unit $name',
      'Baterai original',
      'Charger',
      'Kartu memori sesuai perangkat',
      'Tas kamera / pelindung',
    ],
    'description': description,
    'price': price,
    'rating': '4.8',
    'reviews': 35,
    'badge': badge,
    'image': image,
  };
}


Widget _cameraCatalogImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  ImageErrorWidgetBuilder? errorBuilder,
}) {
  final fallback = errorBuilder ??
      (_, __, ___) => const Center(
            child: Icon(
              Icons.photo_camera_rounded,
              color: Color(0xFF6038E8),
            ),
          );

  if (path.startsWith('http://') || path.startsWith('https://')) {
    return Image.network(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: fallback,
    );
  }

  return Image.asset(
    path,
    width: width,
    height: height,
    fit: fit,
    errorBuilder: fallback,
  );
}

final List<Map<String, dynamic>> cameraData = [
  // ==========================================================
  // SONY (4 KAMERA)
  // ==========================================================

  createCamera(
    name: 'Sony Alpha A7 IV',
    brand: 'SONY',
    category: 'Mirrorless',
    spec: '33MP Full-Frame • 4K 60p 10-Bit',
    sensor: '33.0 MP Exmor R CMOS Full-Frame',
    videoSpec: '4K 60p 10-bit 4:2:2 • S-Log3',
    mount: 'Sony E-Mount',
    iso: 'ISO 100 – 51.200',
    weight: '658 gram',
    description:
        'Kamera hybrid profesional untuk fotografi dan videografi. Memiliki autofocus cepat, kualitas gambar tajam, serta warna yang natural.',
    price: 350000,
    badge: 'Terlaris',
    image:
        'images/sony_a7iv.jpg',
  ),

  createCamera(
    name: 'Sony FX3 Cinema Line',
    brand: 'SONY',
    category: 'Cinema',
    spec: 'Full-Frame • Dual Base ISO',
    sensor: '10.2 MP Full-Frame CMOS',
    videoSpec: '4K 120p • S-Log3',
    mount: 'Sony E-Mount',
    iso: 'Dual Base ISO 800 / 12.800',
    weight: '715 gram',
    description:
        'Kamera cinema profesional untuk produksi film, iklan, wedding, dan video komersial.',
    price: 650000,
    badge: 'Cinema',
    image:
        'images/sony_fx3.jpg',
  ),

  createCamera(
    name: 'Sony Alpha A7 III',
    brand: 'SONY',
    category: 'Mirrorless',
    spec: '24.2MP Full-Frame • 4K Video',
    sensor: '24.2 MP Exmor R CMOS',
    videoSpec: '4K 30p • Full HD 120p',
    mount: 'Sony E-Mount',
    iso: 'ISO 100 – 51.200',
    weight: '650 gram',
    description:
        'Kamera full-frame serbaguna untuk portrait, landscape, dokumentasi acara, dan video.',
    price: 275000,
    badge: 'Full-Frame',
    image:
        'images/sony_alpha7iii.jpg',
  ),

  createCamera(
    name: 'Sony ZV-E10',
    brand: 'SONY',
    category: 'Mirrorless',
    spec: '24.2MP APS-C • 4K Video',
    sensor: '24.2 MP APS-C CMOS',
    videoSpec: '4K 30p • Product Showcase',
    mount: 'Sony E-Mount',
    iso: 'ISO 100 – 32.000',
    weight: '343 gram',
    description:
        'Kamera ringan untuk vlogging, YouTube, TikTok, dan pembuatan konten sehari-hari.',
    price: 180000,
    badge: 'Vlogger',
    image:
        'images/sony_zv.jpg',
  ),

  // ==========================================================
  // CANON (4 KAMERA)
  // ==========================================================

  createCamera(
    name: 'Canon EOS R6 Mark II',
    brand: 'Canon',
    category: 'Mirrorless',
    spec: '24.2MP Full-Frame • 40fps',
    sensor: '24.2 MP Full-Frame CMOS',
    videoSpec: '4K 60p • Canon Log 3',
    mount: 'Canon RF-Mount',
    iso: 'ISO 100 – 102.400',
    weight: '670 gram',
    description:
        'Kamera dengan autofocus cepat dan kemampuan burst tinggi untuk olahraga, konser, dan wedding.',
    price: 380000,
    badge: 'Pro Choice',
    image:
        'images/canon_eos6.jpg',
  ),

  createCamera(
    name: 'Canon EOS R50',
    brand: 'Canon',
    category: 'Mirrorless',
    spec: '24.2MP APS-C • 4K 30p',
    sensor: '24.2 MP APS-C CMOS',
    videoSpec: '4K 30p • Dual Pixel AF',
    mount: 'Canon RF-Mount',
    iso: 'ISO 100 – 32.000',
    weight: '375 gram',
    description:
        'Mirrorless ringan yang cocok untuk pemula, fotografi keluarga, dan konten kreator.',
    price: 190000,
    badge: 'Pemula',
    image:
        'images/canon_eosr50.jpg',
  ),

  createCamera(
    name: 'Canon EOS R7',
    brand: 'Canon',
    category: 'Mirrorless',
    spec: '32.5MP APS-C • 4K 60p',
    sensor: '32.5 MP APS-C CMOS',
    videoSpec: '4K 60p • Canon Log 3',
    mount: 'Canon RF-Mount',
    iso: 'ISO 100 – 32.000',
    weight: '612 gram',
    description:
        'Kamera APS-C berperforma tinggi untuk fotografi olahraga, satwa, dan aksi.',
    price: 300000,
    badge: 'Action',
    image:
        'images/canon_r7.jpg',
  ),

  createCamera(
    name: 'Canon EOS 90D',
    brand: 'Canon',
    category: 'DSLR',
    spec: '32.5MP APS-C • 4K Video',
    sensor: '32.5 MP APS-C CMOS',
    videoSpec: '4K 30p • Full HD 120p',
    mount: 'Canon EF / EF-S',
    iso: 'ISO 100 – 25.600',
    weight: '701 gram',
    description:
        'DSLR dengan kontrol manual lengkap untuk belajar fotografi dan dokumentasi acara.',
    price: 230000,
    badge: 'DSLR',
    image:
        'images/canon_90d.jpg',
  ),

  // ==========================================================
  // NIKON (4 KAMERA)
  // ==========================================================

  createCamera(
    name: 'Nikon Z6 III',
    brand: 'Nikon',
    category: 'Mirrorless',
    spec: '24.5MP Full-Frame • 6K RAW',
    sensor: '24.5 MP Partially Stacked CMOS',
    videoSpec: '6K 60p N-RAW • 4K 120p',
    mount: 'Nikon Z-Mount',
    iso: 'ISO 100 – 64.000',
    weight: '760 gram',
    description:
        'Kamera full-frame dengan kemampuan video RAW dan autofocus yang responsif.',
    price: 375000,
    badge: 'Z Series',
    image:
        'images/nikon_z6.jpg',
  ),

  createCamera(
    name: 'Nikon Z5',
    brand: 'Nikon',
    category: 'Mirrorless',
    spec: '24.3MP Full-Frame • 4K',
    sensor: '24.3 MP Full-Frame CMOS',
    videoSpec: '4K 30p • 5-Axis Stabilization',
    mount: 'Nikon Z-Mount',
    iso: 'ISO 100 – 51.200',
    weight: '675 gram',
    description:
        'Mirrorless full-frame untuk portrait, landscape, dan dokumentasi dengan hasil detail.',
    price: 250000,
    badge: 'Full-Frame',
    image:
        'images/nikon_z5.jpg',
  ),

  createCamera(
    name: 'Nikon Z fc',
    brand: 'Nikon',
    category: 'Mirrorless',
    spec: '20.9MP APS-C • Retro Design',
    sensor: '20.9 MP DX CMOS',
    videoSpec: '4K 30p • Full HD 120p',
    mount: 'Nikon Z-Mount',
    iso: 'ISO 100 – 51.200',
    weight: '445 gram',
    description:
        'Kamera bergaya retro dengan bodi ringan untuk street photography dan traveling.',
    price: 220000,
    badge: 'Retro',
    image:
        'images/nikon_zfc.jpg',
  ),

  createCamera(
    name: 'Nikon D7500',
    brand: 'Nikon',
    category: 'DSLR',
    spec: '20.9MP DX • 4K UHD',
    sensor: '20.9 MP DX CMOS',
    videoSpec: '4K UHD 30p • Full HD',
    mount: 'Nikon F-Mount',
    iso: 'ISO 100 – 51.200',
    weight: '720 gram',
    description:
        'DSLR tangguh untuk fotografi kegiatan luar ruang, olahraga, dan perjalanan.',
    price: 210000,
    badge: 'DSLR',
    image:
        'images/nikon_d7500.jpg',
  ),

  // ==========================================================
  // FUJIFILM (4 KAMERA)
  // ==========================================================

  createCamera(
    name: 'Fujifilm X-T5',
    brand: 'FUJIFILM',
    category: 'Mirrorless',
    spec: '40.2MP APS-C • Film Simulations',
    sensor: '40.2 MP X-Trans CMOS 5 HR',
    videoSpec: '6.2K 30p • F-Log2',
    mount: 'Fujifilm X-Mount',
    iso: 'ISO 125 – 12.800',
    weight: '557 gram',
    description:
        'Kamera dengan desain klasik dan resolusi tinggi serta simulasi film khas Fujifilm.',
    price: 280000,
    badge: 'Estetik',
    image:
        'images/fuji_xt5.jpg',
  ),

  createCamera(
    name: 'Fujifilm X-S20',
    brand: 'FUJIFILM',
    category: 'Mirrorless',
    spec: '26.1MP APS-C • 6.2K Video',
    sensor: '26.1 MP X-Trans CMOS 4',
    videoSpec: '6.2K 30p • 4K 60p',
    mount: 'Fujifilm X-Mount',
    iso: 'ISO 160 – 12.800',
    weight: '491 gram',
    description:
        'Mirrorless hybrid dengan stabilisasi dalam bodi untuk foto dan video kreatif.',
    price: 260000,
    badge: 'Hybrid',
    image:
        'images/fuji_xs20.jpg',
  ),

  createCamera(
    name: 'Fujifilm X100V',
    brand: 'FUJIFILM',
    category: 'Mirrorless',
    spec: '26.1MP APS-C • Fixed Lens',
    sensor: '26.1 MP X-Trans CMOS 4',
    videoSpec: '4K 30p • Film Simulation',
    mount: 'Fixed Fujinon 23mm Lens',
    iso: 'ISO 160 – 12.800',
    weight: '478 gram',
    description:
        'Kamera compact premium untuk street photography dan kebutuhan traveling.',
    price: 320000,
    badge: 'Compact',
    image:
        'images/fuji_x100.jpg',
  ),

  createCamera(
    name: 'Fujifilm GFX 50S II',
    brand: 'FUJIFILM',
    category: 'Mirrorless',
    spec: '51.4MP Medium Format',
    sensor: '51.4 MP Medium Format CMOS',
    videoSpec: 'Full HD 30p',
    mount: 'Fujifilm G-Mount',
    iso: 'ISO 100 – 12.800',
    weight: '900 gram',
    description:
        'Kamera medium format untuk foto komersial, produk, dan detail resolusi tinggi.',
    price: 550000,
    badge: 'Medium Format',
    image:
        'images/fuji_gfx50.jpg',
  ),

  // ==========================================================
  // DJI (4 PERANGKAT)
  // ==========================================================

  createCamera(
    name: 'DJI Osmo Pocket 3 Creator',
    brand: 'DJI',
    category: 'Drone & Gimbal',
    spec: '1-Inch CMOS • 3-Axis Gimbal',
    sensor: '1-Inch CMOS Sensor',
    videoSpec: '4K 120fps • 10-bit D-Log M',
    mount: 'Built-in Wide Lens',
    iso: 'ISO 50 – 16.000',
    weight: '179 gram',
    description:
        'Kamera gimbal saku untuk vlogging, konten Reels, TikTok, dan wawancara.',
    price: 220000,
    badge: 'Vlogger',
    image:
        'images/dji_osmo3.jpg',
  ),

  createCamera(
    name: 'DJI Mini 4 Pro',
    brand: 'DJI',
    category: 'Drone & Gimbal',
    spec: '4K 100fps • Obstacle Sensing',
    sensor: '1/1.3-inch CMOS',
    videoSpec: '4K 100fps • HDR Video',
    mount: 'Built-in Wide-Angle Lens',
    iso: 'ISO 100 – 6.400',
    weight: '249 gram',
    description:
        'Drone mini dengan sensor penghindar rintangan untuk pengambilan gambar udara.',
    price: 300000,
    badge: 'Drone',
    image:
        'images/dji_mini4pro.jpg',
  ),

  createCamera(
    name: 'DJI Air 3',
    brand: 'DJI',
    category: 'Drone & Gimbal',
    spec: 'Dual Camera • 4K 100fps',
    sensor: 'Dual 1/1.3-inch CMOS',
    videoSpec: '4K 100fps • 10-bit D-Log M',
    mount: 'Dual Camera System',
    iso: 'ISO 100 – 6.400',
    weight: '720 gram',
    description:
        'Drone dengan dua kamera untuk variasi sudut pengambilan gambar udara.',
    price: 450000,
    badge: 'Dual Camera',
    image:
        'images/dji_air3.jpg',
  ),

  createCamera(
    name: 'DJI RS 3 Mini',
    brand: 'DJI',
    category: 'Drone & Gimbal',
    spec: '3-Axis Camera Stabilizer',
    sensor: 'Tidak menggunakan sensor kamera',
    videoSpec: 'Stabilisasi 3-Axis',
    mount: 'Quick-Release Plate',
    iso: 'Tidak berlaku',
    weight: '795 gram',
    description:
        'Gimbal stabilizer ringan untuk membantu menghasilkan video yang lebih stabil.',
    price: 150000,
    badge: 'Gimbal',
    image:
        'images/dji_rs3.jpg',
  ),

  // ==========================================================
  // LUMIX (4 KAMERA)
  // ==========================================================

  createCamera(
    name: 'Panasonic Lumix S5 IIX',
    brand: 'LUMIX',
    category: 'Mirrorless',
    spec: '24.2MP Full-Frame • 6K Open Gate',
    sensor: '24.2 MP Full-Frame CMOS',
    videoSpec: '6K 30p Open Gate • ProRes RAW',
    mount: 'L-Mount Alliance',
    iso: 'Dual Native ISO 100 / 640',
    weight: '740 gram',
    description:
        'Kamera full-frame dengan fitur Open Gate 6K untuk produksi video profesional.',
    price: 340000,
    badge: 'Open Gate',
    image:
        'images/lumix_s5.jpg',
  ),

  createCamera(
    name: 'Panasonic Lumix GH6',
    brand: 'LUMIX',
    category: 'Cinema',
    spec: '25.2MP MFT • 5.7K Video',
    sensor: '25.2 MP Live MOS MFT',
    videoSpec: '5.7K 60p • ProRes',
    mount: 'Micro Four Thirds',
    iso: 'ISO 100 – 25.600',
    weight: '823 gram',
    description:
        'Kamera video dengan format rekaman profesional untuk produksi film dan konten.',
    price: 330000,
    badge: 'Video Pro',
    image:
        'images/lumix_gh6.jpg',
  ),

  createCamera(
    name: 'Panasonic Lumix G9 II',
    brand: 'LUMIX',
    category: 'Mirrorless',
    spec: '25.2MP MFT • Phase Hybrid AF',
    sensor: '25.2 MP Live MOS MFT',
    videoSpec: '5.8K 30p • 4K 120p',
    mount: 'Micro Four Thirds',
    iso: 'ISO 100 – 25.600',
    weight: '658 gram',
    description:
        'Kamera hybrid untuk fotografi alam, satwa, dan video dengan autofocus deteksi fase.',
    price: 290000,
    badge: 'Hybrid',
    image:
        'images/lumix_g9.jpg',
  ),

  createCamera(
    name: 'Panasonic Lumix S9',
    brand: 'LUMIX',
    category: 'Mirrorless',
    spec: '24.2MP Full-Frame • Compact Body',
    sensor: '24.2 MP Full-Frame CMOS',
    videoSpec: '6K 30p Open Gate • Real Time LUT',
    mount: 'L-Mount Alliance',
    iso: 'ISO 100 – 51.200',
    weight: '486 gram',
    description:
        'Kamera full-frame ringkas untuk kreator konten yang membutuhkan kualitas gambar tinggi.',
    price: 310000,
    badge: 'Compact FF',
    image:
        'images/lumix_s9.jpg',
  ),
];

// ============================================================
// HALAMAN SEWA KAMERA
// ============================================================

class SewaKameraPage extends StatefulWidget {
  final String? initialBrand;

  const SewaKameraPage({
    super.key,
    this.initialBrand,
  });

  @override
  State<SewaKameraPage> createState() => _SewaKameraPageState();
}

class _SewaKameraPageState extends State<SewaKameraPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryLight = Color(0xFF8B6CFF);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color purpleBorder = Color(0xFFE5DDFB);
  static const Color background = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  late String _selectedBrand;

  String _selectedCategory = 'Semua';
  String _searchQuery = '';

  VideoPlayerController? _adVideoController;
  bool _adVideoReady = false;
  bool _adVideoMuted = true;

  final List<Map<String, dynamic>> _brands = [
    {
      'name': 'Semua',
      'series': 'All Brands',
      'color': primary,
    },
    {
      'name': 'SONY',
      'series': 'Alpha & FX',
      'color': Color(0xFF1E1E24),
    },
    {
      'name': 'Canon',
      'series': 'EOS R Series',
      'color': Color(0xFFC62828),
    },
    {
      'name': 'Nikon',
      'series': 'Z Series',
      'color': Color(0xFFB38600),
    },
    {
      'name': 'FUJIFILM',
      'series': 'X & GFX',
      'color': Color(0xFF1F6391),
    },
    {
      'name': 'DJI',
      'series': 'Drone & Ronin',
      'color': Color(0xFF2F3744),
    },
    {
      'name': 'LUMIX',
      'series': 'S & GH Series',
      'color': Color(0xFF1F7A68),
    },
  ];

  final List<String> _categories = [
    'Semua',
    'Mirrorless',
    'Cinema',
    'DSLR',
    'Drone & Gimbal',
  ];

  List<Map<String, dynamic>> get _filteredCameras {
    return cameraData.where((cam) {
      final brand = cam['brand'] as String;
      final category = cam['category'] as String;
      final name = cam['name'] as String;
      final spec = cam['spec'] as String;

      final query = _searchQuery.toLowerCase().trim();

      return (_selectedBrand == 'Semua' ||
              brand == _selectedBrand) &&
          (_selectedCategory == 'Semua' ||
              category == _selectedCategory) &&
          (query.isEmpty ||
              name.toLowerCase().contains(query) ||
              brand.toLowerCase().contains(query) ||
              spec.toLowerCase().contains(query));
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    _selectedBrand = _brands.any(
      (brand) => brand['name'] == widget.initialBrand,
    )
        ? widget.initialBrand!
        : 'Semua';

    _loadAdminCatalog();
    _initAdVideo();
  }

  Future<void> _loadAdminCatalog() async {
    try {
      final rows = await CatalogService().getItems('KAMERA');
      if (!mounted || rows.isEmpty) return;
      setState(() {
        for (final row in rows) {
          cameraData.removeWhere((e) => e['id'] == row['id']);
          cameraData.add({
            ...createCamera(
              name: (row['name'] ?? '').toString(),
              brand: (row['brand'] ?? 'Lainnya').toString(),
              category: (row['category'] ?? 'Mirrorless').toString(),
              spec: (row['spec'] ?? '').toString(),
              sensor: (row['sensor'] ?? '').toString(),
              videoSpec: (row['videoSpec'] ?? '').toString(),
              mount: (row['mount'] ?? '').toString(),
              iso: (row['iso'] ?? '').toString(),
              weight: (row['weight'] ?? '').toString(),
              description: (row['description'] ?? '').toString(),
              price: (row['price'] as num?)?.toInt() ?? 0,
              badge: (row['badge'] ?? 'Baru').toString(),
              image: (row['image'] ?? '').toString(),
            ),
            'id': row['id'], 'stock': row['stock'] ?? 1,
          });
        }
      });
    } catch (e) { debugPrint('Katalog kamera: $e'); }
  }

  Future<void> _initAdVideo() async {
    const paths = [
      'assets/videos/sewa_kamera_ad.mp4',
      'assets/videos/picrent_promo.mp4',
    ];

    for (final path in paths) {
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
          _adVideoController = controller;
          _adVideoReady = true;
          _adVideoMuted = true;
        });

        return;
      } catch (_) {
        await controller.dispose();
      }
    }
  }

  @override
  void dispose() {
    _adVideoController?.dispose();
    super.dispose();
  }

  String _formatRupiah(int amount) {
    final value = amount.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < value.length; i++) {
      buffer.write(value[i]);

      final remaining = value.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredCameras;

    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),

          SliverToBoxAdapter(
            child: _buildVideoAdBanner(),
          ),

          SliverToBoxAdapter(
            child: _buildBrandFilterSection(),
          ),

          SliverToBoxAdapter(
            child: _buildSearchAndCategoryFilter(),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            sliver: items.isEmpty
                ? const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 50),
                      child: Center(
                        child: Text(
                          'Kamera dengan merek/filter tersebut belum tersedia.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: textMuted,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index == items.length - 1 ? 0 : 14,
                          ),
                          child: _buildCameraHorizontalCard(
                            items[index],
                          ),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 152,
      pinned: true,
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: Material(
          color: Colors.white.withOpacity(0.18),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.maybePop(context),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
            ),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                primaryDark,
                primary,
                primaryLight,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                46,
                20,
                14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'CAMERA RENTAL CATALOG',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    'Sewa Kamera',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),

                  const SizedBox(height: 2),

                  Text(
                    'Unit terawat, sensor bersih, siap pakai dengan baterai cadangan.',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.88),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // VIDEO PROMO
  // ==========================================================

  Widget _buildVideoAdBanner() {
    final controller = _adVideoController;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 185,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_adVideoReady && controller != null)
                FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                )
              else
                Image.network(
                  'https://images.unsplash.com/photo-1516035069371-29a1b244cc32?q=80&w=1000',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(color: primaryDark);
                  },
                ),

              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Color(0xD6120B29),
                      Color(0x55120B29),
                      Color(0x14000000),
                    ],
                  ),
                ),
              ),

              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.90),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        color: Colors.amberAccent,
                        size: 13,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'PROMO VIDEO • DISKON 10%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_adVideoReady && controller != null)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Row(
                    children: [
                      _adControlButton(
                        icon: _adVideoMuted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        onTap: () async {
                          final newMuted = !_adVideoMuted;

                          await controller.setVolume(
                            newMuted ? 0 : 1,
                          );

                          if (mounted) {
                            setState(() {
                              _adVideoMuted = newMuted;
                            });
                          }
                        },
                      ),

                      const SizedBox(width: 6),

                      _adControlButton(
                        icon: controller.value.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        onTap: () async {
                          if (controller.value.isPlaying) {
                            await controller.pause();
                          } else {
                            await controller.play();
                          }

                          if (mounted) {
                            setState(() {});
                          }
                        },
                      ),
                    ],
                  ),
                ),

              const Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Sewa 2 Hari, Gratis 1 Baterai & SD Card!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Gunakan kode PICRENTPRO untuk semua seri kamera.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                      ),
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

  Widget _adControlButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withOpacity(0.42),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            color: Colors.white,
            size: 17,
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // FILTER MEREK
  // ==========================================================

  Widget _buildBrandFilterSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, 10),
          child: Text(
            'Pilih Merek Kamera',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
        ),

        SizedBox(
          height: 76,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: _brands.length,
            separatorBuilder: (_, __) {
              return const SizedBox(width: 10);
            },
            itemBuilder: (context, index) {
              final brand = _brands[index];

              final name = brand['name'] as String;
              final series = brand['series'] as String;
              final brandColor = brand['color'] as Color;

              final selected = _selectedBrand == name;

              return Material(
                color: selected ? lavender : Colors.white,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    setState(() {
                      _selectedBrand = name;
                    });
                  },
                  child: Container(
                    width: 96,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: selected ? primary : purpleBorder,
                        width: selected ? 1.8 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name,
                            style: TextStyle(
                              color: brandColor,
                              fontSize: name == 'FUJIFILM' ? 12.5 : 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          series,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 8.5,
                            color: selected ? primary : textMuted,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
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

  // ==========================================================
  // PENCARIAN DAN FILTER KATEGORI
  // ==========================================================

  Widget _buildSearchAndCategoryFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
      child: Column(
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: purpleBorder),
            ),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
              decoration: const InputDecoration(
                hintText: 'Cari kamera yang kamu inginkan...',
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  color: textMuted,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: primary,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) {
                return const SizedBox(width: 8);
              },
              itemBuilder: (context, index) {
                final category = _categories[index];

                final active = _selectedCategory == category;

                return ChoiceChip(
                  label: Text(category),
                  selected: active,
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                  selectedColor: primary,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : textDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                  side: BorderSide(
                    color: active ? primary : purpleBorder,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // CARD KAMERA
  // ==========================================================

  Widget _buildCameraHorizontalCard(
    Map<String, dynamic> cam,
  ) {
    final price = cam['price'] as int;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CameraDetailPage(camera: cam),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: purpleBorder),
            boxShadow: [
              BoxShadow(
                color: primaryDark.withOpacity(0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: 108,
                  height: 114,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        color: lavender,
                        child: _cameraCatalogImage(cam['image'] as String,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) {
                            return const Icon(
                              Icons.photo_camera_rounded,
                              color: primary,
                              size: 36,
                            );
                          },
                        ),
                      ),

                      Positioned(
                        top: 7,
                        left: 7,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: primaryDark.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            cam['badge'] as String,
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
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: lavender,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${cam['brand']} • ${(cam['category'] as String).toUpperCase()}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: primary,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 5),

                        const Icon(
                          Icons.star_rounded,
                          color: Color(0xFFFFB547),
                          size: 15,
                        ),

                        const SizedBox(width: 2),

                        Text(
                          '${cam['rating']}',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: textDark,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      cam['name'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                      ),
                    ),

                    const SizedBox(height: 3),

                    Text(
                      cam['spec'] as String,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: textMuted,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatRupiah(price),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: primary,
                                ),
                              ),
                              const Text(
                                'per 24 jam',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                primaryLight,
                                primary,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Text(
                            'Detail',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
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
        ),
      ),
    );
  }
}

// ============================================================
// HALAMAN DETAIL KAMERA
// ============================================================

class CameraDetailPage extends StatefulWidget {
  final Map<String, dynamic> camera;

  const CameraDetailPage({
    super.key,
    required this.camera,
  });

  @override
  State<CameraDetailPage> createState() => _CameraDetailPageState();
}

class _CameraDetailPageState extends State<CameraDetailPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color purpleBorder = Color(0xFFE5DDFB);
  static const Color background = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  int _days = 1;
  bool _extraBattery = false;

  DateTime _startDate = DateUtils.dateOnly(
    DateTime.now().add(const Duration(days: 1)),
  );

  String _formatRupiah(int amount) {
    final value = amount.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < value.length; i++) {
      buffer.write(value[i]);

      final remaining = value.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp ${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    final cam = widget.camera;

    final basePrice = cam['price'] as int;

    final totalPrice = (basePrice * _days) +
        (_extraBattery ? 25000 * _days : 0);

    final includes = List<String>.from(
      cam['includes'] as List,
    );

    return Scaffold(
      backgroundColor: background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // HEADER DETAIL
          SliverAppBar(
            expandedHeight: 270,
            pinned: true,
            backgroundColor: primaryDark,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.black.withOpacity(0.4),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.maybePop(context),
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _cameraCatalogImage(cam['image'] as String,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(color: lavender);
                    },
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: primary,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${cam['brand']} • ${cam['series']}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: Color(0xFFFFB547),
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${cam['rating']} (${cam['reviews']} ulasan)',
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

          // KONTEN DETAIL
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                20,
                20,
                120,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cam['name'] as String,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                      letterSpacing: -0.4,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 15,
                            color: primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            cam['location'] as String,
                            style: const TextStyle(
                              fontSize: 12,
                              color: textMuted,
                            ),
                          ),
                        ],
                      ),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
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
                    cam['description'] as String,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.55,
                      color: textDark,
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Spesifikasi Teknis',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _panel(
                    Column(
                      children: [
                        _specRow(
                          Icons.camera_outlined,
                          'Sensor',
                          cam['sensor'] as String,
                        ),
                        const Divider(height: 18),
                        _specRow(
                          Icons.videocam_outlined,
                          'Rekam Video',
                          cam['videoSpec'] as String,
                        ),
                        const Divider(height: 18),
                        _specRow(
                          Icons.settings_input_component_outlined,
                          'Lens Mount',
                          cam['mount'] as String,
                        ),
                        const Divider(height: 18),
                        _specRow(
                          Icons.tune_rounded,
                          'Rentang ISO',
                          cam['iso'] as String,
                        ),
                        const Divider(height: 18),
                        _specRow(
                          Icons.monitor_weight_outlined,
                          'Bobot Unit',
                          cam['weight'] as String,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Kelengkapan dalam Paket Sewa',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),

                  const SizedBox(height: 10),

                  _panel(
                    Column(
                      children: includes.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: 5,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_rounded,
                                color: primary,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: textDark,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Syarat & Pengaturan Jadwal',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: textDark,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: lavender,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: purpleBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_user_rounded,
                          color: primary,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Jaminan Mudah: ${cam['deposit']}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // PENGATURAN SEWA
                  _panel(
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: Text(
                                'Tanggal Pengambilan',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),

                            TextButton.icon(
                              onPressed: () async {
                                final today = DateUtils.dateOnly(
                                  DateTime.now(),
                                );

                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _startDate.isBefore(today)
                                      ? today
                                      : _startDate,
                                  firstDate: today,
                                  lastDate: today.add(
                                    const Duration(days: 90),
                                  ),
                                );

                                if (picked != null && mounted) {
                                  setState(() {
                                    _startDate = picked;
                                  });
                                }
                              },
                              icon: const Icon(
                                Icons.calendar_today_rounded,
                                size: 16,
                                color: primary,
                              ),
                              label: Text(
                                '${_startDate.day}/${_startDate.month}/${_startDate.year}',
                                style: const TextStyle(
                                  color: primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 16),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Flexible(
                              child: Text(
                                'Durasi Sewa (24 Jam/Hari)',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),

                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: _days > 1
                                      ? () {
                                          setState(() {
                                            _days--;
                                          });
                                        }
                                      : null,
                                  icon: const Icon(
                                    Icons.remove_circle_outline,
                                  ),
                                  color: primary,
                                ),

                                Text(
                                  '$_days Hari',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),

                                IconButton(
                                  onPressed: _days < 30
                                      ? () {
                                          setState(() {
                                            _days++;
                                          });
                                        }
                                      : null,
                                  icon: const Icon(
                                    Icons.add_circle_outline,
                                  ),
                                  color: primary,
                                ),
                              ],
                            ),
                          ],
                        ),

                        const Divider(height: 16),

                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeColor: primary,
                          title: const Text(
                            'Tambah Extra Baterai (+Rp 25.000/hari)',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          value: _extraBattery,
                          onChanged: (value) {
                            setState(() {
                              _extraBattery = value;
                            });
                          },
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

      // ========================================================
      // BOTTOM BAR PEMESANAN
      // ========================================================

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: const Border(
              top: BorderSide(color: purpleBorder),
            ),
            boxShadow: [
              BoxShadow(
                color: primaryDark.withOpacity(0.06),
                blurRadius: 16,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total $_days Hari • ${_formatRupiah(basePrice)}/hari',
                      style: const TextStyle(
                        fontSize: 11,
                        color: textMuted,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      _formatRupiah(totalPrice),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CameraPaymentPage(
                        camera: cam,
                        days: _days,
                        startDate: _startDate,
                        extraBattery: _extraBattery,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                  size: 19,
                ),
                label: const Text(
                  'Sewa Sekarang',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // WIDGET PANEL
  // ==========================================================

  Widget _panel(Widget child) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: purpleBorder),
      ),
      child: child,
    );
  }

  // ==========================================================
  // WIDGET SPESIFIKASI
  // ==========================================================

  Widget _specRow(
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: primary,
        ),

        const SizedBox(width: 10),

        SizedBox(
          width: 96,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: textMuted,
            ),
          ),
        ),

        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: textDark,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================
// PEMBAYARAN, QRIS, DAN STRUK KAMERA
// Seluruh halaman tetap berada di file sewa_kamera_page.dart
// ============================================================

class CameraPaymentPage extends StatefulWidget {
  final Map<String, dynamic> camera;
  final int days;
  final DateTime startDate;
  final bool extraBattery;

  const CameraPaymentPage({
    super.key,
    required this.camera,
    required this.days,
    required this.startDate,
    required this.extraBattery,
  });

  @override
  State<CameraPaymentPage> createState() => _CameraPaymentPageState();
}

class _CameraPaymentPageState extends State<CameraPaymentPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color primaryDark = Color(0xFF281B50);
  static const Color lavender = Color(0xFFF0EBFF);
  static const Color purpleBorder = Color(0xFFE5DDFB);
  static const Color background = Color(0xFFF8F7FC);
  static const Color textDark = Color(0xFF19172A);
  static const Color textMuted = Color(0xFF89859E);

  // Project PHP berada di C:\laragon\www\PicRent_App\picrent_app\
  // Karena aplikasi sedang dijalankan di Chrome (Flutter Web), gunakan localhost.
  // Android Emulator: ganti URL menjadi http://10.0.2.2/PicRent_App/picrent_app/api_booking.php
  static const String apiUrl = 'http://localhost/PicRent_App/picrent_app/api_booking.php';

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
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

  int get _rentalSubtotal {
    final price = (widget.camera['price'] as num).toInt();
    return price * widget.days + (widget.extraBattery ? 25000 * widget.days : 0);
  }

  int get _discount => _promoApplied ? (_rentalSubtotal * 10 ~/ 100) : 0;
  int get _total => _rentalSubtotal - _discount;
  DateTime get _returnDate => widget.startDate.add(Duration(days: widget.days));

  String _formatRupiah(int amount) {
    final negative = amount < 0;
    final value = amount.abs().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < value.length; i++) {
      buffer.write(value[i]);
      final remaining = value.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
    }
    return '${negative ? '- ' : ''}Rp ${buffer.toString()}';
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  void _applyPromo() {
    final code = _promoController.text.trim().toUpperCase();
    setState(() {
      _promoApplied = code == 'PICRENTPRO';
      _promoMessage = _promoApplied
          ? 'Kode promo berhasil! Diskon 10% diterapkan.'
          : (code.isEmpty ? 'Masukkan kode promo terlebih dahulu.' : 'Kode promo tidak valid.');
    });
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

  InputDecoration _inputDecoration(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: primary, size: 20),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: purpleBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: purpleBorder)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: primary, width: 1.5)),
    );
  }

  Widget _sectionTitle(String title, String subtitle) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: textDark, fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: textMuted, fontSize: 11.5)),
    ]),
  );

  Widget _panel(Widget child) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: purpleBorder),
      boxShadow: [BoxShadow(color: primaryDark.withOpacity(0.035), blurRadius: 14, offset: const Offset(0, 5))],
    ),
    child: child,
  );

  Widget _priceRow(String label, int value, {bool bold = false, Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Expanded(child: Text(label, style: TextStyle(color: color ?? textMuted, fontSize: 12.5, fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
      Text(_formatRupiah(value), style: TextStyle(color: color ?? textDark, fontSize: 12.5, fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
    ]),
  );

  Widget _paymentOption({required String value, required String title, required String subtitle, required IconData icon}) {
    final selected = _paymentMethod == value;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: selected ? lavender : Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: selected ? primary : purpleBorder, width: selected ? 1.5 : 1)),
        child: Row(children: [
          Icon(icon, color: primary, size: 25), const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: textDark, fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: textMuted, fontSize: 11)),
          ])),
          Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, color: selected ? primary : textMuted),
        ]),
      ),
    );
  }

  Future<void> _createBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Centang persetujuan terlebih dahulu.')));
      return;
    }
    setState(() => _isSaving = true);
    final bookingCode = 'PR${DateTime.now().millisecondsSinceEpoch}';
    final booking = <String, dynamic>{
      'booking_code': bookingCode,
      'customer_name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'email': _emailController.text.trim(),
      'customer_address': _addressController.text.trim(),
      'camera_name': widget.camera['name']?.toString() ?? 'Kamera',
      'camera_brand': widget.camera['brand']?.toString() ?? '',
      'rental_days': widget.days,
      'start_date': '${widget.startDate.year}-${widget.startDate.month.toString().padLeft(2, '0')}-${widget.startDate.day.toString().padLeft(2, '0')}',
      'return_date': '${_returnDate.year}-${_returnDate.month.toString().padLeft(2, '0')}-${_returnDate.day.toString().padLeft(2, '0')}',
      'pickup_time': _pickupTime,
      'pickup_city': _city,
      'pickup_address': pickupAddresses[_city],
      'extra_battery': widget.extraBattery ? 1 : 0,
      'promo_code': _promoApplied ? 'PICRENTPRO' : '',
      'subtotal': _rentalSubtotal,
      'discount': _discount,
      'total': _total,
      'payment_method': _paymentMethod,
      'payment_status': 'MENUNGGU_PEMBAYARAN',
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'action': 'create_booking', 'booking': booking}),
      ).timeout(const Duration(seconds: 15));
      final result = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode < 200 || response.statusCode >= 300 || result['success'] != true) {
        throw Exception(result['message']?.toString() ?? 'Gagal menyimpan pesanan ke server.');
      }
      if (!mounted) return;
      setState(() => _isSaving = false);
      final savedCode = result['booking_code']?.toString() ?? bookingCode;
      if (_paymentMethod == 'QRIS') {
        Navigator.push(context, MaterialPageRoute(builder: (_) => CameraQrisPage(
          bookingCode: savedCode, total: _total, apiUrl: apiUrl,
          bookingInfo: booking,
        )));
      } else {
        Navigator.push(context, MaterialPageRoute(builder: (_) => CameraReceiptPage(
          bookingCode: savedCode, total: _total, apiUrl: apiUrl,
          bookingInfo: booking, initialStatus: 'MENUNGGU_PEMBAYARAN',
        )));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Tidak dapat menyimpan pesanan. Periksa koneksi/API PHP. Detail: $error'),
        duration: const Duration(seconds: 5),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final camera = widget.camera;
    final image = camera['image'] as String? ?? '';
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: const Text('Pembayaran Sewa Kamera', style: TextStyle(fontWeight: FontWeight.w800)), backgroundColor: background, foregroundColor: textDark, elevation: 0),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 28), children: [
          _panel(Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(12), child: image.startsWith('http') ? Image.network(image, width: 82, height: 82, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 82, height: 82, child: Icon(Icons.camera_alt))) : _cameraCatalogImage(image, width: 82, height: 82, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 82, height: 82, child: Icon(Icons.camera_alt)))),
            const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(camera['name']?.toString() ?? 'Kamera', style: const TextStyle(color: textDark, fontSize: 14, fontWeight: FontWeight.w900)),
              Text(camera['brand']?.toString() ?? '', style: const TextStyle(color: textMuted, fontSize: 11)),
              const SizedBox(height: 5), Text('${_formatRupiah((camera['price'] as num).toInt())}/hari', style: const TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w800)),
            ])),
          ])),
          const SizedBox(height: 16),
          _sectionTitle('Data Penyewa', 'Masukkan informasi yang dapat dihubungi.'),
          _panel(Column(children: [
            TextFormField(controller: _nameController, textCapitalization: TextCapitalization.words, decoration: _inputDecoration('Nama lengkap', Icons.person_outline, hint: 'Nama sesuai identitas'), validator: (v) => (v == null || v.trim().length < 3) ? 'Nama minimal 3 karakter.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: _inputDecoration('Nomor WhatsApp', Icons.phone_outlined, hint: '081234567890'), validator: (v) { final digits = (v ?? '').replaceAll(RegExp(r'\D'), ''); return digits.length < 10 || digits.length > 15 ? 'Nomor WhatsApp tidak valid.' : null; }),
            const SizedBox(height: 12),
            TextFormField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: _inputDecoration('Email', Icons.email_outlined, hint: 'nama@email.com'), validator: (v) => (v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) ? 'Email tidak valid.' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _addressController, minLines: 2, maxLines: 3, decoration: _inputDecoration('Alamat domisili', Icons.home_outlined, hint: 'Alamat lengkap tempat tinggal'), validator: (v) => (v == null || v.trim().length < 8) ? 'Alamat domisili wajib diisi.' : null),
          ])),
          const SizedBox(height: 16),
          _sectionTitle('Lokasi dan Jadwal Pengambilan', 'Pilih cabang dan jam kedatangan. Toko buka pukul 09.00–21.00.'),
          _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            DropdownButtonFormField<String>(value: _city, isExpanded: true, decoration: _inputDecoration('Kota / cabang pengambilan', Icons.location_city), items: pickupAddresses.keys.map((city) => DropdownMenuItem(value: city, child: Text(city))).toList(), onChanged: (value) => setState(() => _city = value ?? 'Sidoarjo')),
            const SizedBox(height: 12),
            Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(12)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.location_on, color: primary), const SizedBox(width: 8), Expanded(child: Text(pickupAddresses[_city]!, style: const TextStyle(color: primaryDark, fontWeight: FontWeight.w700, fontSize: 12, height: 1.4)))])),
            const SizedBox(height: 14),
            Row(children: [const Icon(Icons.calendar_month_outlined, color: primary, size: 19), const SizedBox(width: 8), const Text('Tanggal pengambilan', style: TextStyle(color: textMuted, fontSize: 12)), const Spacer(), Text(_formatDate(widget.startDate), style: const TextStyle(color: textDark, fontWeight: FontWeight.w800, fontSize: 12))]),
            const Divider(height: 20, color: purpleBorder),
            Row(children: [const Icon(Icons.access_time_rounded, color: primary, size: 19), const SizedBox(width: 8), const Expanded(child: Text('Jam pengambilan', style: TextStyle(color: textMuted, fontSize: 12))), SizedBox(width: 125, child: DropdownButtonFormField<String>(value: _pickupTime, isExpanded: true, decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8), border: OutlineInputBorder()), items: _pickupTimes.map((time) => DropdownMenuItem(value: time, child: Text(time, style: const TextStyle(fontSize: 12)))).toList(), onChanged: (value) => setState(() => _pickupTime = value ?? '09:00')))]),
            const SizedBox(height: 6),
            const Text('Pilihan jam tersedia setiap 30 menit, mulai 09.00 sampai 21.00.', style: TextStyle(color: textMuted, fontSize: 10.5)),
            const Divider(height: 20, color: purpleBorder),
            Row(children: [const Text('Tanggal pengembalian', style: TextStyle(color: textMuted, fontSize: 12)), const Spacer(), Text(_formatDate(_returnDate), style: const TextStyle(color: textDark, fontWeight: FontWeight.w800, fontSize: 12))]),
            const Divider(height: 20, color: purpleBorder),
            Row(children: [const Text('Durasi sewa', style: TextStyle(color: textMuted, fontSize: 12)), const Spacer(), Text('${widget.days} hari', style: const TextStyle(color: textDark, fontWeight: FontWeight.w800, fontSize: 12))]),
            const SizedBox(height: 12),
            const Text('Harap membawa KTP/SIM aktif saat mengambil kamera untuk verifikasi.', style: TextStyle(color: textMuted, fontSize: 10.5, height: 1.4)),
          ])),
          const SizedBox(height: 16),
          _sectionTitle('Kode Promo / Voucher', 'Gunakan kode PICRENTPRO untuk potongan 10%.'),
          _panel(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [Expanded(child: TextFormField(controller: _promoController, textCapitalization: TextCapitalization.characters, decoration: _inputDecoration('Kode promo', Icons.confirmation_number_outlined, hint: 'PICRENTPRO'))), const SizedBox(width: 8), SizedBox(height: 52, child: ElevatedButton(onPressed: _applyPromo, style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white), child: const Text('Gunakan')))]),
            if (_promoMessage != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_promoMessage!, style: TextStyle(fontSize: 11.5, color: _promoApplied ? Colors.green.shade700 : Colors.redAccent, fontWeight: FontWeight.w700))),
          ])),
          const SizedBox(height: 16),
          _sectionTitle('Metode Pembayaran', 'Pilih pembayaran QRIS atau tunai di kasir.'),
          _panel(Column(children: [
            _paymentOption(value: 'QRIS', title: 'QRIS', subtitle: 'Lanjut ke halaman kode QR dengan batas waktu 5 menit.', icon: Icons.qr_code_2_rounded),
            _paymentOption(value: 'TUNAI', title: 'Bayar Tunai di Kasir', subtitle: 'Tunjukkan kode booking kepada petugas kasir.', icon: Icons.payments_outlined),
          ])),
          const SizedBox(height: 16),
          _sectionTitle('Rincian Pembayaran', 'Total biaya dihitung otomatis.'),
          _panel(Column(children: [
            _priceRow('Sewa kamera (${widget.days} hari)', (widget.camera['price'] as num).toInt() * widget.days),
            if (widget.extraBattery) _priceRow('Tambahan baterai', 25000 * widget.days),
            const Divider(height: 20, color: purpleBorder),
            _priceRow('Subtotal', _rentalSubtotal),
            if (_promoApplied) _priceRow('Diskon promo 10%', -_discount, color: Colors.green.shade700),
            const Divider(height: 20, color: purpleBorder),
            _priceRow('Total pembayaran', _total, bold: true, color: primary),
          ])),
          const SizedBox(height: 8),
          CheckboxListTile(value: _agree, onChanged: (value) => setState(() => _agree = value ?? false), activeColor: primary, contentPadding: EdgeInsets.zero, controlAffinity: ListTileControlAffinity.leading, title: const Text('Saya memastikan data yang diisi benar dan menyetujui syarat penyewaan PicRent.', style: TextStyle(color: textDark, fontSize: 11.5, height: 1.35))),
          const SizedBox(height: 8),
          SizedBox(height: 52, child: ElevatedButton.icon(onPressed: _isSaving ? null : _createBooking, icon: _isSaving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.lock_outline_rounded, size: 18), label: Text(_isSaving ? 'Menyimpan pesanan...' : 'Buat Pesanan', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)), style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))))),
          const SizedBox(height: 12),
          const Text('Pesanan akan disimpan ke database PicRent. Pembayaran QRIS tetap perlu diverifikasi oleh kasir/payment gateway.', textAlign: TextAlign.center, style: TextStyle(color: textMuted, fontSize: 10.5)),
        ]),
      ),
    );
  }
}

class CameraQrisPage extends StatefulWidget {
  final String bookingCode;
  final int total;
  final String apiUrl;
  final Map<String, dynamic> bookingInfo;

  const CameraQrisPage({super.key, required this.bookingCode, required this.total, required this.apiUrl, required this.bookingInfo});

  @override
  State<CameraQrisPage> createState() => _CameraQrisPageState();
}

class _CameraQrisPageState extends State<CameraQrisPage> {
  static const Color primary = Color(0xFF6038E8);
  static const Color background = Color(0xFFF8F7FC);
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
        setState(() { _secondsLeft = 0; _expired = true; });
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() { _timer?.cancel(); super.dispose(); }

  String get _countdown => '${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(_secondsLeft % 60).toString().padLeft(2, '0')}';
  String _rupiah(int amount) => 'Rp ${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';

  Future<void> _alreadyPaid() async {
    if (_expired) return;
    setState(() => _sending = true);
    try {
      final response = await http.post(Uri.parse(widget.apiUrl), headers: {'Content-Type': 'application/json'}, body: jsonEncode({'action': 'notify_qris_paid', 'booking_code': widget.bookingCode})).timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode < 200 || response.statusCode >= 300 || data['success'] != true) throw Exception(data['message'] ?? 'Gagal mengirim konfirmasi.');
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => CameraReceiptPage(bookingCode: widget.bookingCode, total: widget.total, apiUrl: widget.apiUrl, bookingInfo: widget.bookingInfo, initialStatus: 'MENUNGGU_VERIFIKASI')));
    } catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Konfirmasi belum terkirim: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final payload = 'PICRENT-DEMO|${widget.bookingCode}|${widget.total}';
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(title: const Text('Pembayaran QRIS'), backgroundColor: background, foregroundColor: const Color(0xFF19172A), elevation: 0),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Scan QR untuk membayar', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text('Kode booking: ${widget.bookingCode}', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF89859E), fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFE5DDFB))), child: Column(children: [
          const Text('TOTAL PEMBAYARAN', style: TextStyle(color: Color(0xFF89859E), fontSize: 11, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5), Text(_rupiah(widget.total), style: const TextStyle(color: primary, fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 18),
          Container(width: 230, height: 230, alignment: Alignment.center, decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFE5DDFB)), borderRadius: BorderRadius.circular(12)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [QrImageView(data: payload, version: QrVersions.auto, size: 178, backgroundColor: Colors.white), const SizedBox(height: 3), const Text('QR DEMO - BUKAN QRIS AKTIF', style: TextStyle(fontSize: 9, color: Colors.red, fontWeight: FontWeight.w900))])),
          const SizedBox(height: 10), SelectableText(payload, textAlign: TextAlign.center, style: const TextStyle(fontSize: 9, color: Color(0xFF89859E))),
          const SizedBox(height: 16),
          Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF4E5), borderRadius: BorderRadius.circular(12)), child: Column(children: [const Text('Selesaikan dalam', style: TextStyle(color: Color(0xFF8A5A12), fontSize: 11)), const SizedBox(height: 4), Text(_countdown, style: const TextStyle(color: Color(0xFFB76A00), fontSize: 28, fontWeight: FontWeight.w900)), if (_expired) const Text('Waktu pembayaran habis. Buat pesanan baru atau hubungi kasir.', textAlign: TextAlign.center, style: TextStyle(color: Colors.red, fontSize: 11))])),
        ])),
        const SizedBox(height: 16),
        const Text('Catatan: QR di layar ini adalah placeholder demo, bukan QRIS yang dapat dipindai untuk transfer. Untuk pembayaran sungguhan, hubungkan aplikasi dengan penyedia QRIS/payment gateway dan tampilkan QR dinamis dari penyedia tersebut.', style: TextStyle(color: Color(0xFF89859E), fontSize: 11, height: 1.5)),
        const SizedBox(height: 18),
        SizedBox(height: 52, child: ElevatedButton(onPressed: (_sending || _expired) ? null : _alreadyPaid, style: ElevatedButton.styleFrom(backgroundColor: primary, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))), child: _sending ? const CircularProgressIndicator(color: Colors.white) : const Text('Sudah Bayar', style: TextStyle(fontWeight: FontWeight.w900)))),
      ]),
    );
  }
}

class CameraReceiptPage extends StatefulWidget {
  final String bookingCode;
  final int total;
  final String apiUrl;
  final Map<String, dynamic> bookingInfo;
  final String initialStatus;

  const CameraReceiptPage({super.key, required this.bookingCode, required this.total, required this.apiUrl, required this.bookingInfo, required this.initialStatus});

  @override
  State<CameraReceiptPage> createState() => _CameraReceiptPageState();
}

class _CameraReceiptPageState extends State<CameraReceiptPage> {
  String _status = '';
  Timer? _pollTimer;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _checkStatus();
    _pollTimer = Timer.periodic(const Duration(seconds: 8), (_) => _checkStatus());
  }

  @override
  void dispose() { _pollTimer?.cancel(); super.dispose(); }

  String _rupiah(dynamic value) {
    final amount = (value as num?)?.toInt() ?? 0;
    return 'Rp ${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';
  }

  Future<void> _checkStatus() async {
    if (_loading) return;
    _loading = true;
    try {
      final uri = Uri.parse(widget.apiUrl).replace(queryParameters: {'action': 'status', 'booking_code': widget.bookingCode});
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode == 200 && data['success'] == true && mounted) {
        final newStatus = data['payment_status']?.toString() ?? _status;
        if (newStatus != _status) setState(() => _status = newStatus);
      }
    } catch (_) {
      // Status terakhir tetap ditampilkan jika jaringan sementara terputus.
    } finally { _loading = false; }
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.bookingInfo;
    final paid = _status == 'LUNAS';
    final city = info['pickup_city']?.toString() ?? '-';
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),
      appBar: AppBar(title: const Text('Struk Penyewaan'), backgroundColor: const Color(0xFFF8F7FC), foregroundColor: const Color(0xFF19172A), elevation: 0),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE5DDFB))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Column(children: [Icon(paid ? Icons.check_circle : Icons.receipt_long, color: paid ? Colors.green : const Color(0xFF6038E8), size: 48), const SizedBox(height: 8), Text(paid ? 'PEMBAYARAN LUNAS' : 'PESANAN TERCATAT', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: paid ? Colors.green : const Color(0xFF6038E8))), const SizedBox(height: 4), Text(paid ? 'Terima kasih, pembayaran sudah dikonfirmasi.' : 'Tunjukkan kode booking ini kepada kasir untuk proses pembayaran/verifikasi.', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF89859E), fontSize: 11, height: 1.4))])),
          const Divider(height: 28),
          const Text('KODE BOOKING', style: TextStyle(color: Color(0xFF89859E), fontSize: 10, fontWeight: FontWeight.w800)),
          SelectableText(widget.bookingCode, style: const TextStyle(color: Color(0xFF6038E8), fontSize: 22, fontWeight: FontWeight.w900)),
          const Divider(height: 24),
          _receiptRow('Nama penyewa', info['customer_name']),
          _receiptRow('No. WhatsApp', info['phone']),
          _receiptRow('Kamera', info['camera_name']),
          _receiptRow('Durasi', '${info['rental_days']} hari'),
          _receiptRow('Pengambilan', '${info['start_date']} • ${info['pickup_time']}'),
          _receiptRow('Pengembalian', info['return_date']),
          _receiptRow('Lokasi', '$city — ${info['pickup_address']}'),
          _receiptRow('Metode', info['payment_method'] == 'QRIS' ? 'QRIS' : 'Tunai di kasir'),
          const Divider(height: 24),
          _receiptRow('Subtotal', _rupiah(info['subtotal'])),
          _receiptRow('Diskon', _rupiah(info['discount'])),
          _receiptRow('TOTAL', _rupiah(widget.total), bold: true),
          const Divider(height: 24),
          Row(children: [const Text('Status pembayaran', style: TextStyle(color: Color(0xFF89859E), fontSize: 12)), const Spacer(), Flexible(child: Text(_status.replaceAll('_', ' '), textAlign: TextAlign.end, style: TextStyle(color: paid ? Colors.green : Colors.orange.shade800, fontWeight: FontWeight.w900, fontSize: 11)))]),
          const SizedBox(height: 12),
          if (!paid) const Text('Status akan diperbarui otomatis setelah kasir mengonfirmasi pembayaran di halaman kasir.', style: TextStyle(color: Color(0xFF89859E), fontSize: 10.5, height: 1.4)),
          if (paid) const Center(child: Padding(padding: EdgeInsets.only(top: 10), child: Text('Simpan atau tunjukkan struk ini saat mengambil kamera.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF89859E), fontSize: 11)))),
        ])),
        const SizedBox(height: 14),
        OutlinedButton.icon(onPressed: _checkStatus, icon: const Icon(Icons.refresh), label: const Text('Perbarui status pembayaran')),
        const SizedBox(height: 8),
        ElevatedButton(
          onPressed: () {
            // Hapus seluruh halaman pembayaran/booking dan buka HomePage langsung.
            // Jangan popUntil(route.isFirst), karena route pertama aplikasi adalah login.
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute<void>(
                builder: (_) => const HomePage(),
              ),
              (route) => false,
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6038E8),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          child: const Text('Kembali ke Beranda'),
        ),
      ]),
    );
  }

  Widget _receiptRow(String label, dynamic value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(flex: 4, child: Text(label, style: TextStyle(color: bold ? const Color(0xFF19172A) : const Color(0xFF89859E), fontSize: 11.5, fontWeight: bold ? FontWeight.w900 : FontWeight.w500))),
      const SizedBox(width: 8),
      Expanded(flex: 6, child: Text(value?.toString() ?? '-', textAlign: TextAlign.end, style: TextStyle(color: const Color(0xFF19172A), fontSize: 11.5, fontWeight: bold ? FontWeight.w900 : FontWeight.w700))),
    ]),
  );
}
