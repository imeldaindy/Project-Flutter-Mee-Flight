import 'package:flutter/material.dart';
import '../../widgets/simple_page.dart';

class BoardingPassScreen extends StatelessWidget {
  const BoardingPassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'Boarding Pass',
      icon: Icons.airplane_ticket_outlined,
      description:
          'Boarding pass penerbangan akan tersedia setelah proses check-in berhasil.',
    );
  }
}