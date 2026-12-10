import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/pricing.dart';
import '../../models/booking.dart';
import '../../widgets/checkin_stepper.dart';
import '../../widgets/main_button.dart';
import '../payment/baggage_payment_method_screen.dart';
import 'checkin_success_screen.dart';

class BaggageSelectionScreen extends StatefulWidget {
  final Booking booking;

  const BaggageSelectionScreen({super.key, required this.booking});

  @override
  State<BaggageSelectionScreen> createState() =>
      _BaggageSelectionScreenState();
}

class _BaggageSelectionScreenState
    extends State<BaggageSelectionScreen> {
  Booking get booking => widget.booking;

  late final List<Passenger> passengers = booking.selectedPassengers;

  bool agreed = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _next() {
    if (!agreed) {
      _showMessage(
        'Centang pernyataan barang terlarang terlebih dahulu.',
      );
      return;
    }

    if (booking.totalPayment == 0) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CheckInSuccessScreen(booking: booking),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BaggagePaymentMethodScreen(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back),
          color: Colors.black,
        ),
        title: const Text(
          'Online Check-in',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: CheckInStepper(currentStep: 2),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                children: [
                  for (final passenger in passengers)
                    _BaggageCard(
                      passenger: passenger,
                      freeKg: booking.freeBaggageKg,
                      onSelect: (kg) {
                        setState(() {
                          passenger.extraBaggageKg = kg;
                        });
                      },
                    ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Biaya layanan (1 transaksi)',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        Text(
                          formatRupiah(booking.serviceFee),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        Text(
                          formatRupiah(booking.totalPayment),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: Checkbox(
                          value: agreed,
                          onChanged: (value) {
                            setState(() {
                              agreed = value ?? false;
                            });
                          },
                          activeColor: blue,
                          side: const BorderSide(
                            color: Colors.black,
                            width: 1.2,
                          ),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Kami tidak membawa barang terlarang dalam bagasi.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF536782),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: MainButton(
                text: 'Lanjut ke Pembayaran',
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BaggageCard extends StatelessWidget {
  final Passenger passenger;
  final int freeKg;
  final ValueChanged<int> onSelect;

  const _BaggageCard({
    required this.passenger,
    required this.freeKg,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6EBF2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0B2E5C),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  passenger.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  'Gratis $freeKg kg',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Tambah bagasi · ${formatRupiah(baggagePricePerKg)} per kg',
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final kg in baggageOptions)
                _KgChip(
                  label: '$kg kg',
                  selected: passenger.extraBaggageKg == kg,
                  onTap: () => onSelect(kg),
                ),
            ],
          ),
          const SizedBox(height: 22),
          const SizedBox(
            width: double.infinity,
            height: 1,
            child: CustomPaint(painter: _DottedLinePainter()),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
              Text(
                formatRupiah(passenger.baggageCost),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KgChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _KgChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFDDEBFF) : Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? blue : const Color(0xFFD3DEEF),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: navy,
            ),
          ),
        ),
      ),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  const _DottedLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB8C4D6)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + 1.2, 0), paint);
      x += 4;
    }
  }

  @override
  bool shouldRepaint(covariant _DottedLinePainter oldDelegate) =>
      false;
}