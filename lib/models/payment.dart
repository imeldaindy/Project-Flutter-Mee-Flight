import '../core/date_text.dart';
import 'booking.dart';

class PaymentReceipt {
  final String transactionId;
  final String method;
  final DateTime paidAt;
  final int extraKg;
  final int baggageAmount;
  final int serviceFee;
  final int total;
  final List<String> passengerNames;
  final String flightLabel;
  final String bookingCode;

  /// Contoh: "12 Nov 2026". Kosong kalau tidak diketahui.
  final String flightDate;

  const PaymentReceipt({
    required this.transactionId,
    required this.method,
    required this.paidAt,
    required this.extraKg,
    required this.baggageAmount,
    required this.serviceFee,
    required this.total,
    required this.passengerNames,
    required this.flightLabel,
    required this.bookingCode,
    this.flightDate = '',
  });

  String get itemLabel => 'Bagasi tambahan $extraKg kg';

  /// Membuat struk dari data server.
  factory PaymentReceipt.fromJson(Map<String, dynamic> json) {
    // Waktu dari server berzona +07:00. Dikonversi supaya jam di struk
    // selalu waktu WIB, apa pun zona waktu perangkatnya.
    final paid = DateTime.parse(json['paid_at'].toString())
        .toUtc()
        .add(const Duration(hours: 7));

    final flight = DateTime.parse(json['flight_date'].toString());

    return PaymentReceipt(
      transactionId: json['transaction_id'].toString(),
      method: json['method'].toString(),
      paidAt: paid,
      extraKg: (json['extra_kg'] as num).toInt(),
      baggageAmount: (json['baggage_amount'] as num).toInt(),
      serviceFee: (json['service_fee'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      passengerNames: (json['passenger_names'] as List<dynamic>? ?? [])
          .map((name) => name.toString())
          .toList(),
      flightLabel: json['flight_label'].toString(),
      bookingCode: json['booking_code'].toString(),
      flightDate: '${formatShortDateId(flight)} ${flight.year}',
    );
  }

  factory PaymentReceipt.fromBooking(
    Booking booking, {
    String method = 'QRIS',
  }) {
    final now = DateTime.now();
    final serial = (now.millisecondsSinceEpoch % 10000000)
        .toString()
        .padLeft(7, '0');

    return PaymentReceipt(
      transactionId: 'TRX-$serial',
      method: method,
      paidAt: now,
      extraKg: booking.totalExtraKg,
      baggageAmount: booking.baggageSubtotal,
      serviceFee: booking.serviceFee,
      total: booking.totalPayment,
      passengerNames:
          booking.selectedPassengers.map((p) => p.name).toList(),
      flightLabel:
          '${booking.flightNumber} · ${booking.fromCode}-${booking.toCode}',
      bookingCode: booking.code,
      flightDate: booking.fullDateLabel,
    );
  }
}