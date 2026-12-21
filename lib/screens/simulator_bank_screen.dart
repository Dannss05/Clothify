import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';

/// Simulasi ATM / m-banking untuk "membayar" Virtual Account (hanya mode demo).
class SimulatorBankScreen extends StatefulWidget {
  final String va;
  const SimulatorBankScreen({super.key, this.va = ''});
  @override
  State<SimulatorBankScreen> createState() => _SimulatorBankScreenState();
}

class _SimulatorBankScreenState extends State<SimulatorBankScreen> {
  late final TextEditingController _va;
  final _pin = TextEditingController();
  Map<String, dynamic>? _tagihan;
  bool _loading = false;
  bool _paying = false;
  String _err = '';

  @override
  void initState() {
    super.initState();
    _va = TextEditingController(text: widget.va);
    if (widget.va.isNotEmpty) _cek();
  }

  Future<void> _cek() async {
    setState(() {
      _loading = true;
      _err = '';
      _tagihan = null;
    });
    try {
      final r = await ApiService.get(
          'va_cek.php', {'va': _va.text.replaceAll(RegExp(r'\D'), '')});
      if (!mounted) return;
      if (r['success'] == true) {
        setState(() => _tagihan = Map<String, dynamic>.from(r['data']));
      } else {
        setState(() => _err = r['message']?.toString() ?? 'Gagal');
      }
    } catch (_) {
      if (mounted) setState(() => _err = 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _bayar() async {
    if (_pin.text.length < 6) {
      snack(context, 'Masukkan PIN 6 digit (bebas)');
      return;
    }
    setState(() => _paying = true);
    try {
      final r = await ApiService.post(
          'va_bayar.php', {'va': _va.text.replaceAll(RegExp(r'\D'), '')});
      if (!mounted) return;
      if (r['success'] == true) {
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            icon: const Icon(Icons.check_circle, color: kGreen, size: 56),
            title: const Text('Transaksi Berhasil'),
            content: Text(
                'Pembayaran ${rupiah.format(toInt(_tagihan!['total']))} ke ${_tagihan!['merchant']} berhasil.',
                textAlign: TextAlign.center),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Selesai'))
            ],
          ),
        );
        if (mounted) Navigator.pop(context, true);
      } else {
        snack(context, r['message'] ?? 'Pembayaran gagal');
      }
    } catch (_) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Simulator Bank (Demo)',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: const Color(0xFFFFF3CD),
                borderRadius: BorderRadius.circular(12)),
            child: const Row(children: [
              Icon(Icons.science, color: Color(0xFF664D03)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                    'MODE SIMULASI: tidak ada uang sungguhan yang berpindah.',
                    style: TextStyle(color: Color(0xFF664D03), fontSize: 13)),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          const Text('Nomor Virtual Account',
              style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextField(
            controller: _va,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 12),
          GreenButton(text: 'Cek Tagihan', loading: _loading, onPressed: _cek),
          if (_err.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(_err,
                  style: const TextStyle(
                      color: kRed, fontWeight: FontWeight.bold)),
            ),
          if (_tagihan != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: kField, borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_tagihan!['merchant'],
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('Bank: ${_tagihan!['bank']}'),
                  Text('Atas nama: ${_tagihan!['nama']}'),
                  Text('Pesanan: #${_tagihan!['kode']}'),
                  const SizedBox(height: 6),
                  Text(rupiah.format(toInt(_tagihan!['total'])),
                      style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: kGreenDark)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            const Text('PIN (isi bebas 6 digit)',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            TextField(
              controller: _pin,
              obscureText: true,
              maxLength: 6,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            GreenButton(text: 'Bayar', loading: _paying, onPressed: _bayar),
          ],
        ],
      ),
    );
  }
}
