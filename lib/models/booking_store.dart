import 'package:flutter/foundation.dart';

import '../core/api_client.dart';
import 'auth_store.dart';
import 'booking.dart';
import 'notification_store.dart';

/// Daftar pemesanan milik pengguna yang sedang masuk (dari server).
/// Yang terbaru ada di paling atas.
final List<Booking> myBookings = [];

/// Dinaikkan setiap kali daftar berubah, supaya layar yang menampilkan
/// daftar (misalnya Penerbangan Saya) ikut diperbarui.
final ValueNotifier<int> bookingsChanged = ValueNotifier<int>(0);

String _requireToken() {
  final token = authToken;

  if (token == null) {
    throw const ApiException('Sesi berakhir. Silakan masuk lagi.');
  }

  return token;
}

int _requireBookingId(Booking booking) {
  final id = booking.id;

  if (id == null) {
    throw const ApiException('Pemesanan ini belum tersimpan di server.');
  }

  return id;
}

Future<List<Booking>> _fetchBookings(String token) async {
  final data = await ApiClient.get('/bookings', token: token);
  final list = data['bookings'] as List<dynamic>? ?? [];

  return list
      .map((item) => Booking.fromJson(item as Map<String, dynamic>))
      .toList();
}

/// Mengambil daftar pemesanan dari server. Akun yang belum punya
/// pemesanan otomatis mendapat contoh.
Future<void> loadBookings() async {
  final token = authToken;
  if (token == null) return;

  var items = await _fetchBookings(token);

  if (items.isEmpty) {
    await ApiClient.post('/bookings/sample', {}, token: token);
    items = await _fetchBookings(token);
  }

  myBookings
    ..clear()
    ..addAll(items);
  bookingsChanged.value++;
}

/// Mengosongkan daftar saat keluar dari akun.
void clearBookings() {
  myBookings.clear();
  bookingsChanged.value++;
}

/// Kata terakhir dari nama lengkap, misalnya "Geo Rasendria" -> "Rasendria".
String lastNameOf(String fullName) {
  final parts = fullName
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();

  return parts.isEmpty ? '' : parts.last;
}

/// Mencari pemesanan yang cocok dengan maskapai, kode booking, dan
/// nama belakang salah satu penumpang. Huruf besar/kecil diabaikan.
Booking? findBooking({
  required String airline,
  required String code,
  required String lastName,
}) {
  final wantedCode = code.trim().toUpperCase();
  final wantedName = lastName.trim().toLowerCase();

  for (final booking in myBookings) {
    if (booking.airline != airline) continue;
    if (booking.code.toUpperCase() != wantedCode) continue;

    for (final passenger in booking.passengers) {
      if (lastNameOf(passenger.name).toLowerCase() == wantedName) {
        return booking;
      }
    }
  }

  return null;
}

bool bookingExists({required String airline, required String code}) {
  final wantedCode = code.trim().toUpperCase();

  return myBookings.any(
    (booking) =>
        booking.airline == airline &&
        booking.code.toUpperCase() == wantedCode,
  );
}

String _two(int value) => value.toString().padLeft(2, '0');

/// Menyimpan penerbangan baru ke server, lalu menambahkannya ke daftar.
/// [draft] berisi data dari formulir; yang dikembalikan adalah data dari server.
Future<Booking> addBooking(
  Booking draft, {
  required DateTime departure,
}) async {
  final token = _requireToken();

  final data = await ApiClient.post(
    '/bookings',
    {
      'airline': draft.airline,
      'code': draft.code,
      'flight_number': draft.flightNumber,
      'from_code': draft.fromCode,
      'from_name': draft.fromName,
      'from_city': draft.fromCity,
      'to_code': draft.toCode,
      'to_name': draft.toName,
      'to_city': draft.toCity,
      'flight_date':
          '${departure.year}-${_two(departure.month)}-${_two(departure.day)}',
      'depart_time': draft.departTime,
      'arrive_time': draft.arriveTime,
      'duration': draft.duration,
      'boarding_time': draft.boardingTime,
      'passenger_name': draft.passengers.first.name,
    },
    token: token,
  );

  final booking = Booking.fromJson(data['booking'] as Map<String, dynamic>);

  myBookings.insert(0, booking);
  bookingsChanged.value++;

  final route =
      '${booking.flightNumber} ${booking.fromCode} → ${booking.toCode}';

  switch (booking.status) {
    case TripStatus.checkInOpen:
      addNotification(
        title: 'Check-in dibuka',
        message: 'Check-in $route sudah dibuka. Kamu bisa mulai sekarang.',
        type: NotificationType.flight,
      );
      break;
    case TripStatus.notOpen:
      addNotification(
        title: 'Penerbangan ditambahkan',
        message:
            '$route berhasil ditambahkan. Check-in dibuka 24 jam sebelum keberangkatan.',
        type: NotificationType.flight,
      );
      break;
    case TripStatus.finished:
      addNotification(
        title: 'Penerbangan ditambahkan',
        message: '$route berhasil ditambahkan ke riwayat.',
        type: NotificationType.flight,
      );
      break;
  }

  return booking;
}

