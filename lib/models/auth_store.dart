import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import 'user_profile.dart';

/// Data akun dari layar Daftar, dibawa ke layar Data Diri.
class RegistrationData {
  final String name;
  final String email;
  final String phone;
  final String password;

  const RegistrationData({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });
}

const String _tokenKey = 'auth_token';

/// Token login. Disalin juga ke penyimpanan HP supaya bisa masuk otomatis.
String? authToken;

bool get isLoggedIn => authToken != null;

void _applyUser(Map<String, dynamic> user) {
  userProfile.name = (user['name'] ?? '').toString();
  userProfile.email = (user['email'] ?? '').toString();
  userProfile.phone = (user['phone'] ?? '').toString();
}

Future<void> _saveToken(String token) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  } catch (_) {
    // Gagal menyimpan tidak menghalangi masuk; hanya tidak otomatis.
  }
}

Future<void> _clearToken() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  } catch (_) {}
}

/// Mengecek apakah email dan telepon masih tersedia.
/// Melempar [ApiException] kalau sudah dipakai.
Future<void> checkAccountAvailable({
  required String email,
  required String phone,
}) async {
  await ApiClient.post('/register/check', {
    'email': email,
    'phone': phone,
  });
}

/// Membuat akun di server. [birthDate] berformat yyyy-MM-dd.
Future<void> registerAccount({
  required RegistrationData account,
  required String idName,
  required String idNumber,
  required String birthDate,
  required String nationality,
}) async {
  await ApiClient.post('/register', {
    'name': account.name,
    'email': account.email,
    'phone': account.phone,
    'password': account.password,
    'password_confirmation': account.password,
    'id_name': idName,
    'id_number': idNumber,
    'birth_date': birthDate,
    'nationality': nationality,
  });
}

Future<void> loginAccount({
  required String email,
  required String password,
}) async {
  final data = await ApiClient.post('/login', {
    'email': email,
    'password': password,
  });

  final token = data['token'] as String;
  authToken = token;
  _applyUser(data['user'] as Map<String, dynamic>);
  await _saveToken(token);
}

/// Login otomatis: memakai token yang tersimpan di HP.
/// Mengembalikan true kalau token masih berlaku.
Future<bool> restoreSession() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_tokenKey);
    if (saved == null || saved.isEmpty) return false;

    final data = await ApiClient.get('/me', token: saved);

    authToken = saved;
    _applyUser(data['user'] as Map<String, dynamic>);
    return true;
  } on ApiException catch (e) {
    // Token ditolak server (kedaluwarsa atau sudah dihapus): buang.
    // Kalau hanya gagal terhubung, token dibiarkan untuk dicoba lagi nanti.
    if (e.statusCode == 401) await _clearToken();
    return false;
  } catch (_) {
    return false;
  }
}

/// Menyimpan perubahan profil ke server.
Future<void> updateProfile({
  required String name,
  required String email,
  required String phone,
}) async {
  final token = authToken;
  if (token == null) {
    throw const ApiException('Sesi berakhir. Silakan masuk lagi.');
  }

  final data = await ApiClient.post(
    '/profile',
    {
      'name': name,
      'email': email,
      'phone': phone,
    },
    token: token,
  );

  _applyUser(data['user'] as Map<String, dynamic>);
}

Future<void> logoutAccount() async {
  final token = authToken;

  try {
    if (token != null) {
      await ApiClient.post('/logout', {}, token: token);
    }
  } on ApiException {
    // Gagal menghubungi server tidak menahan pengguna untuk keluar.
  } finally {
    authToken = null;
    await _clearToken();
  }
}