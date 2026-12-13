import 'package:flutter/material.dart';

// Warna diambil dari logo Clothify (hijau mint di atas hitam)
const Color kBg = Color(0xFF050A08);
const Color kSurface = Color(0xFF0F1713);
const Color kGreen = Color(0xFF2BE37A);
const Color kGreenDark = Color(0xFF0B8F4D);
const Color kMuted = Color(0xFF8FA399);
const Color kRed = Color(0xFFE5484D);
const Color kInk = Color(0xFF111A16);
const Color kField = Color(0xFFF1F4F2);

final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: kBg,
  colorScheme: const ColorScheme.dark(
    primary: kGreen,
    onPrimary: Colors.black,
    secondary: kGreen,
    surface: kSurface,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
        fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
  ),
);

// Tema terang untuk "sheet" putih di dalam layar gelap
final ThemeData lightSheetTheme = ThemeData(
  brightness: Brightness.light,
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.white,
  colorScheme: const ColorScheme.light(
    primary: kGreenDark,
    onPrimary: Colors.white,
    secondary: kGreen,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: kField,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
  ),
);

// Nomor WhatsApp admin (format internasional tanpa +), dipakai tombol "Hubungi Admin"
const String kAdminWa = '6289653571702';

const Map<String, Color> kWarna = {
  'Hitam': Colors.black,
  'Putih': Colors.white,
  'Abu-abu': Colors.grey,
  'Biru': Colors.blue,
  'Merah': Colors.deepOrange,
};
