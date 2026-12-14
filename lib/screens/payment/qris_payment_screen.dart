import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../core/pricing.dart';
import '../../models/booking.dart';
import '../../models/payment_store.dart';
import '../../widgets/checkin_stepper.dart';
import '../../widgets/main_button.dart';
import 'payment_success_screen.dart';

class QrisPaymentScreen extends StatefulWidget {
  final Booking booking;

  const QrisPaymentScreen({super.key, required this.booking});

  @override
  State<QrisPaymentScreen> createState() => _QrisPaymentScreenState();
}

class _QrisPaymentScreenState extends State<QrisPaymentScreen> {
  static const int _totalSeconds = 15 * 60;
  static const List<String> _steps = [
    'Buka e-wallet atau m-banking',
    'Pilih Scan QR, lalu scan kode di atas',
    'Periksa nominal dan konfirmasi',
  ];

  Booking get booking => widget.booking;

  int remaining = _totalSeconds;
  Timer? timer;
  bool _paying = false;

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }

      if (remaining <= 1) {
        t.cancel();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Waktu pembayaran habis. Silakan coba lagi.',
            ),
          ),
        );
        Navigator.pop(context);
        return;
      }

      setState(() {
        remaining--;
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String get _clock {
    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (remaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _pay() async {
    if (_paying) return;

    setState(() => _paying = true);

    try {
      final receipt = await createPayment(booking);

      if (!mounted) return;

      timer?.cancel();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentSuccessScreen(
            booking: booking,
            receipt: receipt,
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _paying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = formatRupiah(booking.totalPayment);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
          color: Colors.black,
        ),
        title: const Text(
          'Bayar dengan QRIS',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: CheckInStepper(currentStep: 3),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBDB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text.rich(
                        TextSpan(
                          text: 'Selesaikan pembayaran dalam ',
                          style: const TextStyle(
                            fontSize: 13,
                            color: navy,
                          ),
                          children: [
                            TextSpan(
                              text: _clock,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: const Color(0xFFE6EBF2)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1A0B2E5C),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'QRIS',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Center(
                          child: SizedBox(
                            width: 176,
                            height: 176,
                            child: CustomPaint(
                              painter: _QrPlaceholderPainter(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Center(
                          child: Text(
                            'Mee-Flight · Total pembayaran',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: Text(
                            total,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border:
                          Border.all(color: const Color(0xFFE6EBF2)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x140B2E5C),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Cara Membayar',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (int i = 0; i < _steps.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD3E3F8),
                                    shape: BoxShape.circle,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${i + 1}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: blue,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _steps[i],
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: MainButton(
                text: _paying ? 'Memproses...' : 'Bayar $total',
                onPressed: _pay,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pola mirip kode QR sebagai pengganti sementara (tidak bisa dipindai).
class _QrPlaceholderPainter extends CustomPainter {
  const _QrPlaceholderPainter();

  static const int _modules = 25;

  bool _inFinderZone(int x, int y) {
    bool inBox(int originX, int originY) =>
        x >= originX &&
        x < originX + 8 &&
        y >= originY &&
        y < originY + 8;

    return inBox(0, 0) ||
        inBox(_modules - 8, 0) ||
        inBox(0, _modules - 8);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _modules;
    final paint = Paint()..color = navy;

    void drawModule(int x, int y) {
      canvas.drawRect(
        Rect.fromLTWH(x * cell, y * cell, cell + 0.4, cell + 0.4),
        paint,
      );
    }

    void drawFinder(int originX, int originY) {
      for (int y = 0; y < 7; y++) {
        for (int x = 0; x < 7; x++) {
          final ring = x == 0 || x == 6 || y == 0 || y == 6;
          final center = x >= 2 && x <= 4 && y >= 2 && y <= 4;
          if (ring || center) drawModule(originX + x, originY + y);
        }
      }
    }

    final random = math.Random(42);

    for (int y = 0; y < _modules; y++) {
      for (int x = 0; x < _modules; x++) {
        if (_inFinderZone(x, y)) continue;
        if (random.nextDouble() < 0.48) drawModule(x, y);
      }
    }

    drawFinder(0, 0);
    drawFinder(_modules - 7, 0);
    drawFinder(0, _modules - 7);
  }

  @override
  bool shouldRepaint(covariant _QrPlaceholderPainter oldDelegate) =>
      false;
}