import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/auth_store.dart';
import '../../models/booking_store.dart';
import '../../models/notification_store.dart';
import '../../widgets/input_field.dart';
import '../../widgets/main_button.dart';
import '../admin/role_gate.dart';
import '../home/home_screen.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  /// Diisi otomatis setelah daftar, supaya tidak mengetik ulang email.
  final String initialEmail;

  const LoginScreen({super.key, this.initialEmail = ''});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final TextEditingController emailController;
  final passwordController = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;

    final email = emailController.text.trim().toLowerCase();
    final password = passwordController.text;

    if (email.isEmpty) {
      setState(() => _error = 'Email wajib diisi.');
      return;
    }

    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      setState(() => _error = 'Format email tidak valid.');
      return;
    }

    if (password.isEmpty) {
      setState(() => _error = 'Kata sandi wajib diisi.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await loginAccount(email: email, password: password);

      try {
        await loadBookings();
      } on ApiException {
        // Daftar penerbangan kosong dulu; dimuat ulang saat masuk lagi.
      }

      await loadServerNotifications();

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const RoleGate(child: HomeScreen()),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, size: 25),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
              ),
              const SizedBox(height: 25),
              const Text(
                'Masuk',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Masuk untuk mengelola perjalananmu',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 28),
              InputField(
                label: 'Email',
                hint: 'nama@email.com',
                controller: emailController,
              ),
              const SizedBox(height: 25),
              InputField(
                label: 'Kata sandi',
                hint: 'Masukkan kata sandi',
                obscure: true,
                controller: passwordController,
              ),
              const SizedBox(height: 15),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ForgotPasswordScreen(
                          initialEmail: emailController.text.trim(),
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    'Lupa kata sandi?',
                    style: TextStyle(
                      color: blue,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                Text(
                  _error!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFFD32F2F),
                  ),
                ),
                const SizedBox(height: 14),
              ] else
                const SizedBox(height: 28),
              MainButton(
                text: _loading ? 'Memproses...' : 'Masuk',
                onPressed: _submit,
              ),
              const SizedBox(height: 10),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text.rich(
                    TextSpan(
                      style: TextStyle(color: Colors.grey),
                      children: [
                        TextSpan(text: 'Belum punya akun? '),
                        TextSpan(
                          text: 'Daftar',
                          style: TextStyle(
                            color: blue,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}