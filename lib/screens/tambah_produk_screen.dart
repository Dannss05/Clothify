import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';

class _Var {
  final int? id;
  final String ukuran;
  final String warna;
  final TextEditingController stok;
  _Var(this.id, this.ukuran, this.warna, String s)
      : stok = TextEditingController(text: s);
}

const _warnaMap = <String, Color>{
  'Hitam': Colors.black,
  'Putih': Colors.white,
  'Abu-abu': Colors.grey,
  'Biru': Colors.blue,
  'Merah': Colors.deepOrange,
};

class TambahProdukScreen extends StatefulWidget {
  final Map<String, dynamic>? produk; // null = tambah, isi = edit
  const TambahProdukScreen({super.key, this.produk});
  @override
  State<TambahProdukScreen> createState() => _TambahProdukScreenState();
}

class _TambahProdukScreenState extends State<TambahProdukScreen> {
  final _nama = TextEditingController();
  final _harga = TextEditingController();
  final _desk = TextEditingController();
  final _min = TextEditingController(text: '5');
  final _berat = TextEditingController(text: '250');
  final _stokBaru = TextEditingController(text: '10');
  List<dynamic> _cats = [];
  int? _catId;
  final List<_Var> _vars = [];
  final Set<String> _sizes = {'M'};
  final Set<String> _colors = {'Hitam'};
  bool _saving = false;
  XFile? _foto;
  Uint8List? _fotoBytes;
  String? _gambarLama;

  bool get _edit => widget.produk != null;

  @override
  void initState() {
    super.initState();
    ApiService.get('kategori.php').then((r) {
      if (!mounted) return;
      setState(() {
        _cats = r['data'];
        if (_catId != null && !_cats.any((c) => toInt(c['id']) == _catId)) {
          _catId = null;
        }
      });
    });
    final p = widget.produk;
    if (p != null) {
      _nama.text = p['nama'];
      _harga.text = toInt(p['harga']).toString();
      _desk.text = p['deskripsi'] ?? '';
      _min.text = toInt(p['min_stok']).toString();
      _berat.text = (toInt(p['berat']) > 0 ? toInt(p['berat']) : 250).toString();
      _catId = p['category_id'] == null ? null : toInt(p['category_id']);
      _gambarLama = p['gambar']?.toString();
      for (final v in (p['variasi'] as List)) {
        _vars.add(_Var(toInt(v['id']), v['ukuran'], v['warna'],
            toInt(v['stok']).toString()));
      }
    }
  }

  void _tambahVariasi() {
    var n = 0;
    for (final s in _sizes) {
      for (final w in _colors) {
        if (_vars.any((v) => v.ukuran == s && v.warna == w)) continue;
        _vars.add(_Var(null, s, w, _stokBaru.text));
        n++;
      }
    }
    setState(() {});
    if (n == 0) snack(context, 'Variasi tersebut sudah ada');
  }

