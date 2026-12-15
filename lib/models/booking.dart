import '../core/date_text.dart';
import '../core/pricing.dart';
import 'airline.dart';

enum TripStatus { checkInOpen, notOpen, finished }

/// "2000-01-31" (server) -> "31 / 01 / 2000" (tampilan).
String birthDateFromApi(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return '';

  final parts = text.split('-');
  if (parts.length != 3) return text;

  return '${parts[2]} / ${parts[1]} / ${parts[0]}';
}

/// "31 / 01 / 2000" (tampilan) -> "2000-01-31" (server).
String birthDateToApi(String value) {
  final text = value.trim();
  if (text.isEmpty) return '';

  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) return text;

  final parts = text.split('/').map((part) => part.trim()).toList();
  if (parts.length != 3) return text;

  return '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}';
}

class Passenger {
  final int? id;
  final String name;
  final String category;
  final bool isPrimary;
  String idType;
  String idNumber;
  String birthDate;
  String? seat;
  bool selected;
  int extraBaggageKg;
  bool checkedIn;

  Passenger({
    this.id,
    required this.name,
    this.category = 'Dewasa',
    this.isPrimary = false,
    this.idType = 'KTP',
    this.idNumber = '',
    this.birthDate = '',
    this.seat,
    this.selected = true,
    this.extraBaggageKg = 0,
    this.checkedIn = false,
  });

  factory Passenger.fromJson(Map<String, dynamic> json) {
    final seat = (json['seat'] ?? '').toString().trim();

    return Passenger(
      id: json['id'] as int?,
      name: (json['name'] ?? '').toString(),
      category: (json['category'] ?? 'Dewasa').toString(),
      isPrimary: json['is_primary'] == true || json['is_primary'] == 1,
      idType: (json['id_type'] ?? 'KTP').toString(),
      idNumber: (json['id_number'] ?? '').toString(),
      birthDate: birthDateFromApi(json['birth_date']?.toString()),
      seat: seat.isEmpty ? null : seat,
      extraBaggageKg: (json['extra_baggage_kg'] as num?)?.toInt() ?? 0,
      checkedIn: json['checked_in'] == true || json['checked_in'] == 1,
    );
  }

  bool get isComplete =>
      idNumber.trim().isNotEmpty && birthDate.trim().isNotEmpty;

  int get baggageCost => extraBaggageKg * baggagePricePerKg;

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

/// Check-in dibuka 24 jam sebelum berangkat; setelah berangkat selesai.
TripStatus _statusFor(DateTime departure) {
  final now = DateTime.now();

  if (!now.isBefore(departure)) return TripStatus.finished;
  if (departure.difference(now) <= const Duration(hours: 24)) {
    return TripStatus.checkInOpen;
  }
  return TripStatus.notOpen;
}

class Booking {
  final int? id;
  final String code;
  final String airline;
  final String airlineLogo;
  final String flightNumber;
  final String aircraft;

  /// Status berdasarkan waktu saja. Pakai [status] untuk tampilan.
  final TripStatus _timeStatus;

  final String fromCode;
  final String fromName;
  final String fromCity;
  final String toCode;
  final String toName;
  final String toCity;
  final String dateLabel;
  final int? year;
  final String departTime;
  final String arriveTime;
  final String duration;
  final String routeType;
  final String travelClass;
  final String baggage;
  final String terminal;
  final String gate;
  final String boardingTime;
  final String boardingGroup;
  final List<Passenger> passengers;
  final int freeBaggageKg;

  /// Kursi yang sudah terisi (dari server, bisa diperbarui).
  Set<String> occupiedSeats;

  Booking({
    this.id,
    required this.code,
    required this.airline,
    required this.airlineLogo,
    required this.flightNumber,
    required this.aircraft,
    required TripStatus status,
    required this.fromCode,
    required this.fromName,
    required this.fromCity,
    required this.toCode,
    required this.toName,
    required this.toCity,
    required this.dateLabel,
    required this.departTime,
    required this.arriveTime,
    required this.duration,
    required this.routeType,
    required this.travelClass,
    required this.baggage,
    required this.terminal,
    required this.gate,
    required this.boardingTime,
    required this.boardingGroup,
    required this.passengers,
    this.year,
    this.occupiedSeats = const {},
    this.freeBaggageKg = 20,
  }) : _timeStatus = status;

  /// True kalau semua penumpang di pemesanan ini sudah check-in.
  bool get allCheckedIn =>
      passengers.isNotEmpty &&
      passengers.every((passenger) => passenger.checkedIn);

  /// Sudah check-in semua = Selesai. Selain itu mengikuti waktu berangkat.
  TripStatus get status =>
      allCheckedIn ? TripStatus.finished : _timeStatus;

