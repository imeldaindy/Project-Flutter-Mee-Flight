import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import '../core/date_text.dart';
import 'auth_store.dart';

enum NotificationType { flight, assistance, complaint }

class AppNotification {
  /// Terisi untuk notifikasi dari server; kosong untuk yang dibuat di aplikasi.
  final int? serverId;
  final String title;
  final String message;
  final DateTime createdAt;
  final NotificationType type;
  bool read;

  AppNotification({
    this.serverId,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.type,
    this.read = false,
  });
}

/// Daftar notifikasi. Yang terbaru ada di paling atas.
/// Notifikasi dari server dimuat lewat [loadServerNotifications].
final List<AppNotification> notifications = [];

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

NotificationType _typeFrom(String? value) {
  switch (value) {
    case 'assistance':
      return NotificationType.assistance;
    case 'complaint':
      return NotificationType.complaint;
    default:
      return NotificationType.flight;
  }
}

/// Mengambil notifikasi dari server dan menggabungkannya dengan
/// notifikasi yang dibuat di aplikasi. Gagal terhubung tidak melempar error.
Future<void> loadServerNotifications() async {
  final token = authToken;
  if (token == null) return;

  try {
    final data = await ApiClient.get('/notifications', token: token);
    final list = data['notifications'] as List<dynamic>? ?? [];

    final fromServer = list.map((raw) {
      final json = raw as Map<String, dynamic>;

      return AppNotification(
        serverId: json['id'] as int?,
        title: (json['title'] ?? '').toString(),
        message: (json['message'] ?? '').toString(),
        createdAt: DateTime.parse(json['created_at'].toString()).toLocal(),
        type: _typeFrom(json['type']?.toString()),
        read: json['read'] == true,
      );
    }).toList();

    notifications.removeWhere((item) => item.serverId != null);
    notifications.addAll(fromServer);
    notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notificationsChanged.value++;
  } catch (_) {
    // Gagal memuat: tetap memakai daftar yang ada.
  }
}

Future<void> _postQuietly(String path) async {
  final token = authToken;
  if (token == null) return;

  try {
    await ApiClient.post(path, {}, token: token);
  } catch (_) {
    // Tanda baca di server menyusul saat berikutnya.
  }
}

void markNotificationRead(AppNotification item) {
  if (item.read) return;

  item.read = true;
  notificationsChanged.value++;

  final id = item.serverId;
  if (id != null) unawaited(_postQuietly('/notifications/$id/read'));
}

void markAllNotificationsRead() {
  for (final item in notifications) {
    item.read = true;
  }
  notificationsChanged.value++;

  unawaited(_postQuietly('/notifications/read-all'));
}

/// Mengosongkan daftar saat keluar dari akun.
void clearNotifications() {
  notifications.clear();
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