  Future<void> _pilihFoto() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1200, imageQuality: 85);
    if (x == null) return;
    final b = await x.readAsBytes();
    setState(() {
      _foto = x;
      _fotoBytes = b;
    });
  }

  Future<void> _hapusVar(_Var v) async {
    if (v.id == null) {
      setState(() => _vars.remove(v));
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus variasi?'),
        content: Text('${v.ukuran} • ${v.warna} akan dihapus permanen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus', style: TextStyle(color: kRed))),
        ],
      ),
    );
    if (yes != true) return;
    final res = await ApiService.post('variasi_hapus.php', {'id': v.id});
    if (!mounted) return;
    if (res['success'] == true) setState(() => _vars.remove(v));
    snack(context, res['message'] ?? '');
  }

  Future<void> _simpan() async {
    if (_nama.text.trim().isEmpty) {
      snack(context, 'Nama produk wajib diisi');
      return;
    }
    if (_vars.isEmpty) {
      snack(context, 'Tambahkan minimal satu variasi (ukuran & warna)');
      return;
    }
    setState(() => _saving = true);
    try {
      String? namaFile = _gambarLama;
      if (_foto != null) {
        namaFile = await ApiService.uploadImage(_foto!);
        if (namaFile == null) {
          if (mounted) {
            snack(context, 'Upload foto gagal (maks 2 MB, JPG/PNG/WEBP)');
          }
          return;
        }
      }
      final res = await ApiService.post('produk_simpan.php', {
        'id': _edit ? toInt(widget.produk!['id']) : null,
        'gambar': namaFile ?? '',
        'nama': _nama.text.trim(),
        'category_id': _catId ?? 0,
        'harga': toInt(_harga.text),
        'deskripsi': _desk.text.trim(),
        'min_stok': toInt(_min.text),
        'berat': toInt(_berat.text),
        'variasi': _vars
            .map((v) => {
                  'id': v.id,
                  'ukuran': v.ukuran,
                  'warna': v.warna,
                  'stok': toInt(v.stok.text),
                })
            .toList(),
      });
      if (!mounted) return;
      if (res['success'] == true) {
        Navigator.pop(context, true);
      } else {
        snack(context, res['message'] ?? 'Gagal menyimpan');
      }
    } catch (e) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: _edit ? 'Edit Produk' : 'Tambah Produk',
      actions: [
        IconButton(icon: const Icon(Icons.save), onPressed: _saving ? null : _simpan),
      ],
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(children: [
              SizedBox(
                width: 150,
                height: 130,
                child: _fotoBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.memory(_fotoBytes!, fit: BoxFit.cover))
                    : ProdukImage(gambar: _gambarLama, radius: 18),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                    foregroundColor: kGreenDark,
                    side: const BorderSide(color: kGreenDark)),
                onPressed: _pilihFoto,
                child: const Text('Ubah Foto'),
              ),
            ]),
          ),
          _label('Nama Produk'),
          TextField(controller: _nama),
          _label('Kategori'),
          DropdownButtonFormField<int>(
            value: _catId,
            hint: const Text('Pilih kategori'),
            items: _cats
                .map((c) => DropdownMenuItem<int>(
                    value: toInt(c['id']), child: Text(c['nama'])))
                .toList(),
            onChanged: (v) => setState(() => _catId = v),
          ),
          _label('Harga'),
          TextField(
            controller: _harga,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(prefixText: 'Rp '),
          ),
          _label('Deskripsi'),
          TextField(controller: _desk, maxLines: 2),
          _label('Batas Stok Minimum (peringatan menipis)'),
          TextField(
            controller: _min,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          _label('Berat per item (gram) - untuk hitung ongkir'),
          TextField(
            controller: _berat,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          _label('Variasi'),
          Row(
            children: ['S', 'M', 'L', 'XL'].map((s) {
              final on = _sizes.contains(s);
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() {
                    on ? _sizes.remove(s) : _sizes.add(s);
                  }),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: on ? kGreen : kField,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(s,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: on ? Colors.black : kInk)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(
            children: _warnaMap.entries.map((e) {
              final on = _colors.contains(e.key);
              return GestureDetector(
                onTap: () => setState(() {
                  on ? _colors.remove(e.key) : _colors.add(e.key);
                }),
                child: Tooltip(
                  message: e.key,
                  child: Container(
                    width: 30,
                    height: 30,
                    margin: const EdgeInsets.only(right: 14),
                    decoration: BoxDecoration(
                      color: e.value,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: on ? kGreen : Colors.black26,
                          width: on ? 3 : 1),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _stokBaru,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Stok awal per variasi'),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  foregroundColor: kGreenDark,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 16)),
              onPressed: _tambahVariasi,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            ),
          ]),
          const SizedBox(height: 10),
          ..._vars.map((v) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFE3EAE6)),
                    borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  CircleAvatar(
                      radius: 9,
                      backgroundColor: _warnaMap[v.warna] ?? Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text('${v.ukuran} • ${v.warna}',
                          style: const TextStyle(fontWeight: FontWeight.w600))),
                  SizedBox(
                    width: 70,
                    child: TextField(
                      controller: v.stok,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(
                          isDense: true, labelText: 'Stok'),
                    ),
                  ),
                  IconButton(
                      icon: const Icon(Icons.delete_outline, color: kRed),
                      onPressed: () => _hapusVar(v)),
                ]),
              )),
          const SizedBox(height: 16),
          GreenButton(
              text: 'Simpan Produk', loading: _saving, onPressed: _simpan),
        ],
      ),
    );
  }
}
