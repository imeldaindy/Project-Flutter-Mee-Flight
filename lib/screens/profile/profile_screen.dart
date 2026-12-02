import 'package:flutter/material.dart';
import '../../widgets/simple_page.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SimplePage(
      title: 'Profil',
      icon: Icons.person_outline,
      description:
          'Informasi akun dan data pribadi pengguna MeeFlight.',
    );
  }
}