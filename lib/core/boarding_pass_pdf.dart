import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/booking.dart';

final PdfColor _navy = PdfColor.fromInt(0xFF0B2E5C);
final PdfColor _blue = PdfColor.fromInt(0xFF2072DD);
final PdfColor _grey = PdfColor.fromInt(0xFF64748B);
final PdfColor _dotted = PdfColor.fromInt(0xFFB8C4D6);
final PdfColor _border = PdfColor.fromInt(0xFFE6EBF2);
final PdfColor _noteBackground = PdfColor.fromInt(0xFFE9F0FA);
final PdfColor _noteText = PdfColor.fromInt(0xFF475569);

/// Nama file untuk PDF boarding pass.
String boardingPassFileName(Booking booking) {
  return 'boarding-pass-${booking.code}.pdf';
}

/// Membuat satu PDF berisi boarding pass, satu halaman per penumpang.
Future<Uint8List> buildBoardingPassPdf(
  Booking booking,
  List<Passenger> passengers,
) async {
  final doc = pw.Document(
    title: 'E-Boarding Pass ${booking.code}',
    author: 'Mee-Flight',
  );

  pw.Widget field(String label, String value) {
    return pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(fontSize: 10, color: _grey),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 12,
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
      padding: const pw.EdgeInsets.symmetric(vertical: 12),
      child: pw.Divider(
        color: _dotted,
        thickness: 0.8,
        height: 1,
        borderStyle: pw.BorderStyle.dotted,
      ),
    );
  }

  pw.Widget whiteText(String text, double size, {bool bold = false}) {
    return pw.Text(
      text,
      style: pw.TextStyle(
        fontSize: size,
        color: PdfColors.white,
        fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
      ),
    );
  }

  for (final passenger in passengers) {
    final seat = (passenger.seat == null || passenger.seat!.isEmpty)
        ? '-'
        : passenger.seat!;

    // Isi QR: ringkas, cukup untuk dipindai petugas (data contoh).
    final qrData = 'MEEFLIGHT|${booking.code}|${booking.flightNumber}|'
        '${booking.fromCode}-${booking.toCode}|${passenger.name}|$seat';

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(28),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _border, width: 0.8),
                  borderRadius: pw.BorderRadius.circular(10),
                ),
                child: pw.ClipRRect(
                  horizontalRadius: 10,
                  verticalRadius: 10,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      // Kepala biru
                      pw.Container(
                        width: double.infinity,
                        color: _blue,
                        padding: const pw.EdgeInsets.fromLTRB(18, 14, 18, 16),
                        child: pw.Column(
                          children: [
                            pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              children: [
                                whiteText(
                                  '${booking.airline} - ${booking.flightNumber}',
                                  11,
                                  bold: true,
                                ),
                                whiteText(booking.travelClass, 11, bold: true),
                              ],
                            ),
                            pw.SizedBox(height: 12),
                            pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              children: [
                                whiteText(booking.fromCode, 30, bold: true),
                                whiteText('>>>>>>', 14),
                                whiteText(booking.toCode, 30, bold: true),
                              ],
                            ),
                            pw.SizedBox(height: 4),
                            pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              children: [
                                whiteText(
                                  '${booking.fromCity} - ${booking.departTime}',
                                  10.5,
                                ),
                                whiteText(
                                  '${booking.toCity} - ${booking.arriveTime}',
                                  10.5,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Badan putih
                      pw.Padding(
                        padding: const pw.EdgeInsets.fromLTRB(18, 16, 18, 16),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Row(
                              mainAxisAlignment:
                                  pw.MainAxisAlignment.spaceBetween,
                              children: [
                                pw.Text(
                                  'Penumpang',
                                  style: pw.TextStyle(
                                    fontSize: 11,
                                    color: _grey,
                                  ),
                                ),
                                pw.Text(
                                  passenger.name,
                                  style: pw.TextStyle(
                                    fontSize: 12,
                                    fontWeight: pw.FontWeight.bold,
                                    color: _navy,
                                  ),
                                ),
                              ],
                            ),
                            pw.SizedBox(height: 16),
                            pw.Row(
                              children: [
                                field('Gate', booking.gate),
                                field('Kursi', seat),
                                field('Boarding', booking.boardingTime),
                              ],
                            ),
                            pw.SizedBox(height: 12),
                            pw.Row(
                              children: [
                                field('Tanggal', booking.dateLabel),
                                field('Terminal', booking.terminal),
                                field('Grup', booking.boardingGroup),
                              ],
                            ),
                            dottedLine(),
                            pw.Center(
                              child: pw.BarcodeWidget(
                                barcode: pw.Barcode.qrCode(),
                                data: qrData,
                                width: 130,
                                height: 130,
                                color: _navy,
                              ),
                            ),
                            pw.SizedBox(height: 8),
                            pw.Center(
                              child: pw.Text(
                                'Kode: ${booking.code}',
                                style: pw.TextStyle(
                                  fontSize: 11,
                                  color: _grey,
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
                    'Tunjukkan boarding pass ini di gate. Harap tiba '
                    'sebelum waktu boarding.',
                    style: pw.TextStyle(fontSize: 9.5, color: _noteText),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  return doc.save();
}