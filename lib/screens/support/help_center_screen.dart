import 'package:flutter/material.dart';

/// Halaman Help Center berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help Center')),
      body: const Center(
        child: Text('Implementasi UI Help Center MeeFlight'),
      ),
    );
  }
}
