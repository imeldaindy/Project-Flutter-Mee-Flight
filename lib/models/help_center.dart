import 'dart:typed_data';

import '../core/date_text.dart';
import 'notification_store.dart';

enum ComplaintStatus { processing, done }

class FaqItem {
  final String question;
  final String answer;

  const FaqItem(this.question, this.answer);
}

const List<FaqItem> faqItems = [
  FaqItem(
    'Bagaimana cara check-in online?',
    'Buka Home, pilih Check-in, lalu pilih penerbangan dan kursi. '
        'Atur bagasi, lalu konfirmasi. E-boarding pass langsung tersedia '
        'setelah check-in berhasil.',
  ),
  FaqItem(
    'Berapa batas waktu check-in?',
    'Check-in online dibuka 24 jam sebelum keberangkatan dan ditutup '
        '1 jam sebelum keberangkatan. Batas ini bisa berbeda tiap '
        'maskapai, jadi cek juga di Detail Penerbangan.',
  ),
  FaqItem(
    'Bagaimana jika bagasi hilang?',
    'Segera laporkan ke petugas bagasi di terminal kedatangan, lalu '
        'ajukan keluhan lewat tombol di bawah dengan nomor booking dan '
        'ciri-ciri bagasimu.',
  ),
];

const List<String> complaintCategories = [
  'Bagasi',
  'Check-in',
  'Pembayaran',
  'Bantuan khusus',
  'Aplikasi',
  'Lainnya',
];

/// File lampiran keluhan. Isinya disimpan sebagai byte di memori
/// (belum diunggah ke server).
class ComplaintAttachment {
  final String name;
  final Uint8List bytes;

  const ComplaintAttachment({required this.name, required this.bytes});

  int get sizeBytes => bytes.length;

  bool get isImage {
    final lower = name.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png');
  }
}

class ComplaintTicket {
  final String code;
  final String title;
  final String category;
  final String bookingCode;
  final String description;
  final String dateLabel;
  final ComplaintStatus status;
  final List<ComplaintAttachment> attachments;

  const ComplaintTicket({
    required this.code,
    required this.title,
    required this.category,
    required this.dateLabel,
    required this.status,
    this.bookingCode = '',
    this.description = '',
    this.attachments = const [],
  });
}

/// Daftar tiket keluhan (sementara di memori aplikasi).
/// Yang terbaru ada di paling atas. Data awal sesuai desain.
final List<ComplaintTicket> complaintTickets = [
  const ComplaintTicket(
    code: 'HC-0021',
    title: 'Bagasi terlambat',
    category: 'Bagasi',
    dateLabel: '10 Nov',
    status: ComplaintStatus.processing,
  ),
];

int _lastTicketNumber = 21;

void addComplaintTicket({
  required String category,
  required String title,
  String bookingCode = '',
  String description = '',
  List<ComplaintAttachment> attachments = const [],
}) {
  _lastTicketNumber++;

  final code = 'HC-${_lastTicketNumber.toString().padLeft(4, '0')}';

  complaintTickets.insert(
    0,
    ComplaintTicket(
      code: code,
      title: title,
      category: category,
      bookingCode: bookingCode,
      description: description,
      dateLabel: formatShortDateId(DateTime.now()),
      status: ComplaintStatus.processing,
      attachments: List.unmodifiable(attachments),
    ),
  );

  addNotification(
    title: 'Keluhan diterima',
    message: '#$code $title sedang diproses.',
    type: NotificationType.complaint,
  );
}