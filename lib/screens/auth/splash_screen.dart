import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/auth_store.dart';
import '../../models/booking_store.dart';
import '../../models/notification_store.dart';
import '../admin/role_gate.dart';
import '../home/home_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    // Splash tampil minimal 2,5 detik sambil mengecek sesi login.
    final minimumDelay = Future.delayed(
      const Duration(milliseconds: 2500),
    );

    final loggedIn = await restoreSession();

    if (loggedIn) {
      try {
        await loadBookings();
      } on ApiException {
        // Daftar penerbangan kosong dulu; dimuat ulang saat masuk lagi.
      }

      await loadServerNotifications();
    }

    await minimumDelay;

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => loggedIn
            ? const RoleGate(child: HomeScreen())
            : const WelcomeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 168,
              height: 168,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/images/logo/airplane.jpg',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 25),
            Text(
              'Mee-Flight',
              style: GoogleFonts.bodoniModa(
                fontSize: 38,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Simplify Your Airport Experience',
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}