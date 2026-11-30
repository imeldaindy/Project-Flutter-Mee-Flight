import 'package:flutter/material.dart';

/// Halaman Bagasi per Penumpang berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class BaggageSelectionScreen extends StatelessWidget {
  const BaggageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bagasi per Penumpang')),
      body: const Center(
        child: Text('Implementasi UI Bagasi per Penumpang MeeFlight'),
      ),
    );
  }
}
