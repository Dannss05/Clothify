import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'ubah_profil_screen.dart';
import 'ganti_password_screen.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});
  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  String _nama = 'Admin Clothify';
  String _email = 'admin@clothify.id';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        _nama = p.getString('nama') ?? _nama;
        _email = p.getString('email') ?? _email;
      });
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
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

  Widget _item(IconData icon, String text, VoidCallback onTap) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: kInk),
        title: Text(text),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Profil',
      actions: [
        IconButton(icon: const Icon(Icons.settings), onPressed: () {}),
      ],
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
              child: Text(_email,
                  style: const TextStyle(color: Colors.black54))),
          const SizedBox(height: 16),
          _item(Icons.person, 'Ubah Profil', () => _buka(const UbahProfilScreen())),
          const Divider(height: 1),
          _item(Icons.lock, 'Ganti Password', () => _buka(const GantiPasswordScreen())),
          const Divider(height: 1),
          _item(Icons.info, 'Tentang Aplikasi', () => showAboutDialog(
            context: context,
            applicationName: 'Clothify',
            applicationVersion: '1.0.0',
            children: const [Text('Aplikasi manajemen stok untuk UMKM toko pakaian.')])),
          const Divider(height: 1),
          _item(Icons.help, 'Bantuan', () => snack(context, 'Hubungi admin toko untuk bantuan')),
          const SizedBox(height: 24),
          GreenButton(text: 'Logout', onPressed: _logout),
        ],
      ),
    );
  }
}
