import 'package:flutter/material.dart';

/// Halaman Syarat dan Ketentuan berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Syarat dan Ketentuan')),
      body: const Center(
        child: Text('Implementasi UI Syarat dan Ketentuan MeeFlight'),
      ),
    );
  }
}
