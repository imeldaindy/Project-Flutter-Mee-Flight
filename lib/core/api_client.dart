import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// File yang diunggah lewat [ApiClient.postMultipart].
class ApiFile {
  final String name;
  final Uint8List bytes;

  /// Nama kolom di server. "attachments[]" artinya larik "attachments".
  final String field;

  const ApiFile({
    required this.name,
    required this.bytes,
    this.field = 'attachments[]',
  });
}

class ApiClient {
  static Future<Map<String, dynamic>> get(String path, {String? token}) {
    return _send('GET', path, null, token);
  }

  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body, {
    String? token,
  }) {
    return _send('POST', path, body, token);
  }

  /// Mengirim formulir beserta file (multipart).
  static Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    required List<ApiFile> files,
    String? token,
  }) async {
    final uri = Uri.parse('$apiBaseUrl$path');

    final request = http.MultipartRequest('POST', uri);
    request.headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';

    request.fields.addAll(fields);

    for (final file in files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          file.field,
          file.bytes,
          filename: file.name,
        ),
      );
    }

    http.Response response;

    try {
      final streamed =
          await request.send().timeout(const Duration(seconds: 60));
      response = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw const ApiException(
        'Server tidak merespons. Coba lagi sebentar.',
      );
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke server. '
        'Pastikan backend berjalan (php artisan serve).',
      );
    }

    return _handle(response);
  }

  static Future<Map<String, dynamic>> _send(
    String method,
    String path,
    Map<String, dynamic>? body,
    String? token,
  ) async {
    final uri = Uri.parse('$apiBaseUrl$path');

    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    http.Response response;

    try {
      if (method == 'GET') {
        response = await http
            .get(uri, headers: headers)
            .timeout(const Duration(seconds: 15));
      } else {
        response = await http
            .post(uri, headers: headers, body: jsonEncode(body ?? {}))
            .timeout(const Duration(seconds: 15));
      }
    } on TimeoutException {
      throw const ApiException(
        'Server tidak merespons. Coba lagi sebentar.',
      );
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke server. '
        'Pastikan backend berjalan (php artisan serve).',
      );
    }

    return _handle(response);
  }

  static Map<String, dynamic> _handle(http.Response response) {
    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) data = decoded;
    } catch (_) {
      // Isi bukan JSON; data dibiarkan kosong.
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    }

    throw ApiException(
      _errorMessage(data, response.statusCode),
      statusCode: response.statusCode,
    );
  }

  static String _errorMessage(Map<String, dynamic> data, int status) {
    final errors = data['errors'];

    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      return first.toString();
    }

    if (status == 401) return 'Sesi berakhir. Silakan masuk lagi.';
    if (status >= 500) return 'Terjadi kesalahan di server ($status).';

    final message = data['message'];
    if (message is String && message.isNotEmpty) return message;

    return 'Permintaan gagal ($status).';
  }
}