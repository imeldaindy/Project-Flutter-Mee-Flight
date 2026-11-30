import 'package:flutter/material.dart';

/// Halaman Pembayaran Berhasil berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran Berhasil')),
      body: const Center(
        child: Text('Implementasi UI Pembayaran Berhasil MeeFlight'),
      ),
    );
  }
}
