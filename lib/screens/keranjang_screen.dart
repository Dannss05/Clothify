import 'package:flutter/material.dart';
import '../api_service.dart';
import '../cart_state.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../wilayah_picker.dart';
import 'pembayaran_screen.dart';

class KeranjangScreen extends StatefulWidget {
  const KeranjangScreen({super.key});
  @override
  State<KeranjangScreen> createState() => _KeranjangScreenState();
}

class _KeranjangScreenState extends State<KeranjangScreen> {
  List<Map<String, dynamic>> _items = [];
  Map<String, dynamic>? _pilih; // opsi pengiriman terpilih
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final r = await ApiService.get(
          'keranjang.php', {'user_id': '${await currentUserId()}'});
      _items =
          (r['data'] as List).map((e) => Map<String, dynamic>.from(e)).toList();
      cartCount.value = _items.length;
    } catch (_) {}
    _pilih = null; // isi keranjang berubah -> ongkir harus dihitung ulang
    if (mounted) setState(() => _loading = false);
  }

  int get _subtotal =>
      _items.fold(0, (s, i) => s + toInt(i['harga']) * toInt(i['jumlah']));
  int get _ongkir => _pilih == null ? 0 : toInt(_pilih!['biaya']);

  Future<void> _ubah(Map<String, dynamic> it, int jumlah) async {
    if (jumlah < 1) return;
    final res = await ApiService.post('keranjang.php',
        {'aksi': 'ubah', 'id': toInt(it['id']), 'jumlah': jumlah});
    if (res['success'] != true && mounted) snack(context, res['message'] ?? '');
    await _load();
  }

  Future<void> _hapus(Map<String, dynamic> it) async {
    await ApiService.post(
        'keranjang.php', {'aksi': 'hapus', 'id': toInt(it['id'])});
    await _load();
  }

  Future<void> _kosongkan() async {
    if (_items.isEmpty) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kosongkan keranjang?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Kosongkan', style: TextStyle(color: kRed))),
        ],
      ),
    );
    if (yes == true) {
      await ApiService.post('keranjang.php',
          {'aksi': 'kosong', 'user_id': await currentUserId()});
      await _load();
    }
  }

  // Dialog alamat: wilayah (untuk hitung ongkir), jalan, telepon
  Future<bool> _dialogAlamat(int uid, Map<String, dynamic> u) async {
    final a = TextEditingController(text: (u['alamat'] ?? '').toString());
    final t = TextEditingController(text: (u['telepon'] ?? '').toString());
    int? destId = u['destination_id'] == null ? null : toInt(u['destination_id']);
    String destLabel = (u['destination_label'] ?? '').toString();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Alamat Pengiriman'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              InkWell(
                onTap: () async {
                  final w = await pilihWilayah(ctx);
                  if (w != null) {
                    setD(() {
                      destId = toInt(w['id']);
                      destLabel = w['label'];
                    });
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                      labelText: 'Wilayah (kelurahan / kecamatan / kota)',
                      suffixIcon: Icon(Icons.search)),
                  child: Text(destLabel.isEmpty ? 'Ketuk untuk memilih' : destLabel,
                      maxLines: 3),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                  controller: a,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Jalan, no. rumah, RT/RW')),
              TextField(
                  controller: t,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'No. telepon / WA')),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Batal')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Simpan')),
          ],
        ),
      ),
    );
    if (ok != true) return false;
    if (destId == null || a.text.trim().isEmpty || t.text.trim().isEmpty) {
      if (mounted) snack(context, 'Wilayah, alamat, dan telepon wajib diisi');
      return false;
    }
    final res = await ApiService.post('alamat_simpan.php', {
      'user_id': uid,
      'alamat': a.text.trim(),
      'telepon': t.text.trim(),
      'destination_id': destId,
      'destination_label': destLabel,
    });
    if (res['success'] != true) {
      if (mounted) snack(context, res['message'] ?? 'Gagal menyimpan alamat');
      return false;
    }
    return true;
  }

  /// Pastikan alamat + wilayah + telepon sudah lengkap
  Future<bool> _pastikanAlamat(int uid) async {
    final pr = await ApiService.get('profil.php', {'user_id': '$uid'});
    final u = Map<String, dynamic>.from(pr['user']);
    final lengkap = (u['alamat'] ?? '').toString().isNotEmpty &&
        (u['telepon'] ?? '').toString().isNotEmpty &&
        u['destination_id'] != null;
    if (lengkap) return true;
    return _dialogAlamat(uid, u);
  }

  Future<void> _pilihKurir() async {
    if (_items.isEmpty) return;
    setState(() => _busy = true);
    try {
      final uid = await currentUserId();
      if (!await _pastikanAlamat(uid)) return;
      final res =
          await ApiService.get('ongkir_hitung.php', {'user_id': '$uid'});
      if (!mounted) return;
      if (res['success'] != true) {
        snack(context, res['message'] ?? 'Gagal menghitung ongkir');
        return;
      }
      final opsi = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
      final pilih = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        backgroundColor: Colors.white,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (_) => Theme(
          data: lightSheetTheme,
          child: Material(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: SafeArea(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Pilih Pengiriman (${res['berat']} gram)',
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: opsi
                        .map((o) => ListTile(
                              leading: const Icon(Icons.local_shipping,
                                  color: kGreenDark),
                              title: Text('${o['nama']} - ${o['layanan']}'),
                              subtitle: Text(
                                  (o['etd'] ?? '').toString().isEmpty
                                      ? o['deskripsi'].toString()
                                      : 'Estimasi ${o['etd']}'),
                              trailing: Text(rupiah.format(toInt(o['biaya'])),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              onTap: () => Navigator.pop(context, o),
                            ))
                        .toList(),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
      if (pilih != null) setState(() => _pilih = pilih);
    } catch (_) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _checkout() async {
    if (_items.isEmpty) return;
    if (_pilih == null) {
      snack(context, 'Pilih pengiriman terlebih dahulu');
      return;
    }
    setState(() => _busy = true);
    try {
      final uid = await currentUserId();
      final res = await ApiService.post('checkout.php', {
        'user_id': uid,
        'kurir': _pilih!['kurir'],
        'layanan': _pilih!['layanan'],
      });
      if (!mounted) return;
      if (res['success'] != true) {
        snack(context, res['message'] ?? 'Checkout gagal');
        await _load();
        return;
      }
      await refreshCartCount();
      await Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => PembayaranScreen(orderId: toInt(res['order_id']))));
      if (mounted) await _load();
    } catch (_) {
      if (mounted) snack(context, 'Tidak bisa terhubung ke server');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _row(String l, String r, {bool bold = false, Color? c}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(l,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          const Spacer(),
          Text(r,
              style: TextStyle(
                  color: c,
                  fontSize: bold ? 18 : 14,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Keranjang',
      actions: [
        IconButton(icon: const Icon(Icons.delete_outline), onPressed: _kosongkan),
      ],
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kGreen))
          : _items.isEmpty
              ? const Center(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.shopping_cart_outlined, size: 64, color: kMuted),
                    SizedBox(height: 8),
                    Text('Keranjang masih kosong'),
                  ]),
                )
              : Column(children: [
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _items.length,
                      itemBuilder: (_, i) {
                        final it = _items[i];
                        final jml = toInt(it['jumlah']);
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFE3EAE6)),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(children: [
                            ProdukImage(
                                gambar: it['gambar']?.toString(),
                                size: 78,
                                radius: 12),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(it['nama'],
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold)),
                                  Text('${it['warna']} - ${it['ukuran']}',
                                      style: const TextStyle(
                                          color: Colors.black54, fontSize: 12)),
                                  Text(rupiah.format(toInt(it['harga'])),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: kGreenDark)),
                                  Row(children: [
                                    IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _ubah(it, jml - 1),
                                        icon: const Icon(
                                            Icons.remove_circle_outline)),
                                    Text('$jml',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _ubah(it, jml + 1),
                                        icon: const Icon(
                                            Icons.add_circle_outline)),
                                  ]),
                                ],
                              ),
                            ),
                            IconButton(
                                onPressed: () => _hapus(it),
                                icon: const Icon(Icons.delete_outline,
                                    color: kRed)),
                          ]),
                        );
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(color: Colors.black12, blurRadius: 8)
                      ],
                    ),
                    child: Column(children: [
                      InkWell(
                        onTap: _busy ? null : _pilihKurir,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: kField,
                              borderRadius: BorderRadius.circular(12)),
                          child: Row(children: [
                            const Icon(Icons.local_shipping, color: kGreenDark),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _pilih == null
                                    ? 'Pilih pengiriman'
                                    : '${_pilih!['nama']} - ${_pilih!['layanan']}'
                                        '${(_pilih!['etd'] ?? '').toString().isEmpty ? '' : '  (${_pilih!['etd']})'}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: _pilih == null
                                        ? Colors.black54
                                        : kInk),
                              ),
                            ),
                            const Icon(Icons.chevron_right),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 8),
                      _row('Subtotal', rupiah.format(_subtotal)),
                      _row('Ongkos Kirim',
                          _pilih == null ? '-' : rupiah.format(_ongkir)),
                      const Divider(),
                      _row('Total', rupiah.format(_subtotal + _ongkir),
                          bold: true, c: kGreenDark),
                      const SizedBox(height: 10),
                      GreenButton(
                          text: 'Checkout  →',
                          loading: _busy,
                          onPressed: _checkout),
                    ]),
                  ),
                ]),
    );
  }
}
