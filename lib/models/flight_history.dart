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
}

/// Data contoh sesuai desain 29. Nanti diganti data asli dari API.
final List<FlightHistoryItem> flightHistory = [
  const FlightHistoryItem(
    airline: 'Garuda Indonesia',
    flightNumber: 'GA 315',
    fromCode: 'SUB',
    toCode: 'CGK',
    dateLabel: '12 Nov 2026',
    bookingCode: 'MF7K2P',
    status: HistoryStatus.finished,
  ),
  const FlightHistoryItem(
    airline: 'Lion Air',
    flightNumber: 'JT 592',
    fromCode: 'SUB',
    toCode: 'CGK',
    dateLabel: '25 Okt 2026',
    bookingCode: 'RT55ZA',
    status: HistoryStatus.finished,
  ),
];