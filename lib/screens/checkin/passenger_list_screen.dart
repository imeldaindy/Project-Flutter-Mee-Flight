import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/booking.dart';
import '../../widgets/checkin_stepper.dart';
import '../../widgets/main_button.dart';
import 'add_passenger_screen.dart';
import 'complete_passenger_data_screen.dart';
import 'seat_selection_screen.dart';

const List<Color> _avatarColors = [
  Color(0xFF1F6FE0),
  orange,
  Color(0xFF12A594),
  Color(0xFF7C5CFC),
];

class PassengerListScreen extends StatefulWidget {
  final Booking booking;

  const PassengerListScreen({super.key, required this.booking});

  @override
  State<PassengerListScreen> createState() =>
      _PassengerListScreenState();
}

class _PassengerListScreenState extends State<PassengerListScreen> {
  Booking get booking => widget.booking;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _openComplete(Passenger passenger) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => CompletePassengerDataScreen(
          booking: booking,
          passenger: passenger,
        ),
      ),
    );

    if (!mounted) return;
    setState(() {});

    if (saved == true) {
      _showMessage('Data ${passenger.name} tersimpan.');
    }
  }

  Future<void> _openAdd() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddPassengerScreen(booking: booking),
      ),
    );

    if (!mounted) return;
    setState(() {});

    if (added == true) {
      _showMessage('Penumpang berhasil ditambahkan.');
    }
  }

  void _next() {
    final selected = booking.selectedPassengers;

    if (selected.isEmpty) {
      _showMessage('Pilih minimal satu penumpang.');
      return;
    }

    if (selected.any((passenger) => !passenger.isComplete)) {
      _showMessage(
        'Lengkapi data penumpang yang dipilih terlebih dahulu.',
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SeatSelectionScreen(booking: booking),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final selectedCount = booking.selectedPassengers.length;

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
              child: CheckInStepper(currentStep: 0),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                children: [
                  const Text(
                    'Data Penumpang',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Penumpang di booking ${booking.code}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (int i = 0; i < booking.passengers.length; i++)
                    _PassengerCard(
                      passenger: booking.passengers[i],
                      avatarColor: _avatarColors[i % _avatarColors.length],
                      onChanged: (value) {
                        setState(() {
                          booking.passengers[i].selected = value;
                        });
                      },
                      onComplete: () => _openComplete(booking.passengers[i]),
                    ),
                  const SizedBox(height: 4),
                  _DashedButton(
                    label: '+ Tambah penumpang',
                    onTap: _openAdd,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: MainButton(
                text: 'Check-in $selectedCount Penumpang',
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PassengerCard extends StatelessWidget {
  final Passenger passenger;
  final Color avatarColor;
  final ValueChanged<bool> onChanged;
  final VoidCallback onComplete;

  const _PassengerCard({
    required this.passenger,
    required this.avatarColor,
    required this.onChanged,
    required this.onComplete,
  });

  String get _statusText {
    if (passenger.isComplete) return 'Data Lengkap';
    if (passenger.idNumber.trim().isEmpty) {
      return 'Nomor ${passenger.idType} belum diisi';
    }
    return 'Tanggal lahir belum diisi';
  }

  @override
  Widget build(BuildContext context) {
    final complete = passenger.isComplete;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EBF2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140B2E5C),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Checkbox(
              value: passenger.selected,
              onChanged: (value) => onChanged(value ?? false),
              activeColor: blue,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 27,
            backgroundColor: avatarColor,
            child: Text(
              passenger.initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  passenger.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _statusText,
                  style: TextStyle(
                    fontSize: 13,
                    color: complete
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFF97316),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (!complete)
            InkWell(
              onTap: onComplete,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFBBC7D8),
                  ),
                ),
                child: const Text(
                  'Lengkapi',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: blue,
                  ),
                ),
              ),
            )
          else if (passenger.isPrimary)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE3EAF4),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Utama',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: blue,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DashedButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _DashedButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const _DashedBorderPainter(color: blue, radius: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(
            width: double.infinity,
            height: 64,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: blue,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedBorderPainter({
    required this.color,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(radius),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + 5),
          paint,
        );
        distance += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}