/// Menyimpan penumpang baru ke server dan menambahkannya ke pemesanan.
Future<Passenger> addPassengerToBooking(
  Booking booking,
  Passenger draft,
) async {
  final token = _requireToken();
  final bookingId = _requireBookingId(booking);

  final data = await ApiClient.post(
    '/bookings/$bookingId/passengers',
    {
      'name': draft.name,
      'category': draft.category,
      'id_type': draft.idType,
      'id_number': draft.idNumber,
      'birth_date': birthDateToApi(draft.birthDate),
    },
    token: token,
  );

  final passenger =
      Passenger.fromJson(data['passenger'] as Map<String, dynamic>);

  booking.passengers.add(passenger);
  bookingsChanged.value++;

  return passenger;
}

/// Menyimpan kelengkapan data penumpang (jenis, nomor identitas, tanggal lahir).
Future<void> updatePassengerData(
  Passenger passenger, {
  required String idType,
  required String idNumber,
  required String birthDate,
}) async {
  final token = _requireToken();
  final passengerId = passenger.id;

  if (passengerId == null) {
    throw const ApiException('Penumpang ini belum tersimpan di server.');
  }

  await ApiClient.post(
    '/passengers/$passengerId',
    {
      'id_type': idType,
      'id_number': idNumber,
      'birth_date': birthDateToApi(birthDate),
    },
    token: token,
  );

  passenger.idType = idType;
  passenger.idNumber = idNumber;
  passenger.birthDate = birthDate;
  bookingsChanged.value++;
}

/// Isi kiriman kursi dan bagasi untuk penumpang yang dipilih.
Map<String, dynamic> _seatingPayload(Booking booking) {
  return {
    'passengers': [
      for (final passenger in booking.selectedPassengers)
        {
          'id': passenger.id,
          'seat': passenger.seat,
          'extra_baggage_kg': passenger.extraBaggageKg,
        },
    ],
  };
}

/// Mengambil kursi terisi terbaru untuk penerbangan ini dari server.
Future<void> refreshOccupiedSeats(Booking booking) async {
  final token = _requireToken();
  final bookingId = _requireBookingId(booking);

  final data = await ApiClient.get(
    '/bookings/$bookingId/seats',
    token: token,
  );

  booking.occupiedSeats = (data['occupied_seats'] as List<dynamic>? ?? [])
      .map((seat) => seat.toString())
      .toSet();
}

/// Mengecek ke server apakah kursi pilihan masih tersedia (belum disimpan).
Future<void> verifySeats(Booking booking) async {
  final token = _requireToken();
  final bookingId = _requireBookingId(booking);

  await ApiClient.post(
    '/bookings/$bookingId/seats/check',
    _seatingPayload(booking),
    token: token,
  );
}

/// Menyimpan kursi, bagasi tambahan, dan status check-in ke server.
Future<void> submitCheckIn(Booking booking) async {
  final token = _requireToken();
  final bookingId = _requireBookingId(booking);

  await ApiClient.post(
    '/bookings/$bookingId/checkin',
    _seatingPayload(booking),
    token: token,
  );

  for (final passenger in booking.selectedPassengers) {
    passenger.checkedIn = true;
  }
  bookingsChanged.value++;

  addNotification(
    title: 'Check-in berhasil',
    message:
        'Check-in ${booking.flightNumber} ${booking.fromCode} → ${booking.toCode} selesai. Boarding pass sudah siap.',
    type: NotificationType.flight,
  );
}