import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../widgets_customer.dart';

class AdminPesananDetailScreen extends StatefulWidget {
  final int orderId;
  const AdminPesananDetailScreen({super.key, required this.orderId});
  @override
  State<AdminPesananDetailScreen> createState() =>
      _AdminPesananDetailScreenState();
}

class _AdminPesananDetailScreenState extends State<AdminPesananDetailScreen> {
  late Future<Map<String, dynamic>> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _future =
      ApiService.get('pesanan_detail.php', {'id': '${widget.orderId}'});

  Future<void> _ubah(String status, {String? konfirmasi, String? resi}) async {
    if (konfirmasi != null) {
      final yes = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(konfirmasi),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Tidak')),
            TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Ya')),
          ],
        ),
      );
      if (yes != true) return;
    }
    setState(() => _busy = true);
    try {
      final res = await ApiService.post('pesanan_update.php', {
        'id': widget.orderId,
        'status': status,
        if (resi != null) 'resi': resi,
      });
      if (!mounted) return;
      snack(context, res['message'] ?? '');
      setState(_load);
    } catch (_) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _kirim(Map<String, dynamic> o) async {
    final c = TextEditingController();
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kirim Pesanan'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(
              'Kurir pilihan pembeli: ${(o['kurir'] ?? '-').toString().toUpperCase()} ${o['layanan'] ?? ''}'),
          const SizedBox(height: 10),
          TextField(
              controller: c,
              decoration: const InputDecoration(
                  labelText: 'Nomor resi (kosongkan = otomatis)')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Kirim')),
        ],
      ),
    );
    if (yes != true) return;
    await _ubah('dikirim', resi: c.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Detail Pesanan',
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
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
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(children: [
                Expanded(
                  child: Text('#${o['kode']}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                StatusBadge(st),
              ]),
              Text(waktu(o['created_at']),
                  style: const TextStyle(color: Colors.black54, fontSize: 12)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: kField, borderRadius: BorderRadius.circular(14)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(o['nama_penerima']?.toString() ?? o['pemesan'],
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text('Telp: ${o['telepon']}'),
                    Text('${o['alamat']}'),
                    const SizedBox(height: 6),
                    Text(
                        'Kurir: ${(o['kurir'] ?? '-').toString().toUpperCase()} ${o['layanan'] ?? ''} • estimasi ${o['etd'] ?? '-'}'),
                    Text(
                        'Pembayaran: ${o['metode'] == 'va' ? 'Virtual Account ${o['bank']} (${o['va_number']})' : (o['metode'] == 'qris' ? 'QRIS' : 'Belum dipilih')}'),
                    if ((o['resi'] ?? '').toString().isNotEmpty)
                      Text('Resi: ${o['resi']}',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const Text('Barang',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ...items.map((it) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ProdukImage(
                        gambar: it['gambar']?.toString(), size: 50, radius: 10),
                    title: Text(it['nama']),
                    subtitle: Text(
                        '${it['warna']} - ${it['ukuran']}  x${it['jumlah']}'),
                    trailing: Text(rupiah
                        .format(toInt(it['harga']) * toInt(it['jumlah']))),
                  )),
              const Divider(),
              Row(children: [
                const Text('Total (termasuk ongkir)'),
                const Spacer(),
                Text(rupiah.format(toInt(o['total'])),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                        color: kGreenDark)),
              ]),
              const SizedBox(height: 22),
              if (st == 'menunggu_pembayaran' && o['metode'] == 'va')
                const Text(
                    'Menunggu pembayaran Virtual Account. Status berubah otomatis setelah dibayar.',
                    style: TextStyle(color: Colors.black54, fontSize: 12)),
              if (st == 'menunggu_pembayaran' && o['metode'] != 'va') ...[
                const Text(
                    'Cek mutasi/notifikasi QRIS kamu. Jika uang sudah masuk, konfirmasi pembayaran.',
                    style: TextStyle(color: Colors.black54, fontSize: 12)),
                const SizedBox(height: 8),
                GreenButton(
                    text: 'Konfirmasi Pembayaran',
                    loading: _busy,
                    onPressed: () => _ubah('diproses',
                        konfirmasi: 'Pembayaran sudah diterima?')),
              ],
              if (st == 'diproses')
                GreenButton(
                    text: 'Kirim Pesanan',
                    loading: _busy,
                    onPressed: () => _kirim(Map<String, dynamic>.from(o))),
              if (st == 'dikirim')
                GreenButton(
                    text: 'Tandai Selesai',
                    loading: _busy,
                    onPressed: () => _ubah('selesai')),
              if (st == 'menunggu_pembayaran' || st == 'diproses') ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kRed,
                      side: const BorderSide(color: kRed),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _busy
                        ? null
                        : () => _ubah('dibatalkan',
                            konfirmasi:
                                'Batalkan pesanan? Stok akan dikembalikan.'),
                    child: const Text('Batalkan Pesanan'),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
