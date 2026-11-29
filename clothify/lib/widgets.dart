import 'package:flutter/material.dart';
import 'api_service.dart';
import 'constants.dart';

class LogoMark extends StatelessWidget {
  final double size;
  const LogoMark({super.key, this.size = 100});
  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/logo_mark.png', width: size, height: size);
}

class BrandText extends StatelessWidget {
  final double size;
  const BrandText({super.key, this.size = 34});
  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
            fontSize: size, fontWeight: FontWeight.w900, letterSpacing: 1),
        children: const [
          TextSpan(text: 'CLOTH', style: TextStyle(color: Colors.white)),
          TextSpan(text: 'IFY', style: TextStyle(color: kGreen)),
        ],
      ),
    );
  }
}

class GreenButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool loading;
  const GreenButton(
      {super.key, required this.text, this.onPressed, this.loading = false});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: kGreen,
          foregroundColor: Colors.black,
          disabledBackgroundColor: kGreen.withOpacity(0.5),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.black))
            : Text(text),
      ),
    );
  }
}

/// Field terang (dipakai di layar gelap: login / daftar)
class LightField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final VoidCallback? onToggle;
  const LightField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscure = false,
    this.onToggle,
  });
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: kInk),
      decoration: InputDecoration(
        filled: true,
        fillColor: kField,
        hintText: hint,
        hintStyle: const TextStyle(color: kMuted),
        prefixIcon: Icon(icon, color: kInk),
        suffixIcon: onToggle == null
            ? null
            : IconButton(
                icon: Icon(obscure ? Icons.visibility_off : Icons.visibility,
                    color: kInk),
                onPressed: onToggle),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none),
      ),
    );
  }
}

class PillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const PillChip(
      {super.key,
      required this.label,
      required this.selected,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? kGreen : kField,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
                color: selected ? Colors.black : kInk,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
      ),
    );
  }
}

/// Layar dengan header gelap + panel putih melengkung (seperti desain)
class SheetScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? fab;
  const SheetScaffold(
      {super.key,
      required this.title,
      required this.body,
      this.actions,
      this.fab});

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      backgroundColor: kBg,
      floatingActionButton: fab,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: canPop
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context))
            : null,
        title: Text(title),
        actions: actions,
      ),
      body: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Theme(
          data: lightSheetTheme,
          child: Material(
            color: Colors.white,
            child: SizedBox.expand(child: body),
          ),
        ),
      ),
    );
  }
}

void snack(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

/// Foto produk dari server; kalau belum ada tampil ikon baju
class ProdukImage extends StatelessWidget {
  final String? gambar;
  final double? size;
  final double radius;
  const ProdukImage({super.key, this.gambar, this.size, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    const icon = Center(child: Icon(Icons.checkroom, size: 44, color: kGreenDark));
    final ada = gambar != null && gambar!.isNotEmpty && gambar != 'null';
    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          color: kField,
          child: ada
              ? Image.network('${ApiService.uploadsUrl}/$gambar',
                  fit: BoxFit.cover, errorBuilder: (_, __, ___) => icon)
              : icon,
        ),
      ),
    );
  }
}
