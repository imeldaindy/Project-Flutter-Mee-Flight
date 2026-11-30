import 'package:flutter/material.dart';

/// Halaman Bukti Pembayaran berdasarkan rancangan UI MeeFlight.
/// TODO: Implementasikan layout sesuai desain Figma.
class PaymentReceiptScreen extends StatelessWidget {
  const PaymentReceiptScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bukti Pembayaran')),
      body: const Center(
        child: Text('Implementasi UI Bukti Pembayaran MeeFlight'),
      ),
    );
  }
}
