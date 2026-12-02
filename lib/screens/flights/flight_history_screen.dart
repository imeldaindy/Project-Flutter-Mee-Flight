import 'package:flutter/material.dart';
import '../../widgets/simple_page.dart';

class FlightHistoryScreen extends StatelessWidget {
  const FlightHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'Riwayat Penerbangan',
      icon: Icons.history,
      description:
          'Riwayat penerbangan yang pernah kamu lakukan akan ditampilkan di sini.',
    );
  }
}