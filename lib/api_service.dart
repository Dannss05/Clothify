import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ApiService {
  // Emulator Android  : http://10.0.2.2/clothify_api
  // HP asli (1 WiFi)  : http://IP_LAPTOP/clothify_api  (cek dengan ipconfig)
  static const String baseUrl = 'http://localhost/clothify_api';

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
    final res = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> get(String endpoint,
      [Map<String, String>? query]) async {
    final uri = Uri.parse('$baseUrl/$endpoint').replace(queryParameters: query);
    final res = await http.get(uri);
    return jsonDecode(res.body);
  }
}
