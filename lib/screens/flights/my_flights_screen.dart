import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/booking.dart';
import 'flight_detail_screen.dart';

enum _TripStatus { checkInOpen, notOpen, finished }

class _Trip {
  final String airline;
  final String flightNumber;
  final String from;
  final String to;
  final String date;
  final String booking;
  final _TripStatus status;

  const _Trip({
    required this.airline,
    required this.flightNumber,
    required this.from,
    required this.to,
    required this.date,
    required this.booking,
    required this.status,
  });
}

// Data contoh sesuai desain. Nanti diganti data asli dari API.
const List<_Trip> _trips = [
  _Trip(
    airline: 'Garuda Indonesia',
    flightNumber: 'GA 315',
    from: 'SUB',
    to: 'CGK',
    date: '12 Nov 2026',
    booking: 'MF7K2P',
    status: _TripStatus.checkInOpen,
  ),
  _Trip(
    airline: 'Batik Air',
    flightNumber: 'ID 6512',
    from: 'SUB',
    to: 'CGK',
    date: '02 Nov 2026',
    booking: 'QX81LD',
    status: _TripStatus.notOpen,
  ),
  _Trip(
    airline: 'Lion Air',
    flightNumber: 'JT 592',
    from: 'SUB',
    to: 'CGK',
    date: '25 Okt 2026',
    booking: 'RT55ZA',
    status: _TripStatus.finished,
  ),
];

class MyFlightsScreen extends StatefulWidget {
  const MyFlightsScreen({super.key});

  @override
  State<MyFlightsScreen> createState() => _MyFlightsScreenState();
}

class _MyFlightsScreenState extends State<MyFlightsScreen> {
  bool showHistory = false;

  @override
  Widget build(BuildContext context) {
    final trips = _trips.where((trip) {
      final isFinished = trip.status == _TripStatus.finished;
      return showHistory ? isFinished : !isFinished;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 28, 20, 0),
              child: Text(
                'Penerbangan Saya',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 6, 20, 0),
              child: Text(
                'Daftar kode booking kamu',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Akan Datang',
                    selected: !showHistory,
                    onTap: () => setState(() => showHistory = false),
                  ),
                  const SizedBox(width: 12),
                  _FilterChip(
                    label: 'Riwayat',
                    selected: showHistory,
                    onTap: () => setState(() => showHistory = true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: trips.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada penerbangan.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      itemCount: trips.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 18),
                      itemBuilder: (context, index) {
                        final trip = trips[index];
                        return _TripCard(
                          trip: trip,
                          onTap: () {
                            if (trip.status == _TripStatus.checkInOpen) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => FlightDetailScreen(
                                    booking: Booking.sample(
                                      code: trip.booking,
                                    ),
                                  ),
                                ),
                              );
                            } else {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Detail untuk penerbangan ini belum tersedia.',
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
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
          color: selected ? blue : const Color(0xFFBDBDBD),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 10,
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: navy,
            ),
          ),
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  final _Trip trip;
  final VoidCallback onTap;

  const _TripCard({
    required this.trip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EBF2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A0B2E5C),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${trip.airline} · ${trip.flightNumber}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF475569),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusBadge(status: trip.status),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        trip.from,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                      Text(
                        trip.to,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        trip.date,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: navy,
                        ),
                      ),
                      Text(
                        'Booking ${trip.booking}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final _TripStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final Color background;
    final String label;

    switch (status) {
      case _TripStatus.checkInOpen:
        background = const Color(0xFF9CF1C4);
        label = 'Check-in dibuka';
        break;
      case _TripStatus.notOpen:
        background = const Color(0xFFE3EAF4);
        label = 'Belum dibuka';
        break;
      case _TripStatus.finished:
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
}