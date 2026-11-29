import 'package:flutter/material.dart';
import '../api_service.dart';
import '../constants.dart';
import '../widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nama = TextEditingController();
  final _user = TextEditingController();
  final _mail = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _hide = true;
  bool _loading = false;

  Future<void> _daftar() async {
    if (_pass.text != _pass2.text) {
      snack(context, 'Konfirmasi password tidak sama');
      return;
    }
    setState(() => _loading = true);
    try {
      final res = await ApiService.post('register.php', {
        'nama_lengkap': _nama.text.trim(),
        'username': _user.text.trim(),
        'email': _mail.text.trim(),
        'password': _pass.text,
      });
      if (!mounted) return;
      snack(context, res['message'] ?? '');
      if (res['success'] == true) Navigator.pop(context);
    } catch (e) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const LogoMark(size: 90),
              const BrandText(size: 30),
              const SizedBox(height: 8),
              const Text('Daftar Akun Baru',
                  style: TextStyle(
                      color: kGreen, fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 24),
              LightField(
                  controller: _nama,
                  hint: 'Nama Lengkap',
                  icon: Icons.person_outline),
              const SizedBox(height: 12),
              LightField(
                  controller: _user, hint: 'Username', icon: Icons.person_outline),
              const SizedBox(height: 12),
              LightField(
                  controller: _mail, hint: 'Email', icon: Icons.email_outlined),
              const SizedBox(height: 12),
              LightField(
                controller: _pass,
                hint: 'Password',
                icon: Icons.lock,
                obscure: _hide,
                onToggle: () => setState(() => _hide = !_hide),
              ),
              const SizedBox(height: 12),
              LightField(
                controller: _pass2,
                hint: 'Konfirmasi Password',
                icon: Icons.lock,
                obscure: _hide,
              ),
              const SizedBox(height: 22),
              GreenButton(text: 'Daftar', loading: _loading, onPressed: _daftar),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Text.rich(TextSpan(
                  text: 'Sudah punya akun? ',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                  children: [
                    TextSpan(
                        text: 'Login',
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
    );
  }
}
