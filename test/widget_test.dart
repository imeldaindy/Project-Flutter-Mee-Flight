import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meeflight/screens/auth/welcome_screen.dart';

void main() {
  testWidgets(
    'Layar Welcome menampilkan tombol Daftar dan Masuk',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: WelcomeScreen()),
      );

      expect(find.text('Hello, Traveler!'), findsOneWidget);
      expect(find.text('Daftar'), findsOneWidget);
      expect(find.text('Sudah punya akun? Masuk'), findsOneWidget);
    },
  );
}