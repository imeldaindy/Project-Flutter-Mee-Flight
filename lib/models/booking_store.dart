import 'package:flutter/foundation.dart';

import 'booking.dart';
import 'notification_store.dart';

/// Daftar pemesanan milik pengguna (sementara di memori aplikasi).
/// Yang terbaru ada di paling atas. Nanti diganti data dari API.
final List<Booking> myBookings = [
  Booking.sample(code: 'MF7K2P'),
  Booking(
    code: 'QX81LD',
    airline: 'Batik Air',
    airlineLogo: 'assets/images/logo/batik_air.png',
    flightNumber: 'ID 6512',
    aircraft: '-',
    status: TripStatus.notOpen,
    fromCode: 'SUB',
    fromName: 'Juanda',
    fromCity: 'Surabaya',
    toCode: 'CGK',
    toName: 'Soekarno-Hatta',
    toCity: 'Jakarta',
    dateLabel: '02 Nov',
    year: 2026,
    departTime: '08:15',
    arriveTime: '09:45',
    duration: '1j 30m',
    routeType: 'Langsung',
    travelClass: 'Economy',
    baggage: '20 kg / orang',
    terminal: '-',
    gate: '-',
    boardingTime: '07:35',
    boardingGroup: '-',
    passengers: [
      Passenger(name: 'Geo Rasendria', isPrimary: true),
    ],
  ),
  Booking(
    code: 'RT55ZA',
    airline: 'Lion Air',
    airlineLogo: 'assets/images/logo/lion_air.png',
    flightNumber: 'JT 592',
    aircraft: '-',
    status: TripStatus.finished,
    fromCode: 'SUB',
    fromName: 'Juanda',
    fromCity: 'Surabaya',
    toCode: 'CGK',
    toName: 'Soekarno-Hatta',
    toCity: 'Jakarta',
    dateLabel: '25 Okt',
    year: 2026,
    departTime: '14:20',
    arriveTime: '15:50',
    duration: '1j 30m',
    routeType: 'Langsung',
    travelClass: 'Economy',
    baggage: '20 kg / orang',
    terminal: '-',
    gate: '-',
    boardingTime: '13:40',
    boardingGroup: '-',
    passengers: [
      Passenger(name: 'Geo Rasendria', isPrimary: true),
    ],
  ),
];

/// Dinaikkan setiap kali daftar berubah, supaya layar yang menampilkan
/// daftar (misalnya Penerbangan Saya) ikut diperbarui.
final ValueNotifier<int> bookingsChanged = ValueNotifier<int>(0);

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

void addBooking(Booking booking) {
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
}