import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Alamat bawaan: Chrome -> localhost, emulator Android -> 10.0.2.2
  // HP asli: tidak perlu ubah kode. Ketuk ikon gear di layar login lalu isi IP laptop.
  static final String defaultBaseUrl =
      kIsWeb ? 'http://localhost/clothify_api' : 'http://10.0.2.2/clothify_api';
  static String baseUrl = defaultBaseUrl;

  /// Dipanggil sekali saat aplikasi dibuka: pakai alamat server yang tersimpan
  static Future<void> loadBaseUrl() async {
    final p = await SharedPreferences.getInstance();
    baseUrl = p.getString('base_url') ?? defaultBaseUrl;
  }

  /// Simpan alamat server. Boleh cukup IP saja, mis. "192.168.1.10"
  static Future<void> setBaseUrl(String url) async {
    var u = url.trim();
    if (u.isEmpty) return;
    if (!u.startsWith('http')) u = 'http://$u';
    while (u.endsWith('/')) {
      u = u.substring(0, u.length - 1);
    }
    if (!u.endsWith('/clothify_api')) u = '$u/clothify_api';
    baseUrl = u;
    final p = await SharedPreferences.getInstance();
    await p.setString('base_url', u);
  }

  static String get uploadsUrl => '$baseUrl/uploads';
  // Taruh gambar QRIS kamu di clothify_api/qris/qris.png
  static String get qrisUrl => '$baseUrl/qris/qris.png';

  /// Upload foto produk, mengembalikan nama file (null kalau gagal)
  static Future<String?> uploadImage(XFile file) async {
    try {
      final req = http.MultipartRequest(
          'POST', Uri.parse('$baseUrl/upload_gambar.php'));
      req.files.add(http.MultipartFile.fromBytes(
          'gambar', await file.readAsBytes(),
          filename: file.name));
      final res = await http.Response.fromStream(await req.send());
      final j = jsonDecode(res.body);
      return j['success'] == true ? j['file'] as String : null;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> body) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/$endpoint'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> get(String endpoint,
      [Map<String, String>? query]) async {
    final uri = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: query);
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    return jsonDecode(res.body);
  }
}