  /// Membuat Booking dari data server. Status dihitung dari tanggal
  /// dan jam berangkat saat data diterima.
  factory Booking.fromJson(Map<String, dynamic> json) {
    final date = DateTime.parse(json['flight_date'].toString());
    final departTime = json['depart_time'].toString();
    final timeParts = departTime.split(':');

    final departure = DateTime(
      date.year,
      date.month,
      date.day,
      int.tryParse(timeParts[0]) ?? 0,
      timeParts.length > 1 ? (int.tryParse(timeParts[1]) ?? 0) : 0,
    );

    final airlineName = json['airline'].toString();
    String logo = '';
    for (final item in airlines) {
      if (item.name == airlineName) {
        logo = item.logo;
        break;
      }
    }

    // Data yang belum diumumkan ditampilkan sebagai "-".
    String orDash(dynamic value) {
      final text = (value ?? '').toString().trim();
      return text.isEmpty ? '-' : text;
    }

    final passengerList = (json['passengers'] as List<dynamic>? ?? [])
        .map((item) => Passenger.fromJson(item as Map<String, dynamic>))
        .toList();

    return Booking(
      id: json['id'] as int?,
      code: json['code'].toString(),
      airline: airlineName,
      airlineLogo: logo,
      flightNumber: json['flight_number'].toString(),
      aircraft: orDash(json['aircraft']),
      status: _statusFor(departure),
      fromCode: json['from_code'].toString(),
      fromName: json['from_name'].toString(),
      fromCity: json['from_city'].toString(),
      toCode: json['to_code'].toString(),
      toName: json['to_name'].toString(),
      toCity: json['to_city'].toString(),
      dateLabel: formatShortDateId(date),
      year: date.year,
      departTime: departTime,
      arriveTime: json['arrive_time'].toString(),
      duration: json['duration'].toString(),
      routeType: 'Langsung',
      travelClass: (json['travel_class'] ?? 'Economy').toString(),
      baggage: '${json['baggage_kg'] ?? 20} kg / orang',
      terminal: orDash(json['terminal']),
      gate: orDash(json['gate']),
      boardingTime: json['boarding_time'].toString(),
      boardingGroup: orDash(json['boarding_group']),
      passengers: passengerList,
      occupiedSeats: (json['occupied_seats'] as List<dynamic>? ?? [])
          .map((seat) => seat.toString())
          .toSet(),
    );
  }

  /// Contoh: "12 Nov 2026" (atau "12 Nov" kalau tahun tidak diisi).
  String get fullDateLabel => year == null ? dateLabel : '$dateLabel $year';

  List<Passenger> get selectedPassengers =>
      passengers.where((p) => p.selected).toList();

  /// Total tambahan bagasi (kg) semua penumpang yang dipilih.
  int get totalExtraKg => selectedPassengers.fold(
        0,
        (sum, passenger) => sum + passenger.extraBaggageKg,
      );

  int get baggageSubtotal => totalExtraKg * baggagePricePerKg;

  /// Biaya layanan hanya dikenakan kalau ada bagasi tambahan.
  int get serviceFee => totalExtraKg > 0 ? baggageServiceFee : 0;

  int get totalPayment => baggageSubtotal + serviceFee;

  /// Data contoh sesuai desain. Nanti diganti data asli dari API.
  factory Booking.sample({String? code}) {
    return Booking(
      code: (code == null || code.isEmpty) ? 'K7P2QX' : code,
      airline: 'Garuda Indonesia',
      airlineLogo: 'assets/images/logo/garuda_indonesia.png',
      flightNumber: 'GA 315',
      aircraft: 'Boeing 737-800',
      status: TripStatus.checkInOpen,
      fromCode: 'SUB',
      fromName: 'Juanda',
      fromCity: 'Surabaya',
      toCode: 'CGK',
      toName: 'Soekarno-Hatta',
      toCity: 'Jakarta',
      dateLabel: '12 Nov',
      year: 2026,
      departTime: '10:35',
      arriveTime: '12:05',
      duration: '1j 30m',
      routeType: 'Langsung',
      travelClass: 'Economy',
      baggage: '20 kg / orang',
      terminal: '2',
      gate: 'B7',
      boardingTime: '09:55',
      boardingGroup: 'A',
      passengers: [
        Passenger(
          name: 'Geo Rasendria',
          isPrimary: true,
          idNumber: '3578000000000001',
          birthDate: '01 / 01 / 2000',
        ),
        Passenger(name: 'Zahroni Zafiansyah'),
      ],
      occupiedSeats: {
        '1E',
        '2D',
        '4B',
        '5A',
        '5F',
        '6E',
        '7D',
      },
    );
  }
}