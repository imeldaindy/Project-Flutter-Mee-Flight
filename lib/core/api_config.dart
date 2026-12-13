import 'package:flutter/foundation.dart';

/// Isi dengan alamat API kalau memakai HP asli,
/// misalnya 'http://192.168.1.10:8000/api' (IP laptop, satu Wi-Fi).
/// Biarkan kosong untuk Chrome dan emulator.
const String _physicalDeviceUrl = '';

/// Alamat API Laravel.
/// - Chrome / desktop: 127.0.0.1
/// - Emulator Android: 10.0.2.2 (alamat laptop dari dalam emulator)
String get apiBaseUrl {
  if (_physicalDeviceUrl.isNotEmpty) return _physicalDeviceUrl;
  if (kIsWeb) return 'http://127.0.0.1:8000/api';
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000/api';
  }
  return 'http://127.0.0.1:8000/api';
}