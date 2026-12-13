import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../widgets.dart';

/// Riwayat perjalanan paket dari kurir (lewat endpoint track/waybill RajaOngkir)
class LacakResiScreen extends StatefulWidget {
  final int orderId;
  const LacakResiScreen({super.key, required this.orderId});
  @override
  State<LacakResiScreen> createState() => _LacakResiScreenState();
}

class _LacakResiScreenState extends State<LacakResiScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = ApiService.get('lacak_resi.php', {'order_id': '${widget.orderId}'});
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Lacak Paket',
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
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
          final d = (r['data'] is Map) ? Map<String, dynamic>.from(r['data']) : <String, dynamic>{};
          final summary = (d['summary'] is Map) ? Map<String, dynamic>.from(d['summary']) : <String, dynamic>{};
          final manifest = (d['manifest'] is List) ? d['manifest'] as List : <dynamic>[];
          final delivered = d['delivered'] == true;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: kField, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        (summary['courier_name'] ?? r['kurir'].toString().toUpperCase())
                            .toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('Resi: ${r['resi']}'),
                    if (summary['status'] != null)
                      Text('Status: ${summary['status']}'),
                    if (delivered)
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text('Paket sudah diterima',
                            style: TextStyle(
                                color: kGreenDark, fontWeight: FontWeight.bold)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Riwayat Perjalanan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              if (manifest.isEmpty)
                const Text('Belum ada riwayat dari kurir.',
                    style: TextStyle(color: Colors.black54)),
              ...manifest.map((m) {
                final mm = (m is Map) ? m : {};
                final desc = (mm['manifest_description'] ?? mm['description'] ?? '').toString();
                final waktu = '${mm['manifest_date'] ?? ''} ${mm['manifest_time'] ?? ''}'.trim();
                final kota = (mm['city_name'] ?? '').toString();
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.circle, size: 14, color: kGreen),
                  title: Text(desc),
                  subtitle: Text([waktu, kota].where((e) => e.isNotEmpty).join(' • '),
                      style: const TextStyle(fontSize: 12)),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
