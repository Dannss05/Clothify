import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../widgets_customer.dart';
import 'produk_detail_screen.dart';

class CustomerKategoriScreen extends StatefulWidget {
  final int initialCat;
  final String initialQuery;
  const CustomerKategoriScreen(
      {super.key, this.initialCat = 0, this.initialQuery = ''});
  @override
  State<CustomerKategoriScreen> createState() => _CustomerKategoriScreenState();
}

class _CustomerKategoriScreenState extends State<CustomerKategoriScreen> {
  late final TextEditingController _search;
  late int _catId;
  List<dynamic> _cats = [];
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _catId = widget.initialCat;
    _search = TextEditingController(text: widget.initialQuery);
    _load();
    ApiService.get('kategori.php').then((r) {
      if (mounted) setState(() => _cats = r['data']);
    });
  }

  void _load() {
    final q = <String, String>{'q': _search.text.trim()};
    if (_catId != 0) q['category_id'] = '$_catId';
    _future = ApiService.get('produk_list.php', q);
  }

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Kategori',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => setState(_load),
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search), hintText: 'Cari pakaian...'),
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
                  return const Center(child: Text('Produk tidak ditemukan'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.78,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final p = Map<String, dynamic>.from(list[i]);
                    return ProdukCard(
                      p: p,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ProdukDetailScreen(produk: p))),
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
