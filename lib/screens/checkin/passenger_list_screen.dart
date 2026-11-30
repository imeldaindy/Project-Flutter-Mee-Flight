import 'package:flutter/material.dart';

/// Halaman Check-in: Data Penumpang berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class PassengerListScreen extends StatelessWidget {
  const PassengerListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Check-in: Data Penumpang')),
      body: const Center(
        child: Text('Implementasi UI Check-in: Data Penumpang MeeFlight'),
      ),
    );
  }
}
