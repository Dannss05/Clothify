import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api_service.dart';
import '../constants.dart';
import '../widgets.dart';
import 'role_router.dart';
import '../server_dialog.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userC = TextEditingController();
  final _passC = TextEditingController();
  bool _hide = true;
  bool _loading = false;

  Future<void> _login() async {
    if (_userC.text.trim().isEmpty || _passC.text.isEmpty) {
      snack(context, 'Username dan password wajib diisi');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ApiService.post('login.php', {
        'username': _userC.text.trim(),
        'password': _passC.text,
      });
      if (res['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', int.parse(res['user']['id'].toString()));
        await prefs.setString('nama', res['user']['nama_lengkap']);
        await prefs.setString('email', res['user']['email']);
        await prefs.setString('role', res['user']['role'] ?? 'customer');
        if (!mounted) return;
        Navigator.pushReplacement(
            context,
            MaterialPageRoute(
                builder: (_) => shellForRole(res['user']['role'])));
      } else {
        if (mounted) snack(context, res['message'] ?? 'Login gagal');
      }
    } catch (e) {
      if (mounted) {
        snack(context, 'Tidak bisa terhubung ke server. Cek XAMPP, WiFi, atau ketuk ikon gear untuk mengisi alamat server.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _social(IconData icon, String text) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Colors.white24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: () => snack(context, '$text belum tersedia'),
        icon: Icon(icon),
        label: Text(text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(1.2, -1.1),
            radius: 0.9,
            colors: [Color(0xFF0E5C34), kBg],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    icon: const Icon(Icons.settings, color: Colors.white54),
                    tooltip: 'Alamat server',
                    onPressed: () => tampilkanPengaturanServer(context),
                  ),
                ),
                const SizedBox(height: 16),
                const LogoMark(size: 110),
                const BrandText(size: 34),
                const SizedBox(height: 8),
                const Text('Masuk ke akun Anda',
                    style: TextStyle(color: Colors.white)),
                const SizedBox(height: 28),
                LightField(
                    controller: _userC,
                    hint: 'Username / Email',
                    icon: Icons.person_outline),
                const SizedBox(height: 14),
                LightField(
                  controller: _passC,
                  hint: 'Password',
                  icon: Icons.lock,
                  obscure: _hide,
                  onToggle: () => setState(() => _hide = !_hide),
                ),
                const SizedBox(height: 22),
                GreenButton(text: 'Login', loading: _loading, onPressed: _login),
                const SizedBox(height: 16),
                const Row(children: [
                  Expanded(child: Divider(color: Colors.white24)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('atau',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ),
                  Expanded(child: Divider(color: Colors.white24)),
                ]),
                const SizedBox(height: 16),
                _social(Icons.g_mobiledata, 'Login dengan Google'),
                const SizedBox(height: 10),
                _social(Icons.apple, 'Login dengan Apple'),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: const Text.rich(TextSpan(
                    text: 'Belum punya akun? ',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                    children: [
                      TextSpan(
                          text: 'Daftar di sini',
                          style: TextStyle(
                              color: kGreen, fontWeight: FontWeight.bold)),
                    ],
                  )),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
