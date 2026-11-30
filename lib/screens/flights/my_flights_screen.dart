import 'package:flutter/material.dart';

/// Halaman Penerbangan Saya berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class MyFlightsScreen extends StatelessWidget {
  const MyFlightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Penerbangan Saya')),
      body: const Center(
        child: Text('Implementasi UI Penerbangan Saya MeeFlight'),
      ),
    );
  }
}
