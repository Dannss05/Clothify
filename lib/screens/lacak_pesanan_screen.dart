import 'dart:async';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../widgets_customer.dart';
import 'pembayaran_screen.dart';
import 'lacak_resi_screen.dart';

class LacakPesananScreen extends StatefulWidget {
  final int orderId;
  const LacakPesananScreen({super.key, required this.orderId});
  @override
  State<LacakPesananScreen> createState() => _LacakPesananScreenState();
}

class _LacakPesananScreenState extends State<LacakPesananScreen> {
  late Future<Map<String, dynamic>> _future;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // perbarui status otomatis (pembayaran masuk, paket bergerak, dll)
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
      ApiService.get('pesanan_detail.php', {'id': '${widget.orderId}'});

  Future<void> _wa(String kode) async {
    final teks = Uri.encodeComponent(
        'Halo admin Clothify, saya ingin menanyakan pesanan #$kode');
    final ok = await launchUrl(Uri.parse('https://wa.me/$kAdminWa?text=$teks'),
        mode: LaunchMode.externalApplication);
    if (!ok && mounted) snack(context, 'Tidak bisa membuka WhatsApp');
  }

  Widget _step(
      {required String title,
      required String sub,
      required bool done,
      required bool current,
      required bool last}) {
    final c = done || current ? kGreen : const Color(0xFFD5DDD9);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SizedBox(
          width: 30,
          child: Column(children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: done ? kGreen : Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: c, width: current ? 6 : 2),
              ),
              child: done
                  ? const Icon(Icons.check, size: 15, color: Colors.black)
                  : null,
            ),
            if (!last) Expanded(child: Container(width: 2, color: c)),
          ]),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: done || current ? kInk : Colors.black45)),
                if (sub.isNotEmpty)
                  Text(sub,
                      style: TextStyle(
                          fontSize: 12,
                          color: done || current
                              ? Colors.black54
                              : Colors.black38)),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Lacak Pesanan',
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData && snap.connectionState != ConnectionState.done) {
            return const Center(
                child: CircularProgressIndicator(color: kGreen));
          }
          if (snap.hasError ||
              snap.data == null ||
              snap.data!['success'] != true) {
            return const Center(child: Text('Gagal memuat pesanan'));
          }
          final o = snap.data!['order'];
          final st = o['status'] as String;
          final items = o['items'] as List;
          final batal = st == 'dibatalkan';
          const doneMap = {
            'menunggu_pembayaran': 1,
            'diproses': 2,
            'dikirim': 3,
            'selesai': 5
          };
          final done = doneMap[st] ?? 0;
          final cur = st == 'selesai' ? -1 : done;

          String sub(int i) {
            switch (i) {
              case 0:
                return waktu(o['created_at']);
              case 1:
                return o['dibayar_at'] != null
                    ? waktu(o['dibayar_at'])
                    : 'Menunggu pembayaran';
              case 2:
                return st == 'diproses' ? 'Sedang disiapkan oleh admin' : '';
              case 3:
                if (st == 'dikirim' && o['tracking_terakhir'] is Map) {
                  return o['tracking_terakhir']['deskripsi'].toString();
                }
                return o['dikirim_at'] != null
                    ? waktu(o['dikirim_at'])
                    : (st == 'dikirim'
                        ? 'Sedang dalam perjalanan'
                        : 'Akan segera dikirim');
              default:
                return o['selesai_at'] != null ? waktu(o['selesai_at']) : '';
            }
          }

          const titles = [
            'Pesanan Dibuat',
            'Pembayaran Berhasil',
            'Pesanan Diproses',
            'Dalam Pengiriman',
            'Pesanan Selesai'
          ];

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: kField, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.local_shipping, size: 42, color: kGreenDark),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pesanan #${o['kode']}',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        StatusBadge(st),
                        const SizedBox(height: 4),
                        Text(waktu(o['created_at']),
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black54)),
                      ],
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              if (batal)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: kRed.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Text(
                      'Pesanan ini dibatalkan (pembayaran tidak diselesaikan atau dibatalkan admin). Stok sudah dikembalikan.'),
                )
              else
                for (var i = 0; i < 5; i++)
                  _step(
                      title: titles[i],
                      sub: sub(i),
                      done: i < done,
                      current: i == cur,
                      last: i == 4),
              const Divider(height: 28),
              const Text('Rincian Pesanan',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...items.map((it) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      ProdukImage(
                          gambar: it['gambar']?.toString(),
                          size: 50,
                          radius: 10),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(it['nama'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            Text(
                                '${it['warna']} - ${it['ukuran']}  x${it['jumlah']}',
                                style: const TextStyle(
                                    fontSize: 12, color: Colors.black54)),
                          ],
                        ),
                      ),
                      Text(rupiah
                          .format(toInt(it['harga']) * toInt(it['jumlah']))),
                    ]),
                  )),
              const Divider(height: 24),
              _baris('Subtotal', rupiah.format(toInt(o['subtotal']))),
              _baris('Ongkos Kirim', rupiah.format(toInt(o['ongkir']))),
              _baris('Total', rupiah.format(toInt(o['total'])), bold: true),
              const SizedBox(height: 10),
              Text(
                  'Dikirim ke: ${o['nama_penerima']} (${o['telepon']})\n${o['alamat']}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
              if ((o['kurir'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: kField, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pengiriman',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                          '${o['kurir'].toString().toUpperCase()} ${o['layanan'] ?? ''} • estimasi ${(o['etd'] ?? '').toString().isEmpty ? '-' : o['etd']}'),
                      if ((o['resi'] ?? '').toString().isNotEmpty)
                        Text('No. Resi: ${o['resi']}',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
              if ((o['resi'] ?? '').toString().isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kGreenDark,
                      side: const BorderSide(color: kGreenDark, width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                LacakResiScreen(orderId: widget.orderId))),
                    icon: const Icon(Icons.route),
                    label: const Text('Lacak Paket'),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (st == 'menunggu_pembayaran') ...[
                GreenButton(
                  text: 'Bayar Sekarang',
                  onPressed: () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                PembayaranScreen(orderId: widget.orderId)));
                    if (mounted) setState(_load);
                  },
                ),
                const SizedBox(height: 10),
              ],
              SizedBox(
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kGreenDark,
                    side: const BorderSide(color: kGreenDark, width: 1.5),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => _wa(o['kode']),
                  icon: const Icon(Icons.chat),
                  label: const Text('Hubungi Admin'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _baris(String l, String r, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Text(l, style: TextStyle(fontWeight: bold ? FontWeight.bold : null)),
          const Spacer(),
          Text(r,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: bold ? kGreenDark : null,
                  fontSize: bold ? 17 : 14)),
        ]),
      );
}
