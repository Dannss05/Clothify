import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import 'tambah_produk_screen.dart';

class ProdukScreen extends StatefulWidget {
  const ProdukScreen({super.key});
  @override
  State<ProdukScreen> createState() => _ProdukScreenState();
}

class _ProdukScreenState extends State<ProdukScreen> {
  final _searchC = TextEditingController();
  List<dynamic> _cats = [];
  int _catId = 0;
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _load();
    ApiService.get('kategori.php').then((r) {
      if (mounted) setState(() => _cats = r['data']);
    });
  }

  void _load() {
    final q = <String, String>{'q': _searchC.text};
    if (_catId != 0) q['category_id'] = '$_catId';
    _future = ApiService.get('produk_list.php', q);
  }

  Future<void> _bukaForm([Map<String, dynamic>? p]) async {
    final ok = await Navigator.push(context,
        MaterialPageRoute(builder: (_) => TambahProdukScreen(produk: p)));
    if (ok == true) setState(_load);
  }

  Future<void> _hapus(Map<String, dynamic> p) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus produk?'),
        content: Text('${p['nama']} akan dihapus beserta variasinya.'),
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
    if (yes == true) {
      await ApiService.post('produk_hapus.php', {'id': toInt(p['id'])});
      if (mounted) setState(_load);
    }
  }

  void _menu(Map<String, dynamic> p) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kSurface,
      builder: (_) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.edit, color: kGreen),
            title: const Text('Edit produk'),
            onTap: () {
              Navigator.pop(context);
              _bukaForm(p);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete, color: kRed),
            title: const Text('Hapus produk'),
            onTap: () {
              Navigator.pop(context);
              _hapus(p);
            },
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Produk',
      actions: [
        IconButton(
            icon: const Icon(Icons.refresh), onPressed: () => setState(_load)),
      ],
      fab: FloatingActionButton(
        backgroundColor: kGreen,
        foregroundColor: Colors.black,
        shape: const CircleBorder(),
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add, size: 30),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchC,
              onSubmitted: (_) => setState(_load),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari produk...',
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                PillChip(
                    label: 'Semua',
                    selected: _catId == 0,
                    onTap: () => setState(() {
                          _catId = 0;
                          _load();
                        })),
                ..._cats.map((c) => PillChip(
                    label: c['nama'],
                    selected: _catId == toInt(c['id']),
                    onTap: () => setState(() {
                          _catId = toInt(c['id']);
                          _load();
                        }))),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(
                      child: CircularProgressIndicator(color: kGreen));
                }
                if (snap.hasError || snap.data == null) {
                  return const Center(child: Text('Gagal memuat produk'));
                }
                final list = snap.data!['data'] as List;
                if (list.isEmpty) {
                  return const Center(child: Text('Belum ada produk'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.78,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final p = Map<String, dynamic>.from(list[i]);
                    final stok = toInt(p['stok']);
                    final low = stok <= toInt(p['min_stok']);
                    return GestureDetector(
                      onTap: () => _menu(p),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE3EAE6)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: SizedBox(
                                width: double.infinity,
                                child: ProdukImage(
                                    gambar: p['gambar']?.toString(), radius: 12),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(p['nama'],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            Text(rupiah.format(toInt(p['harga'])),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600)),
                            Text('Stok: $stok',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: low ? kRed : Colors.black54)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
