import 'package:flutter/material.dart';

/// Halaman Pembayaran QRIS berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class QrisPaymentScreen extends StatelessWidget {
  const QrisPaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran QRIS')),
      body: const Center(
        child: Text('Implementasi UI Pembayaran QRIS MeeFlight'),
      ),
    );
  }
}
