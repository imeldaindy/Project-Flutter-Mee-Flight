import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../widgets/input_field.dart';
import '../../widgets/main_button.dart';

class AirlineSelectionScreen extends StatelessWidget {
  const AirlineSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: navy,
        title: const Text('Check-in Online'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Check-in penerbangan',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: navy,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Masukkan kode booking dan nama belakang untuk memulai check-in.',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            const InputField(
              label: 'Kode Booking',
              hint: 'Contoh: ABC123',
            ),
            const SizedBox(height: 22),
            const InputField(
              label: 'Nama Belakang',
              hint: 'Nama sesuai tiket',
            ),
            const SizedBox(height: 30),
            MainButton(
              text: 'Cari Penerbangan',
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Fitur check-in akan dihubungkan ke API.',
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}