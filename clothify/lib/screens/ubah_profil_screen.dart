import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';

class UbahProfilScreen extends StatefulWidget {
  const UbahProfilScreen({super.key});
  @override
  State<UbahProfilScreen> createState() => _UbahProfilScreenState();
}

class _UbahProfilScreenState extends State<UbahProfilScreen> {
  final _nama = TextEditingController();
  final _user = TextEditingController();
  final _mail = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await ApiService.get(
          'profil.php', {'user_id': '${await currentUserId()}'});
      if (r['success'] == true) {
        _nama.text = r['user']['nama_lengkap'];
        _user.text = r['user']['username'];
        _mail.text = r['user']['email'];
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _simpan() async {
    setState(() => _saving = true);
    try {
      final res = await ApiService.post('profil.php', {
        'user_id': await currentUserId(),
        'nama_lengkap': _nama.text.trim(),
        'username': _user.text.trim(),
        'email': _mail.text.trim(),
      });
      if (!mounted) return;
      snack(context, res['message'] ?? '');
      if (res['success'] == true) {
        final p = await SharedPreferences.getInstance();
        await p.setString('nama', _nama.text.trim());
        await p.setString('email', _mail.text.trim());
        if (mounted) Navigator.pop(context, true);
      }
    } catch (_) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 6),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Ubah Profil',
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kGreen))
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _label('Nama Lengkap'),
                TextField(controller: _nama),
                _label('Username'),
                TextField(controller: _user),
                _label('Email'),
                TextField(
                    controller: _mail, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 24),
                GreenButton(
                    text: 'Simpan Perubahan',
                    loading: _saving,
                    onPressed: _simpan),
              ],
            ),
    );
  }
}
