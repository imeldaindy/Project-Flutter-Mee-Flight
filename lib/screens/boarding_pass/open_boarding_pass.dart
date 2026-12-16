import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../models/booking_store.dart';
import '../../models/next_booking.dart';
import 'boarding_pass_screen.dart';

/// Penerbangan yang boarding pass-nya dibuka dari Home.
///
/// 1. Penerbangan yang sudah check-in dan belum berangkat (yang terdekat).
/// 2. Kalau tidak ada, penerbangan yang sudah check-in dan sudah lewat
///    (yang paling baru), supaya boarding pass lama tetap bisa dibuka.
/// Kembali null kalau belum ada yang check-in.
Booking? checkedInBooking() {
  final checkedIn = myBookings
      .where(
        (booking) =>
            booking.passengers.any((passenger) => passenger.checkedIn),
      )
      .toList();

  if (checkedIn.isEmpty) return null;

  final upcoming = checkedIn
      .where((booking) => booking.status != TripStatus.finished)
      .toList();

  if (upcoming.isNotEmpty) {
    upcoming.sort(
      (a, b) => departureOf(a).compareTo(departureOf(b)),
    );
    return upcoming.first;
  }

  checkedIn.sort(
    (a, b) => departureOf(b).compareTo(departureOf(a)),
  );
  return checkedIn.first;
}

/// Membuka boarding pass dari kartu di Home.
void openBoardingPass(BuildContext context) {
  final booking = checkedInBooking();

  if (booking == null) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Belum ada boarding pass. Lakukan check-in dulu.',
          ),
        ),
      );
    return;
  }

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BoardingPassScreen(booking: booking),
    ),
  );
}