import 'package:flutter/material.dart';
import '../../widgets/simple_page.dart';

class RequestAssistanceScreen extends StatelessWidget {
  const RequestAssistanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'Request Assistance',
      icon: Icons.accessible_outlined,
      description:
          'Ajukan bantuan khusus untuk penumpang lansia, pengguna kursi roda, dan ibu hamil.',
    );
  }
}