import 'package:flutter/material.dart';
import '../core/app_colors.dart';

/// Indikator tahap check-in: Data, Kursi, Bagasi, Bayar, Selesai.
/// [currentStep] dimulai dari 0 (Data) sampai 4 (Selesai).
class CheckInStepper extends StatelessWidget {
  final int currentStep;

  const CheckInStepper({super.key, required this.currentStep});

  static const List<String> _labels = [
    'Data',
    'Kursi',
    'Bagasi',
    'Bayar',
    'Selesai',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_labels.length, (index) {
        final active = index <= currentStep;
        final current = index == currentStep;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < _labels.length - 1 ? 6 : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: active
                        ? blue
                        : const Color(0xFFBDBDBD),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _labels[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        current ? FontWeight.w600 : FontWeight.normal,
                    color: current
                        ? blue
                        : const Color(0xFF9AA5B4),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}