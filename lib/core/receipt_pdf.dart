import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/payment.dart';
import 'date_text.dart';
import 'pricing.dart';

final PdfColor _navy = PdfColor.fromInt(0xFF0B2E5C);
final PdfColor _grey = PdfColor.fromInt(0xFF64748B);
final PdfColor _border = PdfColor.fromInt(0xFFE6EBF2);
final PdfColor _dotted = PdfColor.fromInt(0xFFB8C4D6);
final PdfColor _noteBackground = PdfColor.fromInt(0xFFE9F0FA);
final PdfColor _noteText = PdfColor.fromInt(0xFF475569);

/// Nama file untuk PDF bukti pembayaran.
String receiptFileName(PaymentReceipt receipt) {
  return 'bukti-pembayaran-${receipt.transactionId}.pdf';
}

/// Membuat PDF bukti pembayaran dari data yang sama dengan layarnya.
Future<Uint8List> buildReceiptPdf(PaymentReceipt receipt) async {
  final doc = pw.Document(
    title: 'Bukti Pembayaran ${receipt.transactionId}',
    author: 'Mee-Flight',
  );

  pw.ImageProvider? logo;
  try {
    final data = await rootBundle.load('assets/images/logo/airplane.jpg');
    logo = pw.MemoryImage(data.buffer.asUint8List());
  } catch (_) {
    logo = null;
  }

  pw.Widget row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(fontSize: 11, color: _grey),
          ),
          pw.SizedBox(width: 12),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget dottedLine() {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 8),
      child: pw.Divider(
        color: _dotted,
        thickness: 0.8,
        height: 1,
        borderStyle: pw.BorderStyle.dotted,
      ),
    );
  }

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a5,
      margin: const pw.EdgeInsets.all(28),
      build: (context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(18),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _border, width: 0.8),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    children: [
                      if (logo != null)
                        pw.Container(
                          width: 30,
                          height: 30,
                          margin: const pw.EdgeInsets.only(right: 8),
                          child: pw.ClipOval(
                            child: pw.Image(logo, fit: pw.BoxFit.cover),
                          ),
                        ),
                      pw.Text(
                        'Mee-Flight',
                        style: pw.TextStyle(
                          font: pw.Font.timesBold(),
                          fontSize: 17,
                          color: _navy,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 16),
                  pw.Center(
                    child: pw.Text(
                      'Total pembayaran',
                      style: pw.TextStyle(fontSize: 11, color: _grey),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Center(
                    child: pw.Text(
                      formatRupiah(receipt.total),
                      style: pw.TextStyle(
                        fontSize: 28,
                        fontWeight: pw.FontWeight.bold,
                        color: _navy,
                      ),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Center(
                    child: pw.Text(
                      '${formatDateTimeId(receipt.paidAt)} WIB',
                      style: pw.TextStyle(fontSize: 10.5, color: _grey),
                    ),
                  ),
                  dottedLine(),
                  row('ID Transaksi', receipt.transactionId),
                  row('Metode', receipt.method),
                  dottedLine(),
                  row(receipt.itemLabel, formatRupiah(receipt.baggageAmount)),
                  row('Biaya layanan', formatRupiah(receipt.serviceFee)),
                  row('Total', formatRupiah(receipt.total)),
                  pw.SizedBox(height: 14),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 4),
                        child: pw.Text(
                          'Penumpang',
                          style: pw.TextStyle(fontSize: 11, color: _grey),
                        ),
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          for (final name in receipt.passengerNames)
                            pw.Padding(
                              padding:
                                  const pw.EdgeInsets.symmetric(vertical: 4),
                              child: pw.Text(
                                name,
                                style: pw.TextStyle(
                                  fontSize: 11,
                                  fontWeight: pw.FontWeight.bold,
                                  color: _navy,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  row('Penerbangan', receipt.flightLabel),
                  if (receipt.flightDate.isNotEmpty)
                    row('Tanggal penerbangan', receipt.flightDate),
                  row('Kode booking', receipt.bookingCode),
                ],
              ),
            ),
            pw.SizedBox(height: 14),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.symmetric(vertical: 10),
              decoration: pw.BoxDecoration(
                color: _noteBackground,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Center(
                child: pw.Text(
                  'Bukti ini dibuat otomatis tanpa tanda tangan.',
                  style: pw.TextStyle(fontSize: 10, color: _noteText),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  return doc.save();
}