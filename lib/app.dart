import 'package:flutter/material.dart';
import 'screens/auth/splash_screen.dart';

class MeeFlightApp extends StatelessWidget {
  const MeeFlightApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MeeFlight',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
        fontFamily: 'Arial',
      ),
      home: const SplashScreen(),
    );
  }
}