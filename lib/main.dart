
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const MeeFlightApp());
}

class MeeFlightApp extends StatelessWidget {
  const MeeFlightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MeeFlight',
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B2E5C),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenHeight = constraints.maxHeight;

            // Ukuran mengikuti tinggi desain Figma 956 px
            final scale = (screenHeight / 956).clamp(0.65, 1.0);

            final logoSize = 168.0 * scale;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: SizedBox(
                  width: double.infinity,
                  height: screenHeight,
                  child: Stack(
                    children: [
                      // LOGO PESAWAT
                      Positioned(
                        top: screenHeight * 0.300,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Container(
                            width: logoSize,
                            height: logoSize,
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

                      // JUDUL MEE-FLIGHT
                      Positioned(
                        top: screenHeight * 0.513,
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

                      // TAGLINE
                      Positioned(
                        top: screenHeight * 0.565,
                        left: 0,
                        right: 0,
                        child: Text(
                          'Simplify Your Airport Experience',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: 15 * scale,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
