import 'package:flutter/material.dart';

import 'sewa_kamera_page.dart';
import 'sewa_lensa_page.dart';

/// Halaman detail merek dari bagian Top Brands pada Home Page PicRent.
///
/// Halaman ini tidak membuat katalog produk baru. Saat pengguna memilih
/// Kamera atau Lensa, halaman akan membuka katalog asli sehingga data nama,
/// foto, spesifikasi, harga, dan detail produk tetap berasal dari sumbernya.
class BrandDetailPage extends StatelessWidget {
  final String brandName;
  final String series;
  final Color brandColor;

  const BrandDetailPage({
    super.key,
    required this.brandName,
    required this.series,
    required this.brandColor,
  });

  static const Color _primary = Color(0xFF6038E8);
  static const Color _background = Color(0xFFF8F7FC);
  static const Color _textDark = Color(0xFF19172A);
  static const Color _textMuted = Color(0xFF89859E);
  static const Color _border = Color(0xFFE9E4F5);

  /// Nama brand yang dipakai oleh katalog lensa.
  /// Katalog kamera menggunakan SONY (huruf kapital), sedangkan katalog
  /// lensa menggunakan Sony. Karena itu, nama keduanya dipetakan terpisah.
  String? get _lensBrand {
    final normalized = brandName.trim().toLowerCase();
    switch (normalized) {
      case 'sony':
        return 'Sony';
      case 'canon':
        return 'Canon';
      case 'nikon':
        return 'Nikon';
      case 'fujifilm':
        return 'FUJIFILM';
      default:
        // DJI dan LUMIX belum memiliki produk di katalog Sewa Lensa.
        return null;
    }
  }

  bool get _hasLens => _lensBrand != null;

  void _openCamera(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SewaKameraPage(initialBrand: _cameraBrand),
      ),
    );
  }

  void _openLens(BuildContext context) {
    final lensBrand = _lensBrand;
    if (lensBrand == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SewaLensaPage(initialBrand: lensBrand),
      ),
    );
  }

  /// Katalog kamera menggunakan nama brand berikut.
  String get _cameraBrand {
    final normalized = brandName.trim().toLowerCase();
    switch (normalized) {
      case 'sony':
        return 'SONY';
      case 'canon':
        return 'Canon';
      case 'nikon':
        return 'Nikon';
      case 'fujifilm':
        return 'FUJIFILM';
      case 'dji':
        return 'DJI';
      case 'lumix':
        return 'LUMIX';
      default:
        return brandName.trim();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHero(context)),
          SliverToBoxAdapter(child: _buildIntro()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  _buildCategoryCard(
                    icon: Icons.camera_alt_rounded,
                    eyebrow: 'KATALOG KAMERA',
                    title: 'Kamera ${brandName.trim()}',
                    description:
                        'Lihat koleksi kamera, foto produk, spesifikasi, harga sewa, dan informasi detail.',
                    enabled: true,
                    onTap: () => _openCamera(context),
                  ),
                  const SizedBox(height: 14),
                  _buildCategoryCard(
                    icon: Icons.camera_rounded,
                    eyebrow: _hasLens ? 'KATALOG LENSA' : 'BELUM TERSEDIA',
                    title: 'Lensa ${brandName.trim()}',
                    description: _hasLens
                        ? 'Jelajahi pilihan lensa beserta mount, focal length, aperture, dan harga sewanya.'
                        : 'Koleksi lensa merek ini belum tersedia pada katalog Sewa Lensa PicRent.',
                    enabled: _hasLens,
                    onTap: _hasLens ? () => _openLens(context) : null,
                  ),
                  const SizedBox(height: 18),
                  _buildInfoNote(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(20, topPadding + 12, 20, 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            brandColor.withOpacity(0.96),
            const Color(0xFF382078),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Material(
                color: Colors.white.withOpacity(0.17),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).maybePop(),
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                'PicRent',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              series.trim().isEmpty ? 'TOP BRAND' : series.toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            brandName.trim(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Temukan perangkat pilihan untuk setiap momen dan karya.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIntro() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Jelajahi koleksi',
            style: TextStyle(
              color: _textDark,
              fontSize: 21,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Pilih perangkat ${brandName.trim()} yang ingin kamu lihat.',
            style: const TextStyle(
              color: _textMuted,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard({
    required IconData icon,
    required String eyebrow,
    required String title,
    required String description,
    required bool enabled,
    required VoidCallback? onTap,
  }) {
    final iconColors = enabled
        ? const [Color(0xFFF0EBFF), Color(0xFFE5DCFF)]
        : const [Color(0xFFF2F1F5), Color(0xFFECEAF0)];

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _border),
            boxShadow: [
              BoxShadow(
                color: _primary.withOpacity(0.035),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: iconColors),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  color: enabled ? _primary : _textMuted,
                  size: 27,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: TextStyle(
                        color: enabled ? _primary : _textMuted,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.9,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      style: const TextStyle(
                        color: _textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: _textMuted,
                        fontSize: 10.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                enabled
                    ? Icons.arrow_forward_ios_rounded
                    : Icons.lock_outline_rounded,
                color: enabled ? _primary : _textMuted,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFF0EBFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.verified_user_rounded,
              color: _primary,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Informasi produk, spesifikasi, foto, dan harga diambil langsung dari katalog Sewa Kamera dan Sewa Lensa PicRent.',
              style: TextStyle(
                color: _textMuted,
                fontSize: 11.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
