import 'package:flutter/material.dart';

/// Halaman Riwayat Penerbangan berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class FlightHistoryScreen extends StatelessWidget {
  const FlightHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Penerbangan')),
      body: const Center(
        child: Text('Implementasi UI Riwayat Penerbangan MeeFlight'),
      ),
    );
  }
}
