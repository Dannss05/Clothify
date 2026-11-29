import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import 'riwayat_screen.dart';
import 'stok_menipis_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> _future;
  String _nama = 'Admin';

  @override
  void initState() {
    super.initState();
    _future = ApiService.get('dashboard.php');
    SharedPreferences.getInstance().then((p) {
      final n = p.getString('nama');
      if (n != null && mounted) setState(() => _nama = n.split(' ').first);
    });
  }

  Widget _stat(IconData icon, String label, int value, {VoidCallback? onTap}) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 30),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
              Text('$value',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _future,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(
                  child: CircularProgressIndicator(color: kGreen));
            }
            if (snap.hasError || snap.data == null) {
              return const Center(child: Text('Gagal memuat dashboard'));
            }
            final d = snap.data!;
            final terbaru = d['terbaru'] as List;
            return RefreshIndicator(
              color: kGreen,
              onRefresh: () async =>
                  setState(() => _future = ApiService.get('dashboard.php')),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      const Icon(Icons.menu, size: 28),
                      const Spacer(),
                      Stack(children: [
                        const Icon(Icons.notifications_none, size: 28),
                        Positioned(
                          right: 2,
                          top: 2,
                          child: Container(
                              width: 9,
                              height: 9,
                              decoration: const BoxDecoration(
                                  color: kRed, shape: BoxShape.circle)),
                        ),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Halo, $_nama!',
                      style: const TextStyle(
                          fontSize: 26, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  const Text('Selamat datang di Clothify 👋',
                      style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 18),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [kGreenDark, kGreen],
                      ),
                    ),
                    child: Column(
                      children: [
                        IntrinsicHeight(
                          child: Row(children: [
                            _stat(Icons.checkroom, 'Total Produk',
                                toInt(d['total_produk'])),
                            const VerticalDivider(
                                color: Colors.white30, width: 1),
                            _stat(Icons.inventory_2, 'Total Stok',
                                toInt(d['total_stok'])),
                          ]),
                        ),
                        const Divider(color: Colors.white30, height: 1),
                        IntrinsicHeight(
                          child: Row(children: [
                            _stat(Icons.warning_amber_rounded, 'Stok Menipis',
                                toInt(d['stok_menipis']),
                                onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            const StokMenipisScreen()))),
                            const VerticalDivider(
                                color: Colors.white30, width: 1),
                            _stat(Icons.trending_up, 'Stok Masuk Hari Ini',
                                toInt(d['masuk_hari_ini'])),
                          ]),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Text('Transaksi Terbaru',
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RiwayatScreen())),
                        child: const Text('Lihat Semua >',
                            style: TextStyle(color: kGreen, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (terbaru.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                          child: Text('Belum ada transaksi',
                              style: TextStyle(color: kMuted))),
                    ),
                  ...terbaru.map((t) {
                    final masuk = t['tipe'] == 'masuk';
                    final c = masuk ? kGreen : kRed;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: c,
                        child: Icon(
                            masuk ? Icons.arrow_upward : Icons.arrow_downward,
                            color: Colors.white),
                      ),
                      title: Text(masuk ? 'Stok Masuk' : 'Stok Keluar',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                          '${tgl(t['tanggal'])} • ${t['jumlah']} pcs  (${t['nama']})',
                          style: const TextStyle(color: kMuted, fontSize: 12)),
                      trailing: Text('${masuk ? '+' : '-'}${t['jumlah']}',
                          style: TextStyle(
                              color: c,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
