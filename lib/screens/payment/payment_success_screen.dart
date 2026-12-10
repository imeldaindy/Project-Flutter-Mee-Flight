import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/date_text.dart';
import '../../core/pricing.dart';
import '../../models/booking.dart';
import '../../models/payment.dart';
import '../../widgets/main_button.dart';
import '../checkin/checkin_success_screen.dart';
import 'payment_receipt_screen.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final Booking booking;
  final PaymentReceipt receipt;

  const PaymentSuccessScreen({
    super.key,
    required this.booking,
    required this.receipt,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                  child: Column(
                    children: [
                      Container(
                        width: 140,
                        height: 140,
                        decoration: const BoxDecoration(
                          color: Color(0xFF8FF0BE),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 84,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 36),
                      const Text(
                        'Pembayaran Berhasil!',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Terima kasih, pembayaran sudah kami terima',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        formatRupiah(receipt.total),
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                      const SizedBox(height: 22),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE6EBF2),
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x140B2E5C),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            _InfoRow(
                              label: 'ID Transaksi',
                              value: receipt.transactionId,
                            ),
                            const SizedBox(height: 14),
                            _InfoRow(
                              label: 'Item',
                              value: receipt.itemLabel,
                            ),
                            const SizedBox(height: 14),
                            _InfoRow(
                              label: 'Metode',
                              value: receipt.method,
                            ),
                            const SizedBox(height: 14),
                            _InfoRow(
                              label: 'Waktu',
                              value: formatDateTimeId(receipt.paidAt),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Column(
                  children: [
                    MainButton(
                      text: 'Lanjutkan Check-in',
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                CheckInSuccessScreen(booking: booking),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PaymentReceiptScreen(
                                receipt: receipt,
                              ),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: blue,
                          side: const BorderSide(color: blue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Lihat Bukti Pembayaran',
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
        ),
      ],
    );
  }
}