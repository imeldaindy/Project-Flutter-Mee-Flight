import 'booking.dart';
import 'booking_store.dart';

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Waktu berangkat dari dateLabel ("12 Nov"), year, dan departTime ("10:35").
DateTime departureOf(Booking booking) {
  final dateParts = booking.dateLabel.trim().split(RegExp(r'\s+'));
  final timeParts = booking.departTime.trim().split(':');

  final day = int.tryParse(dateParts.first) ?? 1;
  final monthIndex =
      dateParts.length > 1 ? _months.indexOf(dateParts[1]) : -1;
  final year = booking.year ?? DateTime.now().year;
  final hour = int.tryParse(timeParts.first) ?? 0;
  final minute =
      timeParts.length > 1 ? (int.tryParse(timeParts[1]) ?? 0) : 0;

  return DateTime(
    year,
    monthIndex < 0 ? 1 : monthIndex + 1,
    day,
    hour,
    minute,
  );
}

int _statusPriority(TripStatus status) {
  return status == TripStatus.checkInOpen ? 0 : 1;
}

/// Penerbangan yang ditampilkan di kartu Home.
///
/// Urutan pilihan:
/// 1. yang belum lewat waktunya dulu,
/// 2. lalu yang check-in-nya sudah dibuka,
/// 3. lalu yang berangkat paling awal.
/// Penerbangan berstatus Selesai tidak pernah dipilih.
Booking? nextBooking() {
  final now = DateTime.now();

  final upcoming = myBookings
      .where((booking) => booking.status != TripStatus.finished)
      .toList();

  if (upcoming.isEmpty) return null;

  upcoming.sort((a, b) {
    final departureA = departureOf(a);
    final departureB = departureOf(b);

    final pastA = departureA.isBefore(now) ? 1 : 0;
    final pastB = departureB.isBefore(now) ? 1 : 0;

    if (pastA != pastB) return pastA.compareTo(pastB);

    final byStatus =
        _statusPriority(a.status).compareTo(_statusPriority(b.status));
    if (byStatus != 0) return byStatus;

    return departureA.compareTo(departureB);
  });

  return upcoming.first;
}