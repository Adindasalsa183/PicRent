import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:http/http.dart' as http;

/// Mengambil katalog tambahan yang dikelola dari dashboard kasir PicRent.
class CatalogService {
  static String get _host {
    if (kIsWeb) return 'http://localhost/PicRent_App/picrent_app';
    if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2/PicRent_App/picrent_app';
    return 'http://localhost/PicRent_App/picrent_app';
  }

  static String resolveImage(String path) {
    final value = path.trim();
    if (value.isEmpty) return '';
    if (value.startsWith('http://') || value.startsWith('https://')) return value;
    return '$_host/${value.replaceFirst(RegExp(r'^/'), '')}';
  }

  Future<List<Map<String, dynamic>>> getItems(String type) async {
    final uri = Uri.parse('$_host/catalog_api.php').replace(
      queryParameters: {'type': type},
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) {
      throw Exception('Gagal memuat katalog (${response.statusCode})');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map || decoded['success'] != true || decoded['data'] is! List) {
      throw Exception(decoded is Map ? decoded['message'] ?? 'Respons katalog tidak valid' : 'Respons katalog tidak valid');
    }
    return (decoded['data'] as List).map((e) {
      final item = Map<String, dynamic>.from(e as Map);
      final image = resolveImage((item['image'] ?? item['image_url'] ?? '').toString());
      item['image'] = image;
      item['avatar'] = resolveImage((item['avatar'] ?? image).toString());
      item['portfolio'] = resolveImage((item['portfolio'] ?? image).toString());
      return item;
    }).toList();
  }
}
