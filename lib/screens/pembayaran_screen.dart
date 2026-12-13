import 'dart:async';
import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets_customer.dart';
import 'pembayaran_berhasil_screen.dart';

class PembayaranScreen extends StatefulWidget {
  final int orderId;
  const PembayaranScreen({super.key, required this.orderId});
  @override
  State<PembayaranScreen> createState() => _PembayaranScreenState();
}

class _PembayaranScreenState extends State<PembayaranScreen> {
  Timer? _timer;
  int _sisa = 0;
  int _tick = 0;
  int _total = 0;
  String _kode = '';
  bool _loaded = false;
  bool _checking = false;
  bool _selesai = false;

  @override
  void initState() {
    super.initState();
    _cek(silent: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_loaded) return;
      _tick++;
      if (_sisa > 0) setState(() => _sisa--);
      if (_tick % 10 == 0 || _sisa == 0) _cek(silent: true); // cek otomatis
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _cek({bool silent = false}) async {
    if (_selesai) return;
    if (!silent) setState(() => _checking = true);
    try {
      final r = await ApiService.get(
          'pembayaran_status.php', {'id': '${widget.orderId}'});
      if (!mounted || r['success'] != true) return;
      final st = r['status'] as String;
      setState(() {
        _total = toInt(r['total']);
        _kode = r['kode'];
        _sisa = toInt(r['sisa_detik']);
        _loaded = true;
      });
      if (st == 'diproses' || st == 'dikirim' || st == 'selesai') {
        _selesai = true;
        _timer?.cancel();
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) =>
                    PembayaranBerhasilScreen(kode: _kode, total: _total)));
      } else if (st == 'dibatalkan') {
        _selesai = true;
        _timer?.cancel();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Waktu pembayaran habis, pesanan dibatalkan')));
        Navigator.pop(context);
      } else if (!silent) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'Pembayaran belum terkonfirmasi. Coba lagi beberapa saat.')));
      }
    } catch (_) {
      if (!silent && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak bisa terhubung ke server')));
      }
    } finally {
      if (mounted && !silent) setState(() => _checking = false);
    }
  }

  String get _mmss {
    final m = (_sisa ~/ 60).toString().padLeft(2, '0');
    final s = (_sisa % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Pembayaran'),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator(color: kGreen))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                        colors: [kGreenDark, kGreen]),
                  ),
                  child: Column(children: [
                    const Text('Selesaikan pembayaran dalam',
                        style: TextStyle(
                            color: Colors.black87, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Icon(Icons.timer_outlined, color: Colors.black87),
                      const SizedBox(width: 8),
                      Text(_mmss,
                          style: const TextStyle(
                              color: Colors.black87,
                              fontSize: 32,
                              fontWeight: FontWeight.w800)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 14),
                LightCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(children: [
                    Text('Pesanan #$_kode',
                        style: const TextStyle(color: Colors.black54)),
                    const SizedBox(height: 4),
                    const Text('Total Pembayaran',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(rupiah.format(_total),
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: kGreenDark)),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: kField, borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        const Text('QRIS',
                            style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2)),
                        const SizedBox(height: 8),
                        Container(
                          color: Colors.white,
                          constraints: const BoxConstraints(
                              maxWidth: 260, maxHeight: 260),
                          child: Image.network(
                            ApiService.qrisUrl,
                            fit: BoxFit.contain,
                            loadingBuilder: (_, child, p) => p == null
                                ? child
                                : const SizedBox(
                                    height: 200,
                                    child: Center(
                                        child: CircularProgressIndicator(
                                            color: kGreen))),
                            errorBuilder: (_, __, ___) => const Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(children: [
                                Icon(Icons.qr_code_2, size: 90, color: kMuted),
                                SizedBox(height: 6),
                                Text(
                                    'QRIS belum dipasang.\nLetakkan qris.png di\nclothify_api/qris/',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: Colors.black54, fontSize: 12)),
                              ]),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text('Scan QR Code di aplikasi pembayaran Anda',
                            textAlign: TextAlign.center),
                        const SizedBox(height: 4),
                        Text('Masukkan nominal tepat ${rupiah.format(_total)}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 12, color: Colors.black54)),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kGreenDark,
                          side: const BorderSide(color: kGreenDark, width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _checking ? null : () => _cek(),
                        icon: _checking
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.refresh),
                        label: const Text('Cek Status Pembayaran'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: const Color(0xFFEAF2FF),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Row(children: [
                        Icon(Icons.info, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                              'Setelah pembayaran dikonfirmasi admin, pesanan akan diproses.',
                              style: TextStyle(fontSize: 12)),
                        ),
                      ]),
                    ),
                  ]),
                ),
              ],
            ),
    );
  }
}
