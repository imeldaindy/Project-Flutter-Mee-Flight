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
  });

  String get itemLabel => 'Bagasi tambahan $extraKg kg';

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
    );
  }
}