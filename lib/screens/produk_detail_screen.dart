import 'package:flutter/material.dart';
import '../api_service.dart';
import '../cart_state.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import 'keranjang_screen.dart';

class ProdukDetailScreen extends StatefulWidget {
  final Map<String, dynamic> produk;
  const ProdukDetailScreen({super.key, required this.produk});
  @override
  State<ProdukDetailScreen> createState() => _ProdukDetailScreenState();
}

class _ProdukDetailScreenState extends State<ProdukDetailScreen> {
  late final List<Map<String, dynamic>> _vars;
  String? _ukuran;
  String? _warna;
  int _qty = 1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _vars = (widget.produk['variasi'] as List)
        .map((v) => Map<String, dynamic>.from(v))
        .toList();
    if (_vars.isNotEmpty) {
      final pilih =
          _vars.firstWhere((v) => toInt(v['stok']) > 0, orElse: () => _vars.first);
      _ukuran = pilih['ukuran'];
      _warna = pilih['warna'];
    }
  }

  List<String> get _ukuranList =>
      _vars.map((v) => v['ukuran'] as String).toSet().toList();

  List<Map<String, dynamic>> get _warnaList =>
      _vars.where((v) => v['ukuran'] == _ukuran).toList();

  Map<String, dynamic>? get _varian {
    for (final v in _vars) {
      if (v['ukuran'] == _ukuran && v['warna'] == _warna) return v;
    }
    return null;
  }

  int get _stok => _varian == null ? 0 : toInt(_varian!['stok']);

  void _pilihUkuran(String u) {
    setState(() {
      _ukuran = u;
      final opsi = _warnaList;
      final cocok = opsi.where((v) => v['warna'] == _warna);
      if (cocok.isEmpty && opsi.isNotEmpty) _warna = opsi.first['warna'];
      _qty = 1;
    });
  }

  Future<bool> _tambah() async {
    if (_varian == null || _stok <= 0) {
      snack(context, 'Stok variasi ini habis');
      return false;
    }
    setState(() => _busy = true);
    try {
      final res = await ApiService.post('keranjang.php', {
        'aksi': 'tambah',
        'user_id': await currentUserId(),
        'variant_id': toInt(_varian!['id']),
        'jumlah': _qty,
      });
      await refreshCartCount();
      if (!mounted) return false;
      if (res['success'] != true) {
        snack(context, res['message'] ?? 'Gagal');
        return false;
      }
      return true;
    } catch (_) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.produk;
    final top = MediaQuery.of(context).padding.top;
    return Scaffold(
      backgroundColor: kBg,
      body: Column(
        children: [
          SizedBox(
            height: 300 + top * 0.3,
            child: Stack(children: [
              Positioned.fill(
                  child: ProdukImage(gambar: p['gambar']?.toString(), radius: 0)),
              Positioned(
                top: top + 8,
                left: 12,
                child: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: kInk),
                      onPressed: () => Navigator.pop(context)),
                ),
              ),
            ]),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: Theme(
                data: lightSheetTheme,
                child: Material(
                  color: Colors.white,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(p['nama'],
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(rupiah.format(toInt(p['harga'])),
                          style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: kGreenDark)),
                      const SizedBox(height: 8),
                      Text((p['deskripsi'] ?? '').toString(),
                          style: const TextStyle(color: Colors.black54)),
                      const SizedBox(height: 18),
                      if (_vars.isEmpty)
                        const Text('Produk ini belum memiliki variasi.',
                            style: TextStyle(color: kRed))
                      else ...[
                        const Text('Pilih Ukuran',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          children: _ukuranList
                              .map((u) => PillChip(
                                  label: u,
                                  selected: _ukuran == u,
                                  onTap: () => _pilihUkuran(u)))
                              .toList(),
                        ),
                        const SizedBox(height: 16),
                        const Text('Pilih Warna',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Row(
                          children: _warnaList.map((v) {
                            final on = v['warna'] == _warna;
                            final habis = toInt(v['stok']) <= 0;
                            return GestureDetector(
                              onTap: () => setState(() {
                                _warna = v['warna'];
                                _qty = 1;
                              }),
                              child: Opacity(
                                opacity: habis ? 0.35 : 1,
                                child: Tooltip(
                                  message: v['warna'],
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    margin: const EdgeInsets.only(right: 14),
                                    decoration: BoxDecoration(
                                      color: kWarna[v['warna']] ?? Colors.grey,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: on ? kGreen : Colors.black26,
                                          width: on ? 3 : 1),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 14),
                        Row(children: [
                          Icon(_stok > 0 ? Icons.check_circle : Icons.cancel,
                              size: 18, color: _stok > 0 ? kGreenDark : kRed),
                          const SizedBox(width: 6),
                          Text(
                              _stok > 0
                                  ? 'Stok Tersedia: $_stok pcs'
                                  : 'Stok habis',
                              style: TextStyle(
                                  color: _stok > 0 ? kGreenDark : kRed)),
                          const Spacer(),
                          IconButton.filledTonal(
                              onPressed: _qty > 1
                                  ? () => setState(() => _qty--)
                                  : null,
                              icon: const Icon(Icons.remove)),
                          SizedBox(
                              width: 36,
                              child: Center(
                                  child: Text('$_qty',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16)))),
                          IconButton.filledTonal(
                              onPressed: _qty < _stok
                                  ? () => setState(() => _qty++)
                                  : null,
                              icon: const Icon(Icons.add)),
                        ]),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Theme(
        data: lightSheetTheme,
        child: Material(
          color: Colors.white,
          elevation: 8,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kGreenDark,
                        side: const BorderSide(color: kGreenDark),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25)),
                      ),
                      onPressed: _busy
                          ? null
                          : () async {
                              if (await _tambah() && mounted) {
                                snack(context, 'Ditambahkan ke keranjang');
                              }
                            },
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: const Text('Keranjang'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kGreen,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25)),
                        textStyle: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      onPressed: _busy
                          ? null
                          : () async {
                              if (await _tambah() && mounted) {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const KeranjangScreen()));
                              }
                            },
                      child: const Text('Beli Sekarang'),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
