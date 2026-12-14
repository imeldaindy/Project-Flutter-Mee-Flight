import '../core/api_client.dart';
import 'auth_store.dart';
import 'booking.dart';
import 'payment.dart';

String _requireToken() {
  final token = authToken;

  if (token == null) {
    throw const ApiException('Sesi berakhir. Silakan masuk lagi.');
  }

  return token;
}

/// Membuat pembayaran di server dan mengembalikan struknya.
/// Nominal dihitung server dari total tambahan bagasi (kg).
Future<PaymentReceipt> createPayment(
  Booking booking, {
  String method = 'QRIS',
}) async {
  final token = _requireToken();
  final bookingId = booking.id;

  if (bookingId == null) {
    throw const ApiException('Pemesanan ini belum tersimpan di server.');
  }

  final passengerIds = booking.selectedPassengers
      .map((passenger) => passenger.id)
      .whereType<int>()
      .toList();

  if (passengerIds.isEmpty) {
    throw const ApiException('Penumpang belum tersimpan di server.');
  }

  final data = await ApiClient.post(
    '/payments',
    {
      'booking_id': bookingId,
      'method': method,
      'extra_kg': booking.totalExtraKg,
      'passenger_ids': passengerIds,
    },
    token: token,
  );

  return PaymentReceipt.fromJson(data['payment'] as Map<String, dynamic>);
}

/// Daftar struk milik akun yang sedang masuk (terbaru di atas).
/// Belum dipakai layar mana pun; disiapkan untuk riwayat pembayaran.
Future<List<PaymentReceipt>> fetchPayments() async {
  final data = await ApiClient.get('/payments', token: _requireToken());
  final list = data['payments'] as List<dynamic>? ?? [];

  return list
      .map((item) => PaymentReceipt.fromJson(item as Map<String, dynamic>))
      .toList();
}