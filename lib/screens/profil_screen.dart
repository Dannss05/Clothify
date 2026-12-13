import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'ubah_profil_screen.dart';
import 'ganti_password_screen.dart';

class ProfilScreen extends StatefulWidget {
  final bool customer;
  final VoidCallback? onPesanan;
  const ProfilScreen({super.key, this.customer = false, this.onPesanan});
  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  String _nama = 'Pengguna';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _muatProfil();
  }

  void _muatProfil() {
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _nama = p.getString('nama') ?? _nama;
        _email = p.getString('email') ?? _email;
      });
    });
  }

  Future<void> _buka(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    _muatProfil();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  void _qris() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Metode Pembayaran'),
        content: const Text(
            'Pembayaran saat ini hanya melalui QRIS. Kamu bisa membayar dengan e-wallet atau m-banking apa pun yang mendukung QRIS.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('Tutup'))
        ],
      ),
    );
  }

  void _tentang() => showAboutDialog(
        context: context,
        applicationName: 'Clothify',
        applicationVersion: '1.0.0',
        children: [
          Text(widget.customer
              ? 'Belanja pakaian mudah dan cepat.'
              : 'Aplikasi manajemen stok untuk UMKM toko pakaian.')
        ],
      );

  Widget _item(IconData icon, String text, VoidCallback onTap) => Column(
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon, color: kGreenDark),
            title: Text(text),
            trailing: const Icon(Icons.chevron_right),
            onTap: onTap,
          ),
          const Divider(height: 1),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final c = widget.customer;
    return SheetScaffold(
      title: 'Profil',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 90,
              height: 90,
              padding: const EdgeInsets.all(14),
              decoration:
                  const BoxDecoration(color: kBg, shape: BoxShape.circle),
              child: Image.asset('assets/logo_mark.png'),
            ),
          ),
          const SizedBox(height: 10),
          Center(
              child: Text(_nama,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold))),
          Center(
              child:
                  Text(_email, style: const TextStyle(color: Colors.black54))),
          const SizedBox(height: 16),
          if (c) ...[
            _item(Icons.location_on, 'Alamat Saya',
                () => _buka(const UbahProfilScreen())),
            _item(Icons.receipt_long, 'Riwayat Pesanan',
                () => widget.onPesanan?.call()),
            _item(Icons.qr_code_2, 'Metode Pembayaran (QRIS)', _qris),
            _item(Icons.person, 'Ubah Profil',
                () => _buka(const UbahProfilScreen())),
          ] else
            _item(Icons.person, 'Ubah Profil',
                () => _buka(const UbahProfilScreen())),
          _item(Icons.lock, 'Ganti Password',
              () => _buka(const GantiPasswordScreen())),
          _item(Icons.help, 'Bantuan', () {
            snack(context,
                c ? 'Hubungi admin lewat halaman Lacak Pesanan' : 'Hubungi pengembang aplikasi');
          }),
          _item(Icons.info, 'Tentang CLOTHIFY', _tentang),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: kGreenDark,
                side: const BorderSide(color: kGreenDark, width: 1.5),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _logout,
              child: const Text('Logout',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
