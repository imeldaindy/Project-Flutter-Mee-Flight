import 'package:flutter/material.dart';
import '../../../core/app_colors.dart';
import '../../../models/booking.dart';

/// Data dianggap belum ada kalau kosong atau hanya "-".
bool _isMissing(String value) {
  final text = value.trim();
  return text.isEmpty || text == '-';
}

String _orDefault(String value, String fallback) {
  return _isMissing(value) ? fallback : value.trim();
}

class FlightTicketCard extends StatelessWidget {
  /// Penerbangan yang ditampilkan. Kalau null, kartu menampilkan
  /// ajakan untuk menambah penerbangan.
  final Booking? booking;
  final VoidCallback? onTap;

  const FlightTicketCard({super.key, this.booking, this.onTap});

  @override
  Widget build(BuildContext context) {
    final current = booking;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.22),
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(19),
              child: current == null
                  ? const _EmptyContent()
                  : _TicketContent(booking: current),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyContent extends StatelessWidget {
  const _EmptyContent();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 190),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Color(0xFFE0ECFB),
            child: Icon(Icons.flight, color: blue, size: 28),
          ),
          SizedBox(height: 14),
          Text(
            'Belum ada penerbangan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Tambahkan penerbanganmu untuk mulai check-in online.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: Color(0xFF64748B),
            ),
          ),
          SizedBox(height: 12),
          Text(
            '+ Tambah penerbangan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: blue,
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketContent extends StatelessWidget {
  final Booking booking;

  const _TicketContent({required this.booking});

  String get _subtitle {
    if (_isMissing(booking.aircraft)) return booking.flightNumber;

    return '${booking.flightNumber} ${booking.aircraft.replaceFirst(' ', ' · ')}';
  }

  Widget _statusBadge() {
    final Color background;
    final String label;

    switch (booking.status) {
      case TripStatus.checkInOpen:
        background = const Color(0xFF9CF1C4);
        label = 'Check-in dibuka';
        break;
      case TripStatus.notOpen:
        background = const Color(0xFFE3EAF4);
        label = 'Belum dibuka';
        break;
      case TripStatus.finished:
        background = const Color(0xFFBBD3F5);
        label = 'Selesai';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                booking.airlineLogo,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.flight, color: blue, size: 20);
                },
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                booking.airline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: navy,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _statusBadge(),
          ],
        ),
        const SizedBox(height: 9),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            _subtitle,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: 17),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.departTime,
                    style: const TextStyle(
                      fontSize: 31,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  Text(
                    '${booking.fromCode} · ${booking.fromName}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    booking.duration,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(
                          color: Colors.blueGrey,
                          thickness: 0.7,
                        ),
                      ),
                      Transform.rotate(
                        angle: 0.5,
                        child: const Icon(
                          Icons.flight,
                          color: orange,
                          size: 21,
                        ),
                      ),
                      const Expanded(
                        child: Divider(
                          color: Colors.blueGrey,
                          thickness: 0.7,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    booking.arriveTime,
                    style: const TextStyle(
                      fontSize: 31,
                      fontWeight: FontWeight.bold,
                      color: navy,
                    ),
                  ),
                  Text(
                    '${booking.toCode} · ${booking.toName}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Row(
          children: [
            _TicketDetail(
              title: 'Terminal',
              value: _orDefault(booking.terminal, 'Belum tersedia'),
              alignment: CrossAxisAlignment.start,
            ),
            _TicketDetail(
              title: 'Gate',
              value: _orDefault(booking.gate, 'Belum diumumkan'),
              alignment: CrossAxisAlignment.center,
            ),
            _TicketDetail(
              title: 'Boarding',
              value: booking.boardingTime,
              alignment: CrossAxisAlignment.end,
            ),
          ],
        ),
      ],
    );
  }
}

class _TicketDetail extends StatelessWidget {
  final String title;
  final String value;
  final CrossAxisAlignment alignment;

  const _TicketDetail({
    required this.title,
    required this.value,
    required this.alignment,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }
}