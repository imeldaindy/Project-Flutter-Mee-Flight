import '../core/pricing.dart';

enum TripStatus { checkInOpen, notOpen, finished }

class Passenger {
  final String name;
  final String category;
  final bool isPrimary;
  String idType;
  String idNumber;
  String birthDate;
  String? seat;
  bool selected;
  int extraBaggageKg;

  Passenger({
    required this.name,
    this.category = 'Dewasa',
    this.isPrimary = false,
    this.idType = 'KTP',
    this.idNumber = '',
    this.birthDate = '',
    this.seat,
    this.selected = true,
    this.extraBaggageKg = 0,
  });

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

class Booking {
  final String code;
  final String airline;
  final String airlineLogo;
  final String flightNumber;
  final String aircraft;
  final TripStatus status;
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
  final Set<String> occupiedSeats;
  final int freeBaggageKg;

  Booking({
    required this.code,
    required this.airline,
    required this.airlineLogo,
    required this.flightNumber,
    required this.aircraft,
    required this.status,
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
  });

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
      occupiedSeats: const {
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