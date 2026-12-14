import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../core/app_colors.dart';
import '../../core/boarding_pass_pdf.dart';
import '../../models/booking.dart';
import '../../widgets/main_button.dart';
import '../../widgets/qr_placeholder.dart';
import '../../widgets/simple_page.dart';

class BoardingPassScreen extends StatefulWidget {
  final Booking? booking;

  const BoardingPassScreen({super.key, this.booking});

  @override
  State<BoardingPassScreen> createState() =>
      _BoardingPassScreenState();
}

class _BoardingPassScreenState extends State<BoardingPassScreen> {
  final PageController controller = PageController();
  int page = 0;
  bool _busy = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Simpan: web langsung terunduh, HP membuka pratinjau (simpan/cetak).
  Future<void> _save(Booking booking, List<Passenger> passengers) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await buildBoardingPassPdf(booking, passengers);
      final fileName = boardingPassFileName(booking);

      if (kIsWeb) {
        await Printing.sharePdf(bytes: bytes, filename: fileName);
      } else {
        await Printing.layoutPdf(
          onLayout: (_) async => bytes,
          name: fileName,
        );
      }
    } catch (_) {
      if (mounted) {
        _showMessage('Gagal membuat PDF boarding pass. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Bagikan: HP membuka menu bagikan, Chrome mengunduh file.
  Future<void> _share(Booking booking, List<Passenger> passengers) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await buildBoardingPassPdf(booking, passengers);
      await Printing.sharePdf(
        bytes: bytes,
        filename: boardingPassFileName(booking),
      );
    } catch (_) {
      if (mounted) {
        _showMessage('Gagal membagikan boarding pass. Coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;

    // Tiket hanya untuk penumpang yang sudah check-in.
    final passengers = booking == null
        ? <Passenger>[]
        : booking.passengers
            .where((passenger) => passenger.checkedIn)
            .toList();

    if (booking == null || passengers.isEmpty) {
      return const SimplePage(
        title: 'Boarding Pass',
        icon: Icons.airplane_ticket_outlined,
        description:
            'Boarding pass penerbangan akan tersedia setelah proses check-in berhasil.',
      );
    }

    return Scaffold(
      backgroundColor: navy,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Material(
                    color: const Color(0xFF1B3F6E),
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      child: const SizedBox(
                        width: 52,
                        height: 52,
                        child: Icon(
                          Icons.chevron_left,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Text(
                      'E-Boarding Pass',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Text(
                    '${page + 1} dari ${passengers.length}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF8FA6C4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: passengers.length,
                onPageChanged: (index) {
                  setState(() {
                    page = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SingleChildScrollView(
                        child: _TicketCard(
                          booking: booking,
                          passenger: passengers[index],
                          qrSeed: 42 + index * 7,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (passengers.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < passengers.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 4,
                        ),
                        width: i == page ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == page
                              ? Colors.white
                              : const Color(0xFF2A4F83),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: OutlinedButton(
                        onPressed: () => _share(booking, passengers),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'Bagikan',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: MainButton(
                      text: _busy ? 'Memproses...' : 'Simpan',
                      onPressed: () => _save(booking, passengers),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final Booking booking;
  final Passenger passenger;
  final int qrSeed;

  const _TicketCard({
    required this.booking,
    required this.passenger,
    required this.qrSeed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
          bottomLeft: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF2072DD),
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        '${booking.airline} · ${booking.flightNumber}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      booking.travelClass,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      booking.fromCode,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: SizedBox(
                        height: 1,
                        child: CustomPaint(
                          painter: _DottedLinePainter(Colors.white70),
                        ),
                      ),
                    ),
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 4),
                      child: Transform.rotate(
                        angle: 1.5708,
                        child: const Icon(
                          Icons.flight,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                    const Expanded(
                      child: SizedBox(
                        height: 1,
                        child: CustomPaint(
                          painter: _DottedLinePainter(Colors.white70),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      booking.toCode,
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${booking.fromCity} · ${booking.departTime}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '${booking.toCity} · ${booking.arriveTime}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Penumpang',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        passenger.name,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _Field(label: 'Gate', value: booking.gate),
                    _Field(
                      label: 'Kursi',
                      value: passenger.seat ?? '-',
                    ),
                    _Field(
                      label: 'Boarding',
                      value: booking.boardingTime,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _Field(
                      label: 'Tanggal',
                      value: booking.dateLabel,
                    ),
                    _Field(
                      label: 'Terminal',
                      value: booking.terminal,
                    ),
                    _Field(
                      label: 'Grup',
                      value: booking.boardingGroup,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const SizedBox(
                  width: double.infinity,
                  height: 1,
                  child: CustomPaint(
                    painter: _DottedLinePainter(Color(0xFFB8C4D6)),
                  ),
                ),
                const SizedBox(height: 16),
                QrPlaceholder(size: 150, seed: qrSeed),
                const SizedBox(height: 10),
                Text(
                  'Kode: ${booking.code}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;

  const _Field({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _DottedLinePainter extends CustomPainter {
  final Color color;

  const _DottedLinePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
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
      oldDelegate.color != color;
}