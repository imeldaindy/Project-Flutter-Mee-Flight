import '../core/date_text.dart';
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
  final String title;
  final String location;
  final String timeLabel;
  final String note;
  final AssistanceStatus status;

  const AssistanceRequest({
    required this.title,
    required this.location,
    required this.timeLabel,
    required this.status,
    this.note = '',
  });

  /// Bagian sebelum koma, misalnya "Terminal 2".
  String get terminal => location.split(',').first.trim();
}

/// Daftar permintaan (sementara di memori aplikasi).
/// Yang terbaru ada di paling atas. Data awal sesuai desain.
final List<AssistanceRequest> assistanceRequests = [
  const AssistanceRequest(
    title: 'Kursi roda',
    location: 'Terminal 2',
    timeLabel: '12 Nov, 18:10',
    status: AssistanceStatus.processing,
  ),
  const AssistanceRequest(
    title: 'Bantuan Lansia',
    location: 'Terminal 1',
    timeLabel: '02 Okt, 06:30',
    status: AssistanceStatus.done,
  ),
  const AssistanceRequest(
    title: 'Pendamping anak',
    location: 'Terminal 2',
    timeLabel: '15 Sep, 13:00',
    status: AssistanceStatus.done,
  ),
];

void addAssistanceRequest({
  required AssistanceType type,
  required String location,
  String note = '',
}) {
  assistanceRequests.insert(
    0,
    AssistanceRequest(
      title: type.title,
      location: location,
      timeLabel: formatShortDateTimeId(DateTime.now()),
      status: AssistanceStatus.processing,
      note: note,
    ),
  );

  addNotification(
    title: 'Permintaan bantuan terkirim',
    message: '${type.title} di $location sedang diproses.',
    type: NotificationType.assistance,
  );
}