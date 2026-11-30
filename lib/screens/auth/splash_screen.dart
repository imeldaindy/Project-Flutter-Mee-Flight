import 'package:flutter/material.dart';

/// Halaman Splash Screen berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Splash Screen')),
      body: const Center(
        child: Text('Implementasi UI Splash Screen MeeFlight'),
      ),
    );
  }
}
