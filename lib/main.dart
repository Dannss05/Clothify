import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';
import 'widgets.dart';
import 'screens/login_screen.dart';
import 'screens/role_router.dart';
import 'api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await ApiService.loadBaseUrl();
  runApp(const ClothifyApp());
}

class ClothifyApp extends StatelessWidget {
  const ClothifyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clothify',
      debugShowCheckedModeBanner: false,
      theme: darkTheme,
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    final logged = prefs.getInt('user_id') != null;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (_) => logged
              ? shellForRole(prefs.getString('role'))
              : const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, 1.2),
            radius: 1.1,
            colors: [Color(0xFF0E5C34), kBg],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              const LogoMark(size: 150),
              const SizedBox(height: 12),
              const BrandText(size: 38),
              const SizedBox(height: 10),
              const Text('Smart Inventory\nfor Your Fashion Business',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white)),
              const Spacer(flex: 3),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 2000),
                  builder: (_, v, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: v,
                      minHeight: 5,
                      color: kGreen,
                      backgroundColor: Colors.white12,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              const Text('Memuat aplikasi...',
                  style: TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 36),
            ],
          ),
        ),
      ),
    );
  }
}
