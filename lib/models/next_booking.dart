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
/// 1. Penerbangan yang belum berangkat dipilih dulu, termasuk yang sudah
///    check-in (tampil dengan label Selesai). Urutannya: check-in dibuka
///    lebih dulu, lalu yang berangkat paling awal.
/// 2. Kalau semua sudah berangkat, tampilkan yang terakhir berangkat.
/// 3. Kalau belum ada penerbangan sama sekali, hasilnya null.
Booking? nextBooking() {
  if (myBookings.isEmpty) return null;

  final now = DateTime.now();

  final upcoming = myBookings
      .where((booking) => departureOf(booking).isAfter(now))
      .toList();

  if (upcoming.isNotEmpty) {
    upcoming.sort((a, b) {
      final byStatus =
          _statusPriority(a.status).compareTo(_statusPriority(b.status));
      if (byStatus != 0) return byStatus;

      return departureOf(a).compareTo(departureOf(b));
    });

    return upcoming.first;
  }

  final past = List<Booking>.of(myBookings);
  past.sort((a, b) => departureOf(b).compareTo(departureOf(a)));

  return past.first;
}