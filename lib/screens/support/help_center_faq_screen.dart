import 'package:flutter/material.dart';

/// Halaman Help Center FAQ Terbuka berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class HelpCenterFaqScreen extends StatelessWidget {
  const HelpCenterFaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help Center FAQ Terbuka')),
      body: const Center(
        child: Text('Implementasi UI Help Center FAQ Terbuka MeeFlight'),
      ),
    );
  }
}
