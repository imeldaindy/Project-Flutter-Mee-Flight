import 'package:flutter/material.dart';

/// Halaman Detail Penerbangan berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class FlightDetailScreen extends StatelessWidget {
  const FlightDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Penerbangan')),
      body: const Center(
        child: Text('Implementasi UI Detail Penerbangan MeeFlight'),
      ),
    );
  }
}
