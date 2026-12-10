const List<String> _monthNames = [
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

/// Contoh hasil: "12 Nov 2026, 08:42".
String formatDateTimeId(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = _monthNames[value.month - 1];
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');

  return '$day $month ${value.year}, $hour:$minute';
}

/// Contoh hasil: "12 Nov, 18:10".
String formatShortDateTimeId(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = _monthNames[value.month - 1];
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');

  return '$day $month, $hour:$minute';
}

/// Contoh hasil: "10 Nov".
String formatShortDateId(DateTime value) {
  final day = value.day.toString().padLeft(2, '0');
  final month = _monthNames[value.month - 1];

  return '$day $month';
}