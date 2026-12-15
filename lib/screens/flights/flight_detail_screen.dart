import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/booking.dart';
import '../../widgets/main_button.dart';
import '../checkin/passenger_list_screen.dart';

/// Data dianggap belum ada kalau kosong atau hanya "-".
bool _isMissing(String value) {
  final text = value.trim();
  return text.isEmpty || text == '-';
}

String _orDefault(String value, String fallback) {
  return _isMissing(value) ? fallback : value.trim();
}

class FlightDetailScreen extends StatefulWidget {
  final Booking booking;

  const FlightDetailScreen({super.key, required this.booking});

  @override
  State<FlightDetailScreen> createState() =>
      _FlightDetailScreenState();
}

class _FlightDetailScreenState extends State<FlightDetailScreen> {
  Booking get booking => widget.booking;

  static const List<Color> _avatarColors = [
    Color(0xFF1F6FE0),
    orange,
    Color(0xFF12A594),
    Color(0xFF7C5CFC),
  ];

  String get _flightSubtitle {
    if (_isMissing(booking.aircraft)) return booking.flightNumber;

    return '${booking.flightNumber} ${booking.aircraft.replaceFirst(' ', ' · ')}';
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.of(context).padding.top;
    final selectedCount = booking.selectedPassengers.length;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: topInset + 345,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0xFF2477D5),
                            Color(0xFF0B2E5C),
                          ],
                        ),
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(45),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      topInset + 16,
                      20,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTopBar(context),
                        const SizedBox(height: 22),
                        _buildAirlineRow(),
                        const SizedBox(height: 24),
                        _buildTimesRow(),
                        const SizedBox(height: 40),
                        _buildInfoCard(),
                        const SizedBox(height: 28),
                        Text(
                          'Penumpang (${booking.passengers.length})',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: navy,
                          ),
                        ),
                        const SizedBox(height: 14),
                        for (int i = 0;
                            i < booking.passengers.length;
                            i++)
                          _buildPassengerTile(i),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
                          child: Text(
                            booking.allCheckedIn
                                ? 'Semua penumpang sudah check-in.'
                                : 'Check-in dibuka 24 jam hingga 60 menit sebelum keberangkatan.',
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: booking.allCheckedIn
                  ? _buildDoneButton()
                  : MainButton(
                      text: 'Check-in $selectedCount Penumpang',
                      onPressed: () {
                        if (selectedCount == 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Pilih minimal satu penumpang.',
                              ),
                            ),
                          );
                          return;
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PassengerListScreen(booking: booking),
                          ),
                        ).then((_) => setState(() {}));
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  /// Tombol nonaktif setelah semua penumpang check-in.
  Widget _buildDoneButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: null,
        style: ElevatedButton.styleFrom(
          disabledBackgroundColor: const Color(0xFFCBD5E1),
          disabledForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Text(
          'Check-in Selesai',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Material(
          color: const Color(0xFF2F7BE8),
          borderRadius: BorderRadius.circular(14),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: const SizedBox(
              width: 48,
              height: 48,
              child: Icon(
                Icons.chevron_left,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ),
        const SizedBox(width: 18),
        const Text(
          'Detail Penerbangan',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildAirlineRow() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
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
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                booking.airline,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                _flightSubtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _buildStatusBadge(),
      ],
    );
  }

  Widget _buildStatusBadge() {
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.bold,
          color: navy,
        ),
      ),
    );
  }

  Widget _buildTimesRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              booking.departTime,
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              '${booking.fromCode} · ${booking.fromName}',
              style: const TextStyle(
                fontSize: 12.5,
                color: Colors.white,
              ),
            ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                Text(
                  booking.duration,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
                Row(
                  children: [
                    const Expanded(
                      child: Divider(
                        color: Colors.white54,
                        thickness: 0.8,
                      ),
                    ),
                    Transform.rotate(
                      angle: 1.5708,
                      child: const Icon(
                        Icons.flight,
                        color: orange,
                        size: 20,
                      ),
                    ),
                    const Expanded(
                      child: Divider(
                        color: Colors.white54,
                        thickness: 0.8,
                      ),
                    ),
                  ],
                ),
                Text(
                  booking.routeType,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              booking.arriveTime,
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              '${booking.toCode} · ${booking.toName}',
              style: const TextStyle(
                fontSize: 12.5,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6EBF2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0B2E5C),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoItem(label: 'Kode booking', value: booking.code),
              _InfoItem(
                label: 'Pesawat',
                value: _orDefault(booking.aircraft, 'Belum tersedia'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoItem(label: 'Kelas', value: booking.travelClass),
              _InfoItem(label: 'Bagasi', value: booking.baggage),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InfoItem(
                label: 'Terminal',
                value: _orDefault(booking.terminal, 'Belum tersedia'),
              ),
              _InfoItem(
                label: 'Gate · Boarding',
                value:
                    '${_orDefault(booking.gate, 'Belum diumumkan')} · ${booking.boardingTime}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPassengerTile(int index) {
    final passenger = booking.passengers[index];
    final seatText = passenger.seat == null
        ? 'Kursi belum dipilih'
        : passenger.checkedIn
            ? 'Kursi ${passenger.seat} · Sudah check-in'
            : 'Kursi ${passenger.seat}';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE6EBF2)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Checkbox(
              value: passenger.selected,
              // Penumpang yang sudah check-in tidak bisa diubah lagi.
              onChanged: passenger.checkedIn
                  ? null
                  : (value) {
                      setState(() {
                        passenger.selected = value ?? false;
                      });
                    },
              activeColor: blue,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 24,
            backgroundColor:
                _avatarColors[index % _avatarColors.length],
            child: Text(
              passenger.initials,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        passenger.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                    ),
                    if (passenger.isPrimary) ...[
                      const SizedBox(width: 10),
                      const Text(
                        'Utama',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: blue,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${passenger.category} · $seatText',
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

class _InfoItem extends StatelessWidget {
  final String label;
  final String value;

  const _InfoItem({required this.label, required this.value});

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