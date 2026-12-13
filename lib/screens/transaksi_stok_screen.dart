import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';

class TransaksiStokScreen extends StatefulWidget {
  const TransaksiStokScreen({super.key});
  @override
  State<TransaksiStokScreen> createState() => _TransaksiStokScreenState();
}

class _TransaksiStokScreenState extends State<TransaksiStokScreen> {
  List<dynamic> _produk = [];
  Map<String, dynamic>? _p;
  int? _vid;
  String _tipe = 'masuk';
  final _jml = TextEditingController(text: '1');
  final _ket = TextEditingController();
  DateTime _tgl = DateTime.now();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await ApiService.get('produk_list.php');
      _produk = r['data'];
      if (_produk.isNotEmpty) {
        final keep = _p == null
            ? null
            : _produk.cast<Map<String, dynamic>>().where(
                (x) => toInt(x['id']) == toInt(_p!['id']));
        _pick(keep != null && keep.isNotEmpty
            ? keep.first
            : Map<String, dynamic>.from(_produk.first));
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  void _pick(Map<String, dynamic> p) {
    _p = p;
    final vs = p['variasi'] as List;
    _vid = vs.isEmpty ? null : toInt(vs.first['id']);
  }

  int get _tersedia {
    if (_p == null) return 0;
    final vs = _p!['variasi'] as List;
    for (final v in vs) {
      if (toInt(v['id']) == _vid) return toInt(v['stok']);
    }
    return toInt(_p!['stok']);
  }

  void _step(int d) {
    final n = (int.tryParse(_jml.text) ?? 0) + d;
    _jml.text = (n < 1 ? 1 : n).toString();
  }

  Future<void> _simpan() async {
    final j = int.tryParse(_jml.text) ?? 0;
    if (_p == null || _vid == null) {
      snack(context, 'Pilih produk yang punya variasi');
      return;
    }
    if (j <= 0) {
      snack(context, 'Jumlah harus lebih dari 0');
      return;
    }
    setState(() => _saving = true);
    try {
      final res = await ApiService.post('stok_transaksi.php', {
        'product_id': toInt(_p!['id']),
        'variant_id': _vid,
        'tipe': _tipe,
        'jumlah': j,
        'keterangan': _ket.text.trim(),
        'tanggal': DateFormat('yyyy-MM-dd').format(_tgl),
        'user_id': await currentUserId(),
      });
      if (!mounted) return;
      snack(context, res['message'] ?? '');
      if (res['success'] == true) {
        _jml.text = '1';
        _ket.clear();
        setState(() => _loading = true);
        await _load();
      }
    } catch (e) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _tab(String tipe, String label) {
    final on = _tipe == tipe;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tipe = tipe),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: on ? (tipe == 'masuk' ? kGreen : kRed) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: on
                      ? (tipe == 'masuk' ? Colors.black : Colors.white)
                      : kInk)),
        ),
      ),
    );
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Transaksi Stok',
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kGreen))
          : _produk.isEmpty
              ? const Center(child: Text('Tambahkan produk terlebih dahulu'))
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                          color: kField, borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        _tab('masuk', 'Stok Masuk'),
                        _tab('keluar', 'Stok Keluar'),
                      ]),
                    ),
                    _label('Pilih Produk'),
                    DropdownButtonFormField<int>(
                      value: toInt(_p!['id']),
                      items: _produk
                          .map((x) => DropdownMenuItem<int>(
                              value: toInt(x['id']), child: Text(x['nama'])))
                          .toList(),
                      onChanged: (id) => setState(() => _pick(
                          Map<String, dynamic>.from(_produk.firstWhere(
                              (x) => toInt(x['id']) == id)))),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: kField, borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        ProdukImage(
                            gambar: _p!['gambar']?.toString(),
                            size: 54,
                            radius: 10),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_p!['nama'],
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold, fontSize: 16)),
                              Text('Stok Tersedia: $_tersedia',
                                  style: const TextStyle(color: Colors.black54)),
                            ],
                          ),
                        ),
                      ]),
                    ),
                    _label('Variasi'),
                    DropdownButtonFormField<int>(
                      value: _vid,
                      hint: const Text('Produk belum punya variasi'),
                      items: (_p!['variasi'] as List)
                          .map((v) => DropdownMenuItem<int>(
                              value: toInt(v['id']),
                              child: Text(
                                  '${v['ukuran']} • ${v['warna']} (stok ${v['stok']})')))
                          .toList(),
                      onChanged: (v) => setState(() => _vid = v),
                    ),
                    _label('Jumlah'),
                    Row(children: [
                      IconButton.filledTonal(
                          onPressed: () => setState(() => _step(-1)),
                          icon: const Icon(Icons.remove)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _jml,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                          onPressed: () => setState(() => _step(1)),
                          icon: const Icon(Icons.add)),
                    ]),
                    _label('Keterangan'),
                    TextField(
                      controller: _ket,
                      decoration: InputDecoration(
                          hintText: _tipe == 'masuk'
                              ? 'Contoh: Pembelian dari supplier'
                              : 'Contoh: Penjualan toko'),
                    ),
                    _label('Tanggal'),
                    InkWell(
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: _tgl,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (d != null) setState(() => _tgl = d);
                      },
                      child: InputDecorator(
                        decoration: const InputDecoration(
                            suffixIcon: Icon(Icons.calendar_today)),
                        child: Text(DateFormat('dd/MM/yyyy').format(_tgl)),
                      ),
                    ),
                    const SizedBox(height: 22),
                    GreenButton(
                        text: 'Simpan Transaksi',
                        loading: _saving,
                        onPressed: _simpan),
                  ],
                ),
    );
  }
}
