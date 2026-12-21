import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets_customer.dart';
import 'pembayaran_berhasil_screen.dart';
import 'simulator_bank_screen.dart';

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
  String _qris = '';
  String _metode = '';
  String _bank = '';
  String _va = '';
  bool _loaded = false;
  bool _checking = false;
  bool _selesai = false;
  bool _ganti = false;
  bool _busy = false;

  static const _banks = ['BCA', 'BNI', 'BRI', 'MANDIRI', 'PERMATA'];

  @override
  void initState() {
    super.initState();
    _cek(silent: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_loaded) return;
      _tick++;
      if (_sisa > 0) setState(() => _sisa--);
      if (_tick % 5 == 0 || _sisa == 0) _cek(silent: true); // cek otomatis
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
        _qris = (r['qris'] ?? '').toString();
        _metode = (r['metode'] ?? '').toString();
        _bank = (r['bank'] ?? '').toString();
        _va = (r['va_number'] ?? '').toString();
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
            content: Text('Pembayaran belum diterima. Coba lagi beberapa saat.')));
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

  Future<void> _pilih(String metode, [String bank = '']) async {
    setState(() => _busy = true);
    try {
      final r = await ApiService.post('bayar_pilih.php',
          {'order_id': widget.orderId, 'metode': metode, 'bank': bank});
      if (!mounted) return;
      if (r['success'] == true) {
        _ganti = false;
        await _cek(silent: true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(r['message']?.toString() ?? 'Gagal')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tidak bisa terhubung ke server')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _mmss {
    final m = (_sisa ~/ 60).toString().padLeft(2, '0');
    final s = (_sisa % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  String _grup(String s) {
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && i % 4 == 0) b.write(' ');
      b.write(s[i]);
    }
    return b.toString();
  }

  // ---------- bagian UI ----------
  Widget _timerCard() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(colors: [kGreenDark, kGreen]),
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
      );

  Widget _chooser() {
    Widget tile(IconData i, String t, String sub, VoidCallback onTap) =>
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
              backgroundColor: kField, child: Icon(i, color: kGreenDark)),
          title: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(sub, style: const TextStyle(fontSize: 12)),
          trailing: const Icon(Icons.chevron_right),
          onTap: _busy ? null : onTap,
        );
    return LightCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Pesanan #$_kode', style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 4),
        Text(rupiah.format(_total),
            style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.w800, color: kGreenDark)),
        const Divider(height: 24),
        const Text('Pilih Metode Pembayaran',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        tile(Icons.qr_code_2, 'QRIS', 'Semua e-wallet & m-banking',
            () => _pilih('qris')),
        const Divider(height: 1),
        const Padding(
          padding: EdgeInsets.only(top: 12),
          child: Text('Virtual Account',
              style: TextStyle(fontWeight: FontWeight.w600)),
        ),
        ..._banks.map((b) => tile(Icons.account_balance, '$b Virtual Account',
            'Transfer lewat ATM / m-banking', () => _pilih('va', b))),
        if (_busy)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(color: kGreen),
          ),
      ]),
    );
  }

  Widget _gantiLink() => TextButton(
        onPressed: () => setState(() => _ganti = true),
        child: const Text('Ganti metode pembayaran',
            style: TextStyle(color: kGreenDark)),
      );

  Widget _cekButton() => SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: kGreenDark,
            side: const BorderSide(color: kGreenDark, width: 1.5),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
      );

  Widget _qrisCard() => LightCard(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          Text('Pesanan #$_kode', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 4),
          const Text('Total Pembayaran',
              style: TextStyle(fontWeight: FontWeight.w600)),
          Text(rupiah.format(_total),
              style: const TextStyle(
                  fontSize: 32, fontWeight: FontWeight.w800, color: kGreenDark)),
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
              if (_qris.isNotEmpty)
                Container(
                  color: Colors.white,
                  child: QrImageView(
                    data: _qris,
                    size: 240,
                    backgroundColor: Colors.white,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                )
              else
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('QRIS belum tersedia',
                      style: TextStyle(color: Colors.black54)),
                ),
              const SizedBox(height: 10),
              const Text('Scan QR Code di aplikasi pembayaran Anda',
                  textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text('Nominal otomatis terisi ${rupiah.format(_total)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
          const SizedBox(height: 14),
          _cekButton(),
          const SizedBox(height: 8),
          const Text('Setelah pembayaran dikonfirmasi admin, pesanan akan diproses.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.black54)),
          _gantiLink(),
        ]),
      );

  Widget _vaCard() {
    final cara = {
      'ATM $_bank': [
        'Masukkan kartu ATM dan PIN',
        'Pilih menu Transfer / Pembayaran → Virtual Account',
        'Masukkan nomor VA $_va',
        'Periksa nama dan nominal, lalu konfirmasi',
      ],
      'Mobile Banking $_bank': [
        'Buka aplikasi m-banking $_bank dan login',
        'Pilih menu Transfer → Virtual Account',
        'Masukkan nomor VA $_va',
        'Periksa tagihan lalu masukkan PIN',
      ],
      'Internet Banking $_bank': [
        'Login ke internet banking $_bank',
        'Pilih Pembayaran → Virtual Account',
        'Masukkan nomor VA dan konfirmasi',
      ],
    };
    return LightCard(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CircleAvatar(
              backgroundColor: kGreenDark,
              child: Text(_bank.isEmpty ? '?' : _bank[0],
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold))),
          const SizedBox(width: 10),
          Text('$_bank Virtual Account',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        const SizedBox(height: 14),
        const Text('Nomor Virtual Account',
            style: TextStyle(color: Colors.black54)),
        Row(children: [
          Expanded(
            child: Text(_grup(_va),
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1)),
          ),
          IconButton(
            icon: const Icon(Icons.copy, color: kGreenDark),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _va));
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nomor VA disalin')));
            },
          ),
        ]),
        const Divider(height: 24),
        const Text('Total Pembayaran', style: TextStyle(color: Colors.black54)),
        Text(rupiah.format(_total),
            style: const TextStyle(
                fontSize: 28, fontWeight: FontWeight.w800, color: kGreenDark)),
        Text('Pesanan #$_kode',
            style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 10),
        ...cara.entries.map((e) => ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(e.key,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              children: [
                for (var i = 0; i < e.value.length; i++)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                        radius: 11,
                        backgroundColor: kField,
                        child: Text('${i + 1}',
                            style: const TextStyle(
                                fontSize: 11, color: kInk))),
                    title: Text(e.value[i]),
                  ),
              ],
            )),
        const SizedBox(height: 10),
        _cekButton(),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: kGreen,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => SimulatorBankScreen(va: _va)));
              if (mounted) _cek(silent: true);
            },
            icon: const Icon(Icons.science),
            label: const Text('Simulasi Bayar (Demo)'),
          ),
        ),
        const SizedBox(height: 8),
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
                  'Pembayaran Virtual Account dikonfirmasi otomatis begitu bank menerima pembayaran.',
                  style: TextStyle(fontSize: 12)),
            ),
          ]),
        ),
        Center(child: _gantiLink()),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pilihMetode = _metode.isEmpty || _ganti;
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
                _timerCard(),
                const SizedBox(height: 14),
                if (pilihMetode)
                  _chooser()
                else if (_metode == 'va')
                  _vaCard()
                else
                  _qrisCard(),
              ],
            ),
    );
  }
}
