import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Pola mirip kode QR sebagai pengganti sementara (tidak bisa dipindai).
class QrPlaceholder extends StatelessWidget {
  final double size;
  final int seed;

  const QrPlaceholder({super.key, this.size = 150, this.seed = 42});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _QrPlaceholderPainter(seed)),
    );
  }
}

class _QrPlaceholderPainter extends CustomPainter {
  final int seed;

  const _QrPlaceholderPainter(this.seed);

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

    final random = math.Random(seed);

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
      oldDelegate.seed != seed;
}