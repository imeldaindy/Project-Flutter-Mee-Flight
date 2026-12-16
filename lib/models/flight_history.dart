import 'booking.dart';
import 'booking_store.dart';
import 'next_booking.dart';

enum HistoryStatus { finished, cancelled }

class FlightHistoryItem {
  final String airline;
  final String flightNumber;
  final String fromCode;
  final String toCode;
  final String dateLabel;
  final String bookingCode;
  final HistoryStatus status;

  const FlightHistoryItem({
    required this.airline,
    required this.flightNumber,
    required this.fromCode,
    required this.toCode,
    required this.dateLabel,
    required this.bookingCode,
    required this.status,
  });

  factory FlightHistoryItem.fromBooking(Booking booking) {
    return FlightHistoryItem(
      airline: booking.airline,
      flightNumber: booking.flightNumber,
      fromCode: booking.fromCode,
      toCode: booking.toCode,
      dateLabel: booking.fullDateLabel,
      bookingCode: booking.code,
      status: HistoryStatus.finished,
    );
  }
}

/// Riwayat milik akun yang sedang masuk: penerbangan berstatus Selesai
/// dari daftar pemesanan (server), yang terbaru di atas.
///
/// Server belum punya status "Dibatalkan", jadi filter itu selalu kosong
/// sampai fitur pembatalan dibuat.
List<FlightHistoryItem> loadFlightHistory() {
  final finished = myBookings
      .where((booking) => booking.status == TripStatus.finished)
      .toList()
    ..sort((a, b) => departureOf(b).compareTo(departureOf(a)));

  return finished.map(FlightHistoryItem.fromBooking).toList();
}