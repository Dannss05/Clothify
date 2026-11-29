import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});
  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  String _filter = '';
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ApiService.get('riwayat.php', {'tipe': _filter});
  }

  void _set(String f) => setState(() {
        _filter = f;
        _load();
      });

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Riwayat Transaksi',
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: () => setState(_load)),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              PillChip(label: 'Semua', selected: _filter == '', onTap: () => _set('')),
              PillChip(
                  label: 'Masuk',
                  selected: _filter == 'masuk',
                  onTap: () => _set('masuk')),
              PillChip(
                  label: 'Keluar',
                  selected: _filter == 'keluar',
                  onTap: () => _set('keluar')),
            ]),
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
                  return const Center(child: Text('Gagal memuat riwayat'));
                }
                final list = snap.data!['data'] as List;
                if (list.isEmpty) {
                  return const Center(child: Text('Belum ada transaksi'));
                }
                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final t = list[i];
                    final masuk = t['tipe'] == 'masuk';
                    final c = masuk ? kGreen : kRed;
                    final ket = (t['keterangan'] ?? '').toString();
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: c.withOpacity(0.15),
                        child: Icon(
                            masuk ? Icons.arrow_upward : Icons.arrow_downward,
                            color: c),
                      ),
                      title: Text(masuk ? 'Stok Masuk' : 'Stok Keluar',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${t['nama']}\n${tgl(t['tanggal'])} • ${t['jumlah']} pcs${ket.isEmpty ? '' : ' • $ket'}',
                          style: const TextStyle(fontSize: 12)),
                      isThreeLine: true,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                            color: c.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12)),
                        child: Text('${masuk ? '+' : '-'}${t['jumlah']}',
                            style: TextStyle(
                                color: masuk ? kGreenDark : kRed,
                                fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
