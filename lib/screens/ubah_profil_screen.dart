import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api_service.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../wilayah_picker.dart';

class UbahProfilScreen extends StatefulWidget {
  const UbahProfilScreen({super.key});
  @override
  State<UbahProfilScreen> createState() => _UbahProfilScreenState();
}

class _UbahProfilScreenState extends State<UbahProfilScreen> {
  final _nama = TextEditingController();
  final _user = TextEditingController();
  final _mail = TextEditingController();
  final _telp = TextEditingController();
  final _alamat = TextEditingController();
  int? _destId;
  String _destLabel = '';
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
        final u = r['user'];
        _nama.text = u['nama_lengkap'] ?? '';
        _user.text = u['username'] ?? '';
        _mail.text = u['email'] ?? '';
        _telp.text = u['telepon']?.toString() ?? '';
        _alamat.text = u['alamat']?.toString() ?? '';
        _destId = u['destination_id'] == null ? null : toInt(u['destination_id']);
        _destLabel = u['destination_label']?.toString() ?? '';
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
        'telepon': _telp.text.trim(),
        'alamat': _alamat.text.trim(),
        if (_destId != null) 'destination_id': _destId,
        if (_destId != null) 'destination_label': _destLabel,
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
                _label('No. Telepon / WhatsApp'),
                TextField(controller: _telp, keyboardType: TextInputType.phone),
                _label('Alamat Pengiriman'),
                TextField(controller: _alamat, maxLines: 3),
                _label('Wilayah (kelurahan / kecamatan / kota)'),
                InkWell(
                  onTap: () async {
                    final w = await pilihWilayah(context);
                    if (w != null) {
                      setState(() {
                        _destId = toInt(w['id']);
                        _destLabel = w['label'];
                      });
                    }
                  },
                  child: InputDecorator(
                    decoration:
                        const InputDecoration(suffixIcon: Icon(Icons.search)),
                    child: Text(
                        _destLabel.isEmpty ? 'Pilih wilayah pengiriman' : _destLabel,
                        style: TextStyle(
                            color: _destLabel.isEmpty ? Colors.black45 : null)),
                  ),
                ),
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
