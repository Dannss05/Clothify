import 'package:flutter/material.dart';
import '../api_service.dart';
import '../utils.dart';
import '../widgets.dart';

class GantiPasswordScreen extends StatefulWidget {
  const GantiPasswordScreen({super.key});
  @override
  State<GantiPasswordScreen> createState() => _GantiPasswordScreenState();
}

class _GantiPasswordScreenState extends State<GantiPasswordScreen> {
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _baru2 = TextEditingController();
  bool _hide = true;
  bool _saving = false;

  Future<void> _simpan() async {
    if (_baru.text.length < 6) {
      snack(context, 'Password baru minimal 6 karakter');
      return;
    }
    if (_baru.text != _baru2.text) {
      snack(context, 'Konfirmasi password tidak sama');
      return;
    }
    setState(() => _saving = true);
    try {
      final res = await ApiService.post('ganti_password.php', {
        'user_id': await currentUserId(),
        'password_lama': _lama.text,
        'password_baru': _baru.text,
      });
      if (!mounted) return;
      snack(context, res['message'] ?? '');
      if (res['success'] == true) Navigator.pop(context);
    } catch (_) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(String label, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextField(
          controller: c,
          obscureText: _hide,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
              onPressed: () => setState(() => _hide = !_hide),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Ganti Password',
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 6),
          _field('Password lama', _lama),
          _field('Password baru', _baru),
          _field('Konfirmasi password baru', _baru2),
          const SizedBox(height: 10),
          GreenButton(
              text: 'Simpan Password', loading: _saving, onPressed: _simpan),
        ],
      ),
    );
  }
}
