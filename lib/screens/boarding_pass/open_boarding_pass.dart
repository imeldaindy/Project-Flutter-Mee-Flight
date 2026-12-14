import 'package:flutter/material.dart';

import '../../models/booking.dart';
import '../../models/booking_store.dart';
import '../../models/next_booking.dart';
import 'boarding_pass_screen.dart';

/// Penerbangan terdekat yang sudah check-in dan belum selesai.
/// Kembali null kalau belum ada.
Booking? checkedInBooking() {
  final candidates = myBookings.where((booking) {
    if (booking.status == TripStatus.finished) return false;
    return booking.passengers.any((passenger) => passenger.checkedIn);
  }).toList();

  if (candidates.isEmpty) return null;

  candidates.sort(
    (a, b) => departureOf(a).compareTo(departureOf(b)),
  );

  return candidates.first;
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