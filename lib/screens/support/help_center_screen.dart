import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        title: const Text(
          'Help Center',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Ada yang bisa kami bantu?',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Temukan jawaban untuk pertanyaan seputar perjalananmu.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 25),
          const _HelpTile(
            title: 'Cara melakukan check-in online',
            subtitle: 'Panduan check-in penerbangan',
          ),
          const _HelpTile(
            title: 'Informasi bagasi',
            subtitle: 'Ketentuan bagasi kabin dan tercatat',
          ),
          const _HelpTile(
            title: 'Boarding pass',
            subtitle: 'Informasi tiket dan boarding pass',
          ),
          const _HelpTile(
            title: 'Hubungi kami',
            subtitle: 'Bantuan dan pengaduan pengguna',
          ),
        ],
      ),
    );
  }
}

class _HelpTile extends StatelessWidget {
  final String title;
  final String subtitle;

  const _HelpTile({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: Colors.white,
      child: ListTile(
        leading: const Icon(
          Icons.help_outline,
          color: blue,
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: navy,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(title)),
          );
        },
      ),
    );
  }
}