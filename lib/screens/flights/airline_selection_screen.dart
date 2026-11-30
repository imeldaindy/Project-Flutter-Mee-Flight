import 'package:flutter/material.dart';

/// Halaman Pilih Maskapai berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class AirlineSelectionScreen extends StatelessWidget {
  const AirlineSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Maskapai')),
      body: const Center(
        child: Text('Implementasi UI Pilih Maskapai MeeFlight'),
      ),
    );
  }
}
