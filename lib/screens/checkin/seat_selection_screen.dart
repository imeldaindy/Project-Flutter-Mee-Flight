import 'package:flutter/material.dart';

/// Halaman Pilih Kursi per Penumpang berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class SeatSelectionScreen extends StatelessWidget {
  const SeatSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pilih Kursi per Penumpang')),
      body: const Center(
        child: Text('Implementasi UI Pilih Kursi per Penumpang MeeFlight'),
      ),
    );
  }
}
