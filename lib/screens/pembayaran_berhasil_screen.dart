import 'package:flutter/material.dart';
import '../constants.dart';
import '../utils.dart';
import '../widgets.dart';
import '../widgets_customer.dart';
import 'customer_shell.dart';

class PembayaranBerhasilScreen extends StatelessWidget {
  final String kode;
  final int total;
  const PembayaranBerhasilScreen(
      {super.key, required this.kode, required this.total});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, 1.1),
            radius: 1.0,
            colors: [Color(0xFF0E5C34), kBg],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              const Spacer(),
              Container(
                width: 120,
                height: 120,
                decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [kGreen, kGreenDark])),
                child: const Icon(Icons.check, size: 70, color: Colors.black),
              ),
              const SizedBox(height: 20),
              const Text('Pembayaran Berhasil!',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              const Text('Pesanan Anda sedang diproses',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 24),
              LightCard(
                child: Column(children: [
                  const Text('No. Pesanan',
                      style: TextStyle(color: Colors.black54)),
                  Text('#$kode',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  const Divider(height: 24),
                  const Text('Total Pembayaran',
                      style: TextStyle(color: Colors.black54)),
                  Text(rupiah.format(total),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ]),
              ),
              const Spacer(),
              GreenButton(
                text: 'Kembali ke Beranda',
                onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const CustomerShell()),
                    (_) => false),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
