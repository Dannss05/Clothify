import 'package:flutter/material.dart';
import 'api_service.dart';

/// Dialog untuk mengisi alamat server (IP laptop yang menjalankan XAMPP) + tombol tes koneksi.
Future<void> tampilkanPengaturanServer(BuildContext context) async {
  final c = TextEditingController(text: ApiService.baseUrl);
  String hasil = '';
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setD) => AlertDialog(
        title: const Text('Alamat Server'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
              'Isi IP laptop yang menjalankan XAMPP (cek dengan ipconfig), contoh: 192.168.1.10. HP dan laptop harus satu WiFi.',
              style: TextStyle(fontSize: 12)),
          const SizedBox(height: 10),
          TextField(
            controller: c,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(labelText: 'Alamat server'),
          ),
          if (hasil.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(hasil,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
        ]),
        actions: [
          TextButton(
            onPressed: () async {
              await ApiService.setBaseUrl(c.text);
              c.text = ApiService.baseUrl;
              setD(() => hasil = 'Menguji koneksi...');
              try {
                final r = await ApiService.get('kategori.php');
                setD(() => hasil = r['success'] == true
                    ? '✓ Terhubung ke server'
                    : '! Server menjawab tetapi ada masalah');
              } catch (_) {
                setD(() => hasil = '✗ Tidak bisa terhubung');
              }
            },
            child: const Text('Simpan & Tes'),
          ),
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Tutup')),
        ],
      ),
    ),
  );
}
