import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_colors.dart';
import '../../models/booking.dart';
import '../../models/booking_store.dart';
import '../../widgets/checkin_stepper.dart';
import '../../widgets/main_button.dart';
import 'baggage_selection_screen.dart';

enum _SeatStatus { available, occupied, selected }

class SeatSelectionScreen extends StatefulWidget {
  final Booking booking;

  const SeatSelectionScreen({super.key, required this.booking});

  @override
  State<SeatSelectionScreen> createState() =>
      _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  static const int _rows = 7;
  static const List<String> _leftColumns = ['A', 'B', 'C'];
  static const List<String> _rightColumns = ['D', 'E', 'F'];

  Booking get booking => widget.booking;

  late final List<Passenger> passengers = booking.selectedPassengers;

  int activeIndex = 0;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _refreshSeats();
  }

  /// Mengambil kursi terisi terbaru dari server. Kalau kursi pilihan
  /// ternyata sudah diambil orang lain, pilihannya dilepas.
  Future<void> _refreshSeats() async {
    try {
      await refreshOccupiedSeats(booking);

      if (!mounted) return;

      setState(() {
        for (final passenger in passengers) {
          final seat = passenger.seat;
          if (seat != null && booking.occupiedSeats.contains(seat)) {
            passenger.seat = null;
          }
        }
      });
    } on ApiException {
      // Gagal terhubung: tetap pakai data kursi terakhir.
    }
  }

  String _firstName(Passenger passenger) {
    return passenger.name.trim().split(RegExp(r'\s+')).first;
  }

  Passenger? _ownerOf(String seat) {
    for (final passenger in passengers) {
      if (passenger.seat == seat) return passenger;
    }
    return null;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onSeatTap(String seat) {
    if (booking.occupiedSeats.contains(seat)) {
      _showMessage('Kursi $seat sudah terisi.');
      return;
    }

    final active = passengers[activeIndex];
    final owner = _ownerOf(seat);

    if (owner != null && owner != active) {
      _showMessage(
        'Kursi $seat sudah dipilih ${_firstName(owner)}.',
      );
      return;
    }

    setState(() {
      if (active.seat == seat) {
        // Ketuk kursi sendiri sekali lagi untuk membatalkan.
        active.seat = null;
        return;
      }

      active.seat = seat;

      // Pindah ke penumpang berikutnya yang belum punya kursi.
      for (int step = 1; step < passengers.length; step++) {
        final next = (activeIndex + step) % passengers.length;
        if (passengers[next].seat == null) {
          activeIndex = next;
          break;
        }
      }
    });
  }

  Future<void> _next() async {
    if (_checking) return;

    final missing =
        passengers.where((passenger) => passenger.seat == null).toList();

    if (missing.isNotEmpty) {
      _showMessage('${_firstName(missing.first)} belum memilih kursi.');
      return;
    }

    setState(() => _checking = true);

    try {
      await verifySeats(booking);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BaggageSelectionScreen(booking: booking),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      _showMessage(e.message);
      _refreshSeats();
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  String get _summary {
    final chosen = passengers
        .where((passenger) => passenger.seat != null)
        .map((passenger) => '${passenger.initials} ${passenger.seat}')
        .toList();

    return chosen.isEmpty ? '-' : chosen.join(' · ');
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
              child: CheckInStepper(currentStep: 1),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        for (int i = 0; i < passengers.length; i++)
                          _PassengerChip(
                            label:
                                '${_firstName(passengers[i])} · ${passengers[i].seat ?? '-'}',
                            active: i == activeIndex,
                            onTap: () {
                              setState(() {
                                activeIndex = i;
                              });
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxWidth: 340),
                        child: _buildSeatMap(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _LegendItem(
                          fill: Colors.white,
                          border: Color(0xFFD3DEEF),
                          label: 'Tersedia',
                        ),
                        SizedBox(width: 22),
                        _LegendItem(
                          fill: Color(0xFFD3E3F8),
                          border: Color(0xFFD3E3F8),
                          label: 'Terisi',
                        ),
                        SizedBox(width: 22),
                        _LegendItem(
                          fill: Color(0xFF1F6FE0),
                          border: Color(0xFF1F6FE0),
                          label: 'Dipilih',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Kursi dipilih',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            _summary,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  MainButton(
                    text: _checking
                        ? 'Memeriksa kursi...'
                        : 'Lanjut ke Bagasi',
                    onPressed: _next,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeatMap() {
    return Column(
      children: [
        for (int row = 1; row <= _rows; row++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (final letter in _leftColumns)
                  _buildSeatCell('$row$letter'),
                SizedBox(
                  width: 36,
                  child: Center(
                    child: Text(
                      '$row',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
                for (final letter in _rightColumns)
                  _buildSeatCell('$row$letter'),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSeatCell(String seat) {
    final owner = _ownerOf(seat);

    final _SeatStatus status;
    if (booking.occupiedSeats.contains(seat)) {
      status = _SeatStatus.occupied;
    } else if (owner != null) {
      status = _SeatStatus.selected;
    } else {
      status = _SeatStatus.available;
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: AspectRatio(
          aspectRatio: 1,
          child: _SeatBox(
            status: status,
            label: owner?.initials ?? '',
            onTap: () => _onSeatTap(seat),
          ),
        ),
      ),
    );
  }
}

class _SeatBox extends StatelessWidget {
  final _SeatStatus status;
  final String label;
  final VoidCallback onTap;

  const _SeatBox({
    required this.status,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color fill;
    final Color border;

    switch (status) {
      case _SeatStatus.available:
        fill = Colors.white;
        border = const Color(0xFFD3DEEF);
        break;
      case _SeatStatus.occupied:
        fill = const Color(0xFFD3E3F8);
        border = const Color(0xFFD3E3F8);
        break;
      case _SeatStatus.selected:
        fill = const Color(0xFF1F6FE0);
        border = const Color(0xFF1F6FE0);
        break;
    }

    return Material(
      color: fill,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class _PassengerChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _PassengerChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: active ? const Color(0xFFDDEBFF) : Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(
          color: active ? blue : const Color(0xFFBDBDBD),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 12,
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

class _LegendItem extends StatelessWidget {
  final Color fill;
  final Color border;
  final String label;

  const _LegendItem({
    required this.fill,
    required this.border,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: border),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: navy,
          ),
        ),
      ],
    );
  }
}