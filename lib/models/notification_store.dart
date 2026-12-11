import 'package:flutter/foundation.dart';

import '../core/date_text.dart';

enum NotificationType { flight, assistance, complaint }

class AppNotification {
  final String title;
  final String message;
  final DateTime createdAt;
  final NotificationType type;
  bool read;

  AppNotification({
    required this.title,
    required this.message,
    required this.createdAt,
    required this.type,
    this.read = false,
  });
}

/// Daftar notifikasi (sementara di memori aplikasi).
/// Yang terbaru ada di paling atas. Nanti diganti notifikasi dari server.
final List<AppNotification> notifications = [
  AppNotification(
    title: 'Check-in dibuka',
    message:
        'Check-in GA 315 SUB → CGK sudah dibuka. Ketuk kartu penerbangan di Home untuk mulai.',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    type: NotificationType.flight,
  ),
];

/// Dinaikkan setiap kali daftar berubah, supaya layar yang
/// menampilkannya (lonceng di Home, layar Notifikasi) ikut diperbarui.
final ValueNotifier<int> notificationsChanged = ValueNotifier<int>(0);

int unreadNotificationCount() {
  return notifications.where((item) => !item.read).length;
}

void addNotification({
  required String title,
  required String message,
  required NotificationType type,
}) {
  notifications.insert(
    0,
    AppNotification(
      title: title,
      message: message,
      createdAt: DateTime.now(),
      type: type,
    ),
  );
  notificationsChanged.value++;
}

void markNotificationRead(AppNotification item) {
  if (item.read) return;

  item.read = true;
  notificationsChanged.value++;
}

void markAllNotificationsRead() {
  for (final item in notifications) {
    item.read = true;
  }
  notificationsChanged.value++;
}

/// Contoh hasil: "Baru saja", "5 menit lalu", "2 jam lalu", "12 Nov, 18:10".
String notificationTimeText(DateTime time) {
  final diff = DateTime.now().difference(time);

  if (diff.inMinutes < 1) return 'Baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';

  return formatShortDateTimeId(time);
}