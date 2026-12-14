import '../core/api_client.dart';
import '../core/date_text.dart';
import 'auth_store.dart';
import 'notification_store.dart';

enum AssistanceStatus { processing, done }

class AssistanceType {
  final String label;
  final String title;

  const AssistanceType(this.label, this.title);
}

const List<AssistanceType> assistanceTypes = [
  AssistanceType('Kursi Roda', 'Kursi roda'),
  AssistanceType('Lansia', 'Bantuan Lansia'),
  AssistanceType('Ibu hamil', 'Bantuan Ibu hamil'),
  AssistanceType('Anak tanpa pendamping', 'Pendamping anak'),
  AssistanceType('Disabilitas', 'Bantuan Disabilitas'),
  AssistanceType('Lainnya', 'Bantuan lainnya'),
];

class AssistanceRequest {
  final int? id;
  final String title;
  final String location;
  final String timeLabel;
  final String note;
  final AssistanceStatus status;

  const AssistanceRequest({
    this.id,
    required this.title,
    required this.location,
    required this.timeLabel,
    required this.status,
    this.note = '',
  });

  factory AssistanceRequest.fromJson(Map<String, dynamic> json) {
    return AssistanceRequest(
      id: json['id'] as int?,
      title: json['title'].toString(),
      location: json['location'].toString(),
      note: (json['note'] ?? '').toString(),
      status: json['status'] == 'done'
          ? AssistanceStatus.done
          : AssistanceStatus.processing,
      timeLabel: formatShortDateTimeId(_wib(json['created_at'].toString())),
    );
  }

  /// Bagian sebelum koma, misalnya "Terminal 2".
  String get terminal => location.split(',').first.trim();
}

/// Server mengirim waktu berzona +07:00. Diubah supaya jam yang tampil
/// selalu WIB, apa pun zona waktu perangkatnya.
DateTime _wib(String iso) {
  return DateTime.parse(iso).toUtc().add(const Duration(hours: 7));
}

/// Daftar permintaan milik akun yang sedang masuk (dari server).
/// Yang terbaru ada di paling atas.
final List<AssistanceRequest> assistanceRequests = [];

String _requireToken() {
  final token = authToken;

  if (token == null) {
    throw const ApiException('Sesi berakhir. Silakan masuk lagi.');
  }

  return token;
}

/// Mengambil daftar permintaan dari server.
Future<void> loadAssistanceRequests() async {
  final data = await ApiClient.get(
    '/assistance-requests',
    token: _requireToken(),
  );

  final list = data['requests'] as List<dynamic>? ?? [];

  assistanceRequests
    ..clear()
    ..addAll(
      list.map(
        (item) => AssistanceRequest.fromJson(item as Map<String, dynamic>),
      ),
    );
}

/// Mengirim permintaan baru ke server.
Future<AssistanceRequest> submitAssistanceRequest({
  required AssistanceType type,
  required String location,
  String note = '',
}) async {
  final data = await ApiClient.post(
    '/assistance-requests',
    {
      'title': type.title,
      'location': location,
      'note': note,
    },
    token: _requireToken(),
  );

  final request = AssistanceRequest.fromJson(
    data['assistance'] as Map<String, dynamic>,
  );

  assistanceRequests.insert(0, request);

  addNotification(
    title: 'Permintaan bantuan terkirim',
    message: '${type.title} di $location sedang diproses.',
    type: NotificationType.assistance,
  );

  return request;
}

/// Mengosongkan daftar saat keluar dari akun.
void clearAssistanceRequests() {
  assistanceRequests.clear();
}