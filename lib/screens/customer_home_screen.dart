import 'package:flutter/material.dart';
import '../api_service.dart';
import '../cart_state.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../widgets_customer.dart';
import 'produk_detail_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  final void Function(int catId, String query) onCari;
  final VoidCallback onKeranjang;
  const CustomerHomeScreen(
      {super.key, required this.onCari, required this.onKeranjang});
  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final _search = TextEditingController();
  late Future<Map<String, dynamic>> _cats;
  late Future<Map<String, dynamic>> _terlaris;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _cats = ApiService.get('kategori.php');
    _terlaris =
        ApiService.get('produk_list.php', {'sort': 'terlaris', 'limit': '8'});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(1.2, -1.0),
            radius: 1.0,
            colors: [Color(0xFF0E5C34), kBg],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: kGreen,
            onRefresh: () async => setState(_load),
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Row(children: [
                    const Spacer(),
                    GestureDetector(
                      onTap: widget.onKeranjang,
                      child: ValueListenableBuilder<int>(
                        valueListenable: cartCount,
                        builder: (_, n, __) => Badge(
                          label: Text('$n'),
                          isLabelVisible: n > 0,
                          child: const Icon(Icons.shopping_cart_outlined,
                              size: 28),
                        ),
                      ),
                    ),
                  ]),
                ),
                const Center(child: LogoMark(size: 64)),
                const Center(child: BrandText(size: 28)),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _search,
                    style: const TextStyle(color: kInk),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (v) => widget.onCari(0, v.trim()),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Cari pakaian...',
                      hintStyle: const TextStyle(color: kMuted),
                      prefixIcon: const Icon(Icons.search, color: kInk),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                // Banner
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kGreenDark, Color(0xFF0A3D24)],
                    ),
                  ),
                  child: Row(children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Koleksi\nTerbaru',
                              style: TextStyle(
                                  fontSize: 30,
                                  height: 1.1,
                                  fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          const Text('Stok terbatas, ayo buruan!',
                              style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kGreen,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20)),
                            ),
                            onPressed: () => widget.onCari(0, ''),
                            icon: const Icon(Icons.arrow_forward, size: 16),
                            label: const Text('Belanja Sekarang'),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.checkroom, size: 90, color: Colors.white24),
                  ]),
                ),
                const SizedBox(height: 16),
                // Panel putih
                Theme(
                  data: lightSheetTheme,
                  child: Material(
                    color: Colors.white,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(24)),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 420),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const Text('Kategori',
                                style: TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => widget.onCari(0, ''),
                              child: const Text('Lihat Semua >',
                                  style: TextStyle(
                                      color: kGreenDark, fontSize: 12)),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          FutureBuilder<Map<String, dynamic>>(
                            future: _cats,
                            builder: (_, snap) {
                              if (!snap.hasData) return const SizedBox(height: 80);
                              final cats = snap.data!['data'] as List;
                              return SizedBox(
                                height: 88,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: cats
                                      .map((c) => GestureDetector(
                                            onTap: () => widget.onCari(
                                                toInt(c['id']), ''),
                                            child: Container(
                                              width: 78,
                                              margin: const EdgeInsets.only(
                                                  right: 8),
                                              child: Column(children: [
                                                const CircleAvatar(
                                                  radius: 30,
                                                  backgroundColor: kField,
                                                  child: Icon(Icons.checkroom,
                                                      color: kGreenDark),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(c['nama'],
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                        fontSize: 12)),
                                              ]),
                                            ),
                                          ))
                                      .toList(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          Row(children: [
                            const Text('Produk Terlaris',
                                style: TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.bold)),
                            const Spacer(),
                            GestureDetector(
                              onTap: () => widget.onCari(0, ''),
                              child: const Text('Lihat Semua >',
                                  style: TextStyle(
                                      color: kGreenDark, fontSize: 12)),
                            ),
                          ]),
                          const SizedBox(height: 10),
                          FutureBuilder<Map<String, dynamic>>(
                            future: _terlaris,
                            builder: (_, snap) {
                              if (snap.connectionState != ConnectionState.done) {
                                return const Padding(
                                  padding: EdgeInsets.all(30),
                                  child: Center(
                                      child: CircularProgressIndicator(
                                          color: kGreen)),
                                );
                              }
                              if (!snap.hasData) {
                                return const Text('Gagal memuat produk');
                              }
                              final list = snap.data!['data'] as List;
                              if (list.isEmpty) {
                                return const Text('Belum ada produk');
                              }
                              return GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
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
                                            builder: (_) =>
                                                ProdukDetailScreen(produk: p))),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
