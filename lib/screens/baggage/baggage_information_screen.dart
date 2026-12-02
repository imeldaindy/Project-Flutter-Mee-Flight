import 'package:flutter/material.dart';
import '../../widgets/simple_page.dart';

class BaggageInformationScreen extends StatelessWidget {
  const BaggageInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'Informasi Bagasi',
      icon: Icons.luggage_outlined,
      description:
          'Temukan informasi aturan bagasi kabin, bagasi tercatat, dan ketentuan berat bagasi.',
    );
  }
}