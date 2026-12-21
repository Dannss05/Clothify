import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../api_service.dart';
import '../constants.dart';
import '../widgets.dart';

/// Riwayat perjalanan paket (diperbarui otomatis tiap 10 detik)
class LacakResiScreen extends StatefulWidget {
  final int orderId;
  const LacakResiScreen({super.key, required this.orderId});
  @override
  State<LacakResiScreen> createState() => _LacakResiScreenState();
}

class _LacakResiScreenState extends State<LacakResiScreen> {
  late Future<Map<String, dynamic>> _future;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted) setState(_load);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _load() => _future =
      ApiService.get('lacak_resi.php', {'order_id': '${widget.orderId}'});

  String _fmt(String date, String time) {
    final d = DateTime.tryParse('$date $time'.trim());
    if (d == null) return '$date $time'.trim();
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(d);
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Lacak Paket',
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData && snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: kGreen));
          }
          if (snap.hasError || snap.data == null) {
            return const Center(child: Text('Gagal memuat data pelacakan'));
          }
          final r = snap.data!;
          if (r['success'] != true) {
            return Center(
                child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(r['message']?.toString() ?? 'Data belum tersedia',
                  textAlign: TextAlign.center),
            ));
          }
          final d = (r['data'] is Map)
              ? Map<String, dynamic>.from(r['data'])
              : <String, dynamic>{};
          final summary = (d['summary'] is Map)
              ? Map<String, dynamic>.from(d['summary'])
              : <String, dynamic>{};
          final manifest = (d['manifest'] is List) ? d['manifest'] as List : [];
          final delivered = d['delivered'] == true;
          final kurir = (summary['courier_name'] ?? r['kurir'] ?? '')
              .toString()
              .toUpperCase();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: kField, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  Icon(delivered ? Icons.inventory_2 : Icons.local_shipping,
                      size: 40, color: kGreenDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(kurir,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16)),
                        Row(children: [
                          Flexible(child: Text('Resi: ${r['resi']}')),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(
                                  ClipboardData(text: r['resi'].toString()));
                              snack(context, 'Nomor resi disalin');
                            },
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(Icons.copy, size: 16, color: kGreenDark),
                            ),
                          ),
                        ]),
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                              color: (delivered ? kGreenDark : Colors.blue)
                                  .withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10)),
                          child: Text(
                              delivered ? 'Paket telah diterima' : 'Dalam pengiriman',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: delivered ? kGreenDark : Colors.blue)),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
              const Text('Riwayat Perjalanan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 10),
              if (manifest.isEmpty)
                const Text('Belum ada riwayat dari kurir.',
                    style: TextStyle(color: Colors.black54)),
              for (var i = 0; i < manifest.length; i++)
                _event(manifest[i] is Map ? manifest[i] as Map : {}, i == 0,
                    i == manifest.length - 1),
              const SizedBox(height: 10),
              const Center(
                child: Text('Diperbarui otomatis',
                    style: TextStyle(fontSize: 11, color: Colors.black45)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _event(Map m, bool terbaru, bool terakhir) {
    final desc =
        (m['manifest_description'] ?? m['description'] ?? '').toString();
    final waktu =
        _fmt((m['manifest_date'] ?? '').toString(), (m['manifest_time'] ?? '').toString());
    final kota = (m['city_name'] ?? '').toString();
    final c = terbaru ? kGreen : const Color(0xFFB8C4BE);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 26,
          child: Column(children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: terbaru ? kGreen : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: c, width: 3),
              ),
            ),
            if (!terakhir) Expanded(child: Container(width: 2, color: c)),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(desc,
                    style: TextStyle(
                        fontWeight: terbaru ? FontWeight.bold : FontWeight.w500)),
                Text([waktu, kota].where((e) => e.isNotEmpty).join(' • '),
                    style: const TextStyle(fontSize: 12, color: Colors.black54)),
              ],
            ),
          ),
        ),
      ]),
    );
  }
}
