import 'package:flutter/material.dart';

void main() {
  runApp(const MeeFlightApp());
}

class MeeFlightApp extends StatelessWidget {
  const MeeFlightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MeeFlight',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF123866),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
      ),
      home: const ProjectStructureScreen(),
    );
  }
}

/// Halaman sementara untuk memastikan project berjalan.
/// Nanti diganti dengan Splash Screen sesuai desain.
class ProjectStructureScreen extends StatelessWidget {
  const ProjectStructureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MeeFlight')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Struktur project MeeFlight sudah siap. '
            'Selanjutnya implementasikan halaman sesuai desain Figma.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
