
import 'dart:convert';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// ============================================================
// MODEL DATA KAMERA
// ============================================================

class Item {
  final int id;
  final String name;
  final String description;
  final num price;
  final String? imageUrl;

  const Item({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageUrl,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    final dynamic rawPrice = json['price'] ?? json['harga'] ?? 0;

    num parsedPrice = 0;

    if (rawPrice is num) {
      parsedPrice = rawPrice;
    } else {
      parsedPrice = num.tryParse(
            rawPrice.toString()
                .replaceAll('.', '')
                .replaceAll(',', '.'),
          ) ??
          0;
    }

    return Item(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      name: (
        json['name'] ??
        json['nama'] ??
        json['title'] ??
        json['nama_kamera'] ??
        'Nama kamera tidak tersedia'
      ).toString(),
      description: (
        json['description'] ??
        json['deskripsi'] ??
        json['keterangan'] ??
        ''
      ).toString(),
      price: parsedPrice,
      imageUrl: (
        json['image_url'] ??
        json['image'] ??
        json['gambar'] ??
        json['foto']
      )?.toString(),
    );
  }
}

// ============================================================
// API SERVICE
// ============================================================

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    return 'http://localhost:8000/api';
  }

  Future<List<Item>> getItems() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/items'),
            headers: const {
              'Accept': 'application/json',
            },
          )
          .timeout(
            const Duration(seconds: 20),
          );

      if (response.statusCode != 200) {
        throw Exception(
          'Server error: ${response.statusCode}',
        );
      }

      if (response.body.trim().isEmpty) {
        return [];
      }

      final dynamic decoded = jsonDecode(response.body);

      // Jika API langsung mengembalikan List.
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map(
              (item) => Item.fromJson(
                Map<String, dynamic>.from(item),
              ),
            )
            .toList();
      }

      // Jika API mengembalikan Map.
      if (decoded is Map) {
        final Map<String, dynamic> json =
            Map<String, dynamic>.from(decoded);

        dynamic data;

        if (json['data'] is List) {
          data = json['data'];
        } else if (json['items'] is List) {
          data = json['items'];
        } else if (json['products'] is List) {
          data = json['products'];
        } else if (json['results'] is List) {
          data = json['results'];
        }

        if (data is List) {
          return data
              .whereType<Map>()
              .map(
                (item) => Item.fromJson(
                  Map<String, dynamic>.from(item),
                ),
              )
              .toList();
        }

        // Jika API hanya mengembalikan satu data kamera.
        if (json.containsKey('id') ||
            json.containsKey('name') ||
            json.containsKey('nama')) {
          return [
            Item.fromJson(json),
          ];
        }

        throw Exception(
          'Daftar kamera tidak ditemukan.',
        );
      }

      throw Exception(
        'Format respons API tidak dikenali.',
      );
    } catch (e) {
      throw Exception(
        'Gagal mengambil data kamera: $e',
      );
    }
  }
}

// ============================================================
// ITEM LIST SCREEN
// ============================================================

class ItemListScreen extends StatefulWidget {
  final String initialQuery;

  const ItemListScreen({
    super.key,
    this.initialQuery = '',
  });

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  final ApiService _apiService = ApiService();

  late Future<List<Item>> _itemsFuture;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();

    // Mengambil kata pencarian dari HomePage.
    _searchController = TextEditingController(
      text: widget.initialQuery,
    );

    // Mengambil data kamera dari API.
    _itemsFuture = _apiService.getItems();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ==========================================================
  // FUNGSI PENCARIAN KAMERA
  // ==========================================================

  List<Item> _filterItems(List<Item> items) {
    final query = _searchController.text.trim().toLowerCase();

    if (query.isEmpty) {
      return items;
    }

    return items.where((item) {
      return item.name.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
    }).toList();
  }

  // ==========================================================
  // REFRESH DATA
  // ==========================================================

  Future<void> _refreshItems() async {
    final future = _apiService.getItems();

    setState(() {
      _itemsFuture = future;
    });

    try {
      await future;
    } catch (_) {}
  }

  // ==========================================================
  // FORMAT HARGA
  // ==========================================================

  String _formatPrice(num price) {
    final digits = price.toStringAsFixed(0);
    final buffer = StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);

      final remaining = digits.length - i - 1;

      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp ${buffer.toString()}';
  }

  // ==========================================================
  // TAMPILAN LOADING
  // ==========================================================

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        color: Color(0xFF6038E8),
      ),
    );
  }

  // ==========================================================
  // TAMPILAN ERROR
  // ==========================================================

  Widget _buildError(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 60,
              color: Color(0xFF6366F1),
            ),
            const SizedBox(height: 16),
            const Text(
              'Data kamera belum dapat dimuat',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF19172A),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _refreshItems,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6038E8),
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // TAMPILAN DATA KOSONG
  // ==========================================================

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.photo_camera_back_outlined,
            size: 60,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            _searchController.text.trim().isNotEmpty
                ? 'Kamera yang kamu cari tidak ditemukan.'
                : 'Belum ada kamera tersedia.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF89859E),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // CARD KAMERA
  // ==========================================================

  Widget _buildItemCard(Item item) {
    final imageUrl = item.imageUrl;

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(
          color: Color(0xFFE5DDFB),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Container(
                width: 80,
                height: 80,
                color: const Color(0xFFF0EBFF),
                child: imageUrl != null && imageUrl.isNotEmpty
                    ? Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.camera_alt_rounded,
                            size: 35,
                            color: Color(0xFF6038E8),
                          );
                        },
                      )
                    : const Icon(
                        Icons.camera_alt_rounded,
                        size: 35,
                        color: Color(0xFF6038E8),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF19172A),
                    ),
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF89859E),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${_formatPrice(item.price)} / hari',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF6038E8),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PicRent',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF19172A),
              ),
            ),
            Text(
              'Temukan kamera untuk momen terbaikmu',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(72),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) {
                setState(() {});
              },
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Cari kamera atau deskripsi...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF6038E8),
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFFE5DDFB),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFFE5DDFB),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(
                    color: Color(0xFF6038E8),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: [
          IconButton(
            onPressed: _refreshItems,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: FutureBuilder<List<Item>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return _buildLoading();
          }

          if (snapshot.hasError) {
            return _buildError(snapshot.error!);
          }

          final items = _filterItems(
            snapshot.data ?? <Item>[],
          );

          if (items.isEmpty) {
            return RefreshIndicator(
              onRefresh: _refreshItems,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.65,
                    child: _buildEmpty(),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshItems,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                16,
                12,
                16,
                24,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                return _buildItemCard(items[index]);
              },
            ),
          );
        },
      ),
    );
  }
}
