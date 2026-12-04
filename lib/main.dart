import 'package:device_preview/device_preview.dart';
import 'package:device_preview/presets.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';
import 'app.dart';

void main() {
  // Simulasi bingkai HP hanya aktif saat dijalankan di browser (debug).
  DevicePreview.enable(enabled: kIsWeb && !kReleaseMode);

  // Langsung tampilkan bingkai HP tanpa perlu membuka DevTools.
  DevicePreview.maybeController?.applyPreset(DevicePresets.iPhone16);

  runApp(const MeeFlightApp());
}