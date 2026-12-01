
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MeeFlightApp());
}

const Color navy = Color(0xFF0B2E5C);
const Color orange = Color(0xFFFF861B);
const Color blue = Color(0xFF1677FF);

class MeeFlightApp extends StatelessWidget {
  const MeeFlightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MeeFlight',
      theme: ThemeData(
        scaffoldBackgroundColor: navy,
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}

// ================= SPLASH SCREEN =================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(milliseconds: 2500), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, secondaryAnimation) =>
              const WelcomeScreen(),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: animation,
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 500),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final scale = (height / 956).clamp(0.65, 1.0);

            return Stack(
              children: [
                Positioned(
                  top: height * 0.300,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: 168 * scale,
                      height: 168 * scale,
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
                  ),
                ),

                Positioned(
                  top: height * 0.513,
                  left: 0,
                  right: 0,
                  child: Text(
                    'Mee-Flight',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.bodoniModa(
                      fontSize: 38 * scale,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      height: 1.15,
                    ),
                  ),
                ),

                Positioned(
                  top: height * 0.565,
                  left: 0,
                  right: 0,
                  child: Text(
                    'Simplify Your Airport Experience',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15 * scale,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ================= WELCOME SCREEN =================

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final scale = (height / 956).clamp(0.65, 1.0);

            return Stack(
              children: [
                // ILUSTRASI PESAWAT DI BAGIAN ATAS
                Positioned(
                  top: height * 0.105,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Image.asset(
                      'assets/images/logo/welcome_plane.png',
                      width: 250 * scale,
                      height: 270 * scale,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                // PANEL PUTIH BAGIAN BAWAH
                Positioned(
                  top: height * 0.50,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(58),
                        topRight: Radius.circular(58),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          52 * scale,
                          57 * scale,
                          52 * scale,
                          25 * scale,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // JUDUL
                            Text(
                              'Hello, Traveler!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32 * scale,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),

                            SizedBox(height: 21 * scale),

                            // DESKRIPSI
                            Text(
                              'Check-in, boarding pass, bagasi, dan bantuan bandara dalam satu aplikasi.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5 * scale,
                                color: const Color(0xFF536783),
                                height: 1.3,
                              ),
                            ),

                            SizedBox(height: 36 * scale),

                            // TOMBOL DAFTAR
                            SizedBox(
                              width: double.infinity,
                              height: 59 * scale,
                              child: ElevatedButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Halaman Daftar akan segera dibuat.',
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: orange,
                                  foregroundColor: navy,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  'Daftar',
                                  style: TextStyle(
                                    fontSize: 21 * scale,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 22 * scale),

                            // TOMBOL MASUK
                            SizedBox(
                              width: double.infinity,
                              height: 60 * scale,
                              child: OutlinedButton(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Halaman Masuk akan segera dibuat.',
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: blue,
                                  side: const BorderSide(
                                    color: blue,
                                    width: 2,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: Text(
                                  'Sudah punya akun? Masuk',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 20 * scale,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),

                            SizedBox(height: 22 * scale),

                            // SYARAT DAN KETENTUAN
                            Text(
                              'Dengan melanjutkan, kamu menyetujui Syarat dan Ketentuan.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13 * scale,
                                color: const Color(0xFF536783),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
