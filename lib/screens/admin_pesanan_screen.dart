import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../widgets_customer.dart';
import 'admin_pesanan_detail_screen.dart';

class AdminPesananScreen extends StatefulWidget {
  const AdminPesananScreen({super.key});
  @override
  State<AdminPesananScreen> createState() => _AdminPesananScreenState();
}

class _AdminPesananScreenState extends State<AdminPesananScreen> {
  String _filter = '';
  late Future<Map<String, dynamic>> _future;

  static const _tabs = {
    '': 'Semua',
    'menunggu_pembayaran': 'Menunggu',
    'diproses': 'Diproses',
    'dikirim': 'Dikirim',
    'selesai': 'Selesai',
    'dibatalkan': 'Batal',
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _future = ApiService.get('pesanan_admin.php', {'status': _filter});

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Pesanan Masuk',
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: () => setState(_load)),
      ],
      body: Column(children: [
        SizedBox(
          height: 60,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            children: _tabs.entries
                .map((e) => PillChip(
                    label: e.value,
                    selected: _filter == e.key,
                    onTap: () => setState(() {
                          _filter = e.key;
                          _load();
                        })))
                .toList(),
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
              return ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final o = list[i];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () async {
                      await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => AdminPesananDetailScreen(
                                  orderId: toInt(o['id']))));
                      if (mounted) setState(_load);
                    },
                    title: Text('#${o['kode']} • ${o['pemesan']}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(
                        '${waktu(o['created_at'])}\n${o['jml_item']} item • ${rupiah.format(toInt(o['total']))}',
                        style: const TextStyle(fontSize: 12)),
                    isThreeLine: true,
                    trailing: StatusBadge(o['status']),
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
