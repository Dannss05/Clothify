import 'package:flutter/material.dart';
import '../constants.dart';
import 'dashboard_screen.dart';
import 'produk_screen.dart';
import 'admin_pesanan_screen.dart';
import 'transaksi_stok_screen.dart';
import 'riwayat_screen.dart';
import 'profil_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  Widget _page() {
    switch (_index) {
      case 1:
        return const ProdukScreen();
      case 2:
        return const AdminPesananScreen();
      case 3:
        return const TransaksiStokScreen();
      case 4:
        return const RiwayatScreen();
      case 5:
        return const ProfilScreen();
      default:
        return const DashboardScreen();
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
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: kSurface,
          selectedItemColor: kGreen,
          unselectedItemColor: kMuted,
          selectedFontSize: 10.5,
          unselectedFontSize: 10.5,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2_rounded), label: 'Produk'),
            BottomNavigationBarItem(
                icon: Icon(Icons.receipt_long_rounded), label: 'Pesanan'),
            BottomNavigationBarItem(
                icon: Icon(Icons.swap_vert_rounded), label: 'Stok'),
            BottomNavigationBarItem(
                icon: Icon(Icons.history_rounded), label: 'Riwayat'),
            BottomNavigationBarItem(
                icon: Icon(Icons.person_rounded), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}
