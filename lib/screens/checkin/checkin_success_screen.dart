import 'package:flutter/material.dart';

/// Halaman Check-in Berhasil berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class CheckinSuccessScreen extends StatelessWidget {
  const CheckinSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Check-in Berhasil')),
      body: const Center(
        child: Text('Implementasi UI Check-in Berhasil MeeFlight'),
      ),
    );
  }
}
