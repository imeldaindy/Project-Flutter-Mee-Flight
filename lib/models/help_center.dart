import 'dart:typed_data';

import '../core/api_client.dart';
import '../core/date_text.dart';
import 'auth_store.dart';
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

/// File yang dipilih di formulir sebelum diunggah (isinya dalam byte).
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

/// Keterangan lampiran yang sudah tersimpan di server.
class ComplaintAttachmentInfo {
  final String name;
  final int sizeBytes;

  const ComplaintAttachmentInfo({
    required this.name,
    required this.sizeBytes,
  });

  factory ComplaintAttachmentInfo.fromJson(Map<String, dynamic> json) {
    return ComplaintAttachmentInfo(
      name: json['name'].toString(),
      sizeBytes: (json['size'] as num?)?.toInt() ?? 0,
    );
  }
}

class ComplaintTicket {
  final int? id;
  final String code;
  final String title;
  final String category;
  final String bookingCode;
  final String description;
  final String dateLabel;
  final ComplaintStatus status;
  final List<ComplaintAttachmentInfo> attachments;

  const ComplaintTicket({
    this.id,
    required this.code,
    required this.title,
    required this.category,
    required this.dateLabel,
    required this.status,
    this.bookingCode = '',
    this.description = '',
    this.attachments = const [],
  });

  factory ComplaintTicket.fromJson(Map<String, dynamic> json) {
    final created = DateTime.parse(json['created_at'].toString())
        .toUtc()
        .add(const Duration(hours: 7));

    final files = (json['attachments'] as List<dynamic>? ?? [])
        .map(
          (item) => ComplaintAttachmentInfo.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();

    return ComplaintTicket(
      id: json['id'] as int?,
      code: json['code'].toString(),
      title: json['title'].toString(),
      category: json['category'].toString(),
      bookingCode: (json['booking_code'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      dateLabel: formatShortDateId(created),
      status: json['status'] == 'done'
          ? ComplaintStatus.done
          : ComplaintStatus.processing,
      attachments: files,
    );
  }
}

/// Daftar tiket keluhan milik akun yang sedang masuk (dari server).
/// Yang terbaru ada di paling atas.
final List<ComplaintTicket> complaintTickets = [];

String _requireToken() {
  final token = authToken;

  if (token == null) {
    throw const ApiException('Sesi berakhir. Silakan masuk lagi.');
  }

  return token;
}

/// Mengambil daftar tiket dari server.
Future<void> loadComplaintTickets() async {
  final data = await ApiClient.get('/complaints', token: _requireToken());
  final list = data['tickets'] as List<dynamic>? ?? [];

  complaintTickets
    ..clear()
    ..addAll(
      list.map(
        (item) => ComplaintTicket.fromJson(item as Map<String, dynamic>),
      ),
    );
}

/// Mengirim keluhan baru beserta lampirannya ke server.
Future<ComplaintTicket> submitComplaintTicket({
  required String category,
  required String title,
  String bookingCode = '',
  String description = '',
  List<ComplaintAttachment> attachments = const [],
}) async {
  final data = await ApiClient.postMultipart(
    '/complaints',
    fields: {
      'category': category,
      'title': title,
      'booking_code': bookingCode,
      'description': description,
    },
    files: [
      for (final file in attachments)
        ApiFile(name: file.name, bytes: file.bytes),
    ],
    token: _requireToken(),
  );

  final ticket = ComplaintTicket.fromJson(
    data['ticket'] as Map<String, dynamic>,
  );

  complaintTickets.insert(0, ticket);

  addNotification(
    title: 'Keluhan diterima',
    message: '#${ticket.code} $title sedang diproses.',
    type: NotificationType.complaint,
  );

  return ticket;
}

/// Mengosongkan daftar saat keluar dari akun.
void clearComplaintTickets() {
  complaintTickets.clear();
}