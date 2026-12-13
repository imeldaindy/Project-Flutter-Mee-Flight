import '../core/api_client.dart';

/// Meminta kode reset dikirim ke email.
Future<void> requestPasswordReset({required String email}) async {
  await ApiClient.post('/password/forgot', {'email': email});
}

/// Mengganti kata sandi memakai kode 6 digit.
Future<void> resetPassword({
  required String email,
  required String code,
  required String password,
}) async {
  await ApiClient.post('/password/reset', {
    'email': email,
    'code': code,
    'password': password,
    'password_confirmation': password,
  });
}