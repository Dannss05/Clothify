import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../widgets_customer.dart';
import 'lacak_pesanan_screen.dart';

class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});
  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  String _filter = '';
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<Map<String, dynamic>> _fetch() async => ApiService.get('pesanan.php',
      {'user_id': '${await currentUserId()}', 'status': _filter});

  void _load() {
    _future = _fetch();
  }

  void _set(String f) => setState(() {
        _filter = f;
        _load();
      });

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Pesanan Saya',
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: () => setState(_load)),
      ],
      body: Column(children: [
        SizedBox(
          height: 60,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            children: [
              PillChip(label: 'Semua', selected: _filter == '', onTap: () => _set('')),
              PillChip(
                  label: 'Diproses',
                  selected: _filter == 'diproses',
                  onTap: () => _set('diproses')),
              PillChip(
                  label: 'Dikirim',
                  selected: _filter == 'dikirim',
                  onTap: () => _set('dikirim')),
              PillChip(
                  label: 'Selesai',
                  selected: _filter == 'selesai',
                  onTap: () => _set('selesai')),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<Map<String, dynamic>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) {
                return const Center(
                    child: CircularProgressIndicator(color: kGreen));
              }
              if (snap.hasError || snap.data == null) {
                return const Center(child: Text('Gagal memuat pesanan'));
              }
              final list = snap.data!['data'] as List;
              if (list.isEmpty) {
                return const Center(child: Text('Belum ada pesanan'));
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final o = list[i];
                  return GestureDetector(
                    onTap: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  LacakPesananScreen(orderId: toInt(o['id']))));
                      if (mounted) setState(_load);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE3EAE6)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(children: [
                        ProdukImage(
                            gambar: o['gambar']?.toString(), size: 70, radius: 12),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Expanded(
                                  child: Text('#${o['kode']}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ),
                                StatusBadge(o['status']),
                              ]),
                              Text(waktu(o['created_at']),
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54)),
                              Text(
                                  '${o['nama_item']}${toInt(o['jml_item']) > 1 ? ' • ${o['jml_item']} item' : ''}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12)),
                              Text('Total: ${rupiah.format(toInt(o['total']))}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              const Align(
                                alignment: Alignment.centerRight,
                                child: Text('Lihat Detail →',
                                    style: TextStyle(
                                        color: kGreenDark, fontSize: 12)),
                              ),
                            ],
                          ),
                        ),
                      ]),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ]),
    );
  }
}
