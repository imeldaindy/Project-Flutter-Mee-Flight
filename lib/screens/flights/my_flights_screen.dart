import 'package:flutter/material.dart';
import '../../widgets/simple_page.dart';

class MyFlightsScreen extends StatelessWidget {
  const MyFlightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'Penerbangan',
      icon: Icons.flight,
      description:
          'Informasi dan detail perjalanan penerbanganmu akan ditampilkan di sini.',
    );
  }
}