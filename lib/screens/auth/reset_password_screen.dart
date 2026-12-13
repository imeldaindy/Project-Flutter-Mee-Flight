import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/password_reset.dart';
import '../../widgets/input_field.dart';
import '../../widgets/main_button.dart';
import 'login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String email;

  const ResetPasswordScreen({super.key, required this.email});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final codeController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    codeController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  Future<void> _resend() async {
    if (_loading) return;

    try {
      await requestPasswordReset(email: widget.email);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kode baru sudah dikirim.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    }
  }

  Future<void> _submit() async {
    if (_loading) return;

    final code = codeController.text.trim();
    final password = passwordController.text;

    if (!RegExp(r'^[0-9]{6}$').hasMatch(code)) {
      setState(() => _error = 'Kode harus 6 digit angka.');
      return;
    }

    if (password.length < 8) {
      setState(() => _error = 'Kata sandi minimal 8 karakter.');
      return;
    }

    if (password != confirmController.text) {
      setState(() => _error = 'Konfirmasi kata sandi tidak sama.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await resetPassword(
        email: widget.email,
        code: code,
        password: password,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kata sandi berhasil diubah. Silakan masuk.'),
        ),
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => LoginScreen(initialEmail: widget.email),
        ),
        (route) => route.isFirst,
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
                'Kata Sandi Baru',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Kode 6 digit dikirim ke ${widget.email}. Masukkan kode itu dan kata sandi barumu.',
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 28),
              InputField(
                label: 'Kode',
                hint: '6 digit angka',
                controller: codeController,
              ),
              const SizedBox(height: 25),
              InputField(
                label: 'Kata sandi baru',
                hint: 'Minimal 8 karakter',
                obscure: true,
                controller: passwordController,
              ),
              const SizedBox(height: 25),
              InputField(
                label: 'Konfirmasi kata sandi baru',
                hint: 'Ulangi kata sandi',
                obscure: true,
                controller: confirmController,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _resend,
                  child: const Text(
                    'Kirim ulang kode',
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
                const SizedBox(height: 14),
              MainButton(
                text: _loading ? 'Memproses...' : 'Simpan Kata Sandi',
                onPressed: _submit,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}