import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import 'produk_screen.dart';

class StokMenipisScreen extends StatelessWidget {
  const StokMenipisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Stok Menipis',
      body: FutureBuilder<Map<String, dynamic>>(
        future: ApiService.get('stok_menipis.php'),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: kGreen));
          }
          if (snap.hasError || snap.data == null) {
            return const Center(child: Text('Gagal memuat data'));
          }
          final list = snap.data!['data'] as List;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: const Color(0xFFFFF0C9),
                    borderRadius: BorderRadius.circular(16)),
                child: const Column(children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 40, color: Color(0xFFE5484D)),
                  SizedBox(height: 4),
                  Text('Perhatian!',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('Beberapa produk memiliki\nstok di bawah batas minimum.',
                      textAlign: TextAlign.center),
                ]),
              ),
              const SizedBox(height: 12),
              if (list.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('Semua stok aman 🎉')),
                ),
              ...list.map((p) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE3EAE6)),
                        borderRadius: BorderRadius.circular(14)),
                    child: Row(children: [
                      ProdukImage(
                          gambar: p['gambar']?.toString(), size: 48, radius: 10),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['nama'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Text('Stok: ${p['stok']}  |  Min: ${p['min_stok']}',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                      ),
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: kRed,
                        child: Text('${toInt(p['stok'])}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  )),
              const SizedBox(height: 8),
              GreenButton(
                text: 'Lihat Semua Produk',
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ProdukScreen())),
              ),
            ],
          );
        },
      ),
    );
  }
}
