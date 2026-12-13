import 'dart:async';
import 'package:flutter/material.dart';
import 'api_service.dart';
import 'constants.dart';

/// Bottom sheet pencarian wilayah (kelurahan/kecamatan/kota) dari RajaOngkir.
/// Mengembalikan {'id': int, 'label': String} atau null kalau dibatalkan.
Future<Map<String, dynamic>?> pilihWilayah(BuildContext context) {
  return showModalBottomSheet<Map<String, dynamic>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const _WilayahSheet(),
  );
}

class _WilayahSheet extends StatefulWidget {
  const _WilayahSheet();
  @override
  State<_WilayahSheet> createState() => _WilayahSheetState();
}

class _WilayahSheetState extends State<_WilayahSheet> {
  final _c = TextEditingController();
  Timer? _t;
  List<dynamic> _hasil = [];
  bool _loading = false;
  String _msg = 'Ketik minimal 3 huruf nama kelurahan, kecamatan, atau kota';

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  void _onChanged(String v) {
    _t?.cancel();
    if (v.trim().length < 3) {
      setState(() {
        _hasil = [];
        _msg = 'Ketik minimal 3 huruf nama kelurahan, kecamatan, atau kota';
      });
      return;
    }
    // tunggu 500 ms setelah berhenti mengetik (hemat kuota API)
    _t = Timer(const Duration(milliseconds: 500), () => _cari(v.trim()));
  }

  Future<void> _cari(String q) async {
    setState(() => _loading = true);
    try {
      final r = await ApiService.get('ongkir_cari_alamat.php', {'q': q});
      if (!mounted) return;
      setState(() {
        if (r['success'] == true) {
          _hasil = r['data'];
          _msg = _hasil.isEmpty ? 'Wilayah tidak ditemukan' : '';
        } else {
          _hasil = [];
          _msg = r['message']?.toString() ?? 'Gagal mencari wilayah';
        }
      });
    } catch (_) {
      if (mounted) setState(() => _msg = 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Theme(
        data: lightSheetTheme,
        child: Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.75,
            child: Column(children: [
              const SizedBox(height: 14),
              const Text('Pilih Wilayah',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _c,
                  autofocus: true,
                  onChanged: _onChanged,
                  decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Contoh: Batam Kota'),
                ),
              ),
              if (_loading)
                const LinearProgressIndicator(color: kGreen, minHeight: 2),
              if (_msg.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(_msg,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.black54)),
                ),
              Expanded(
                child: ListView.separated(
                  itemCount: _hasil.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final w = _hasil[i];
                    return ListTile(
                      leading:
                          const Icon(Icons.location_on, color: kGreenDark),
                      title: Text(w['label'].toString()),
                      onTap: () => Navigator.pop(context,
                          {'id': w['id'], 'label': w['label'].toString()}),
                    );
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
