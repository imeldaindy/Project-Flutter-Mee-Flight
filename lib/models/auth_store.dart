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

/// Token login (sementara di memori aplikasi).
String? authToken;

bool get isLoggedIn => authToken != null;

void _applyUser(Map<String, dynamic> user) {
  userProfile.name = (user['name'] ?? '').toString();
  userProfile.email = (user['email'] ?? '').toString();
  userProfile.phone = (user['phone'] ?? '').toString();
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

  authToken = data['token'] as String;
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
  }
}