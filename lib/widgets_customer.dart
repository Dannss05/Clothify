import 'package:flutter/material.dart';
import 'constants.dart';
import 'utils.dart';
import 'widgets.dart';

String statusLabel(String s) {
  switch (s) {
    case 'menunggu_pembayaran':
      return 'Menunggu Bayar';
    case 'diproses':
      return 'Diproses';
    case 'dikirim':
      return 'Dikirim';
    case 'selesai':
      return 'Selesai';
    case 'dibatalkan':
      return 'Dibatalkan';
  }
  return s;
}

Color statusColor(String s) {
  switch (s) {
    case 'menunggu_pembayaran':
      return Colors.orange;
    case 'diproses':
      return Colors.amber.shade800;
    case 'dikirim':
      return Colors.blue;
    case 'selesai':
      return kGreenDark;
    case 'dibatalkan':
      return kRed;
  }
  return Colors.grey;
}

class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: c.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
      child: Text(statusLabel(status),
          style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

/// Kartu putih dengan teks gelap, dipakai di atas latar gelap
class LightCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double radius;
  const LightCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(16),
      this.radius = 20});
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: lightSheetTheme,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Kartu produk untuk sisi customer
class ProdukCard extends StatelessWidget {
  final Map<String, dynamic> p;
  final VoidCallback onTap;
  const ProdukCard({super.key, required this.p, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final stok = toInt(p['stok']);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE3EAE6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: ProdukImage(gambar: p['gambar']?.toString(), radius: 12),
              ),
            ),
            const SizedBox(height: 8),
            Text(p['nama'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: kInk)),
            Text(rupiah.format(toInt(p['harga'])),
                style: const TextStyle(
                    fontWeight: FontWeight.w700, color: kGreenDark)),
            Text(stok > 0 ? 'Stok: $stok' : 'Stok habis',
                style: TextStyle(
                    fontSize: 12, color: stok > 0 ? Colors.black54 : kRed)),
          ],
        ),
      ),
    );
  }
}
