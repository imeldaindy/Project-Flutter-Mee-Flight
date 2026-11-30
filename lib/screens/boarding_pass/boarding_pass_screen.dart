import 'package:flutter/material.dart';

/// Halaman E-Boarding Pass berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class BoardingPassScreen extends StatelessWidget {
  const BoardingPassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('E-Boarding Pass')),
      body: const Center(
        child: Text('Implementasi UI E-Boarding Pass MeeFlight'),
      ),
    );
  }
}
