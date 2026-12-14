import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import '../../core/app_colors.dart';
import '../../core/date_text.dart';
import '../../core/pricing.dart';
import '../../core/receipt_pdf.dart';
import '../../models/payment.dart';
import '../../widgets/main_button.dart';

class PaymentReceiptScreen extends StatefulWidget {
  final PaymentReceipt receipt;

  const PaymentReceiptScreen({super.key, required this.receipt});

  @override
  State<PaymentReceiptScreen> createState() => _PaymentReceiptScreenState();
}

class _PaymentReceiptScreenState extends State<PaymentReceiptScreen> {
  bool _busy = false;

  PaymentReceipt get receipt => widget.receipt;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Membuat PDF lalu menjalankan [action]. Tombol tidak bisa ditekan dua
  /// kali selama PDF masih diproses.
  Future<void> _runWithPdf(
    Future<void> Function(Uint8List bytes, String fileName) action,
  ) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      final bytes = await buildReceiptPdf(receipt);
      await action(bytes, receiptFileName(receipt));
    } catch (_) {
      if (mounted) _showMessage('Gagal membuat PDF. Coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _download() {
    return _runWithPdf((bytes, fileName) async {
      if (kIsWeb) {
        // Di browser, file langsung terunduh.
        await Printing.sharePdf(bytes: bytes, filename: fileName);
      } else {
        // Di HP, muncul pratinjau dengan pilihan simpan atau cetak PDF.
        await Printing.layoutPdf(
          onLayout: (_) async => bytes,
          name: fileName,
        );
      }
    });
  }

  Future<void> _share() {
    return _runWithPdf((bytes, fileName) async {
      await Printing.sharePdf(bytes: bytes, filename: fileName);
    });
  }

  @override
  Widget build(BuildContext context) {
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
          'Bukti Pembayaran',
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
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE6EBF2)),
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
                        Row(
                          children: [
                            ClipOval(
                              child: Image.asset(
                                'assets/images/logo/airplane.jpg',
                                width: 40,
                                height: 40,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: Icon(
                                      Icons.flight,
                                      color: blue,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Mee-Flight',
                              style: GoogleFonts.bodoniModa(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: navy,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Center(
                          child: Text(
                            'Total pembayaran',
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: Text(
                            formatRupiah(receipt.total),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: navy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: Text(
                            '${formatDateTimeId(receipt.paidAt)} WIB',
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const _DottedLine(),
                        const SizedBox(height: 14),
                        _ReceiptRow(
                          label: 'ID Transaksi',
                          value: receipt.transactionId,
                        ),
                        const SizedBox(height: 10),
                        _ReceiptRow(
                          label: 'Metode',
                          value: receipt.method,
                        ),
                        const SizedBox(height: 14),
                        const _DottedLine(),
                        const SizedBox(height: 14),
                        _ReceiptRow(
                          label: receipt.itemLabel,
                          value: formatRupiah(receipt.baggageAmount),
                        ),
                        const SizedBox(height: 10),
                        _ReceiptRow(
                          label: 'Biaya layanan',
                          value: formatRupiah(receipt.serviceFee),
                        ),
                        const SizedBox(height: 10),
                        _ReceiptRow(
                          label: 'Total',
                          value: formatRupiah(receipt.total),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Penumpang',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  for (final name in receipt.passengerNames)
                                    Text(
                                      name,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: navy,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _ReceiptRow(
                          label: 'Penerbangan',
                          value: receipt.flightLabel,
                        ),
                        if (receipt.flightDate.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _ReceiptRow(
                            label: 'Tanggal penerbangan',
                            value: receipt.flightDate,
                          ),
                        ],
                        const SizedBox(height: 10),
                        _ReceiptRow(
                          label: 'Kode booking',
                          value: receipt.bookingCode,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9F0FA),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'Bukti ini dibuat otomatis tanpa tanda tangan.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: OutlinedButton(
                        onPressed: _busy ? null : _share,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: blue,
                          side: const BorderSide(color: blue),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Bagikan',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: MainButton(
                      text: _busy ? 'Memproses...' : 'Unduh PDF',
                      onPressed: _download,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReceiptRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ],
    );
  }
}

class _DottedLine extends StatelessWidget {
  const _DottedLine();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: double.infinity,
      height: 1,
      child: CustomPaint(painter: _DottedLinePainter()),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  const _DottedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB8C4D6)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 1.2, 0), paint);
      x += 4;
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) => false;
}