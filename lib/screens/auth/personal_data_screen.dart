import 'package:flutter/material.dart';

/// Halaman Data Diri berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class PersonalDataScreen extends StatelessWidget {
  const PersonalDataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Diri')),
      body: const Center(
        child: Text('Implementasi UI Data Diri MeeFlight'),
      ),
    );
  }
}
