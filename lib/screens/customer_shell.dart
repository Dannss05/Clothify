import 'package:flutter/material.dart';
import '../cart_state.dart';
import '../constants.dart';
import 'customer_home_screen.dart';
import 'customer_kategori_screen.dart';
import 'keranjang_screen.dart';
import 'pesanan_screen.dart';
import 'profil_screen.dart';

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});
  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _index = 0;
  int _katId = 0;
  String _query = '';

  @override
  void initState() {
    super.initState();
    refreshCartCount();
  }

  void _goKategori(int id, String q) => setState(() {
        _katId = id;
        _query = q;
        _index = 1;
      });

  Widget _page() {
    switch (_index) {
      case 1:
        return CustomerKategoriScreen(
            key: ValueKey('$_katId|$_query'),
            initialCat: _katId,
            initialQuery: _query);
      case 2:
        return const KeranjangScreen();
      case 3:
        return const PesananScreen();
      case 4:
        return ProfilScreen(
            customer: true, onPesanan: () => setState(() => _index = 3));
      default:
        return CustomerHomeScreen(
            onCari: _goKategori, onKeranjang: () => setState(() => _index = 2));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _page(),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Colors.white10)),
        ),
        child: ValueListenableBuilder<int>(
          valueListenable: cartCount,
          builder: (_, n, __) => BottomNavigationBar(
            currentIndex: _index,
            onTap: (i) {
              setState(() => _index = i);
              refreshCartCount();
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: kSurface,
            selectedItemColor: kGreen,
            unselectedItemColor: kMuted,
            selectedFontSize: 11,
            unselectedFontSize: 11,
            items: [
              const BottomNavigationBarItem(
                  icon: Icon(Icons.home_rounded), label: 'Beranda'),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_rounded), label: 'Kategori'),
              BottomNavigationBarItem(
                  icon: Badge(
                      label: Text('$n'),
                      isLabelVisible: n > 0,
                      child: const Icon(Icons.shopping_cart_rounded)),
                  label: 'Keranjang'),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.receipt_long_rounded), label: 'Pesanan'),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.person_rounded), label: 'Profil'),
            ],
          ),
        ),
      ),
    );
  }
}
