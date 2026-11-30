import 'package:flutter/material.dart';

/// Halaman Status Request berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class RequestStatusScreen extends StatelessWidget {
  const RequestStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Status Request')),
      body: const Center(
        child: Text('Implementasi UI Status Request MeeFlight'),
      ),
    );
  }
}
