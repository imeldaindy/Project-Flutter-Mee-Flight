import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/airline.dart';
import '../../models/booking.dart';
import '../../models/booking_store.dart';
import '../../widgets/input_field.dart';
import '../../widgets/main_button.dart';
import 'add_flight_screen.dart';
import 'flight_detail_screen.dart';

class AirlineSelectionScreen extends StatefulWidget {
  const AirlineSelectionScreen({super.key});

  @override
  State<AirlineSelectionScreen> createState() =>
      _AirlineSelectionScreenState();
}

class _AirlineSelectionScreenState
    extends State<AirlineSelectionScreen> {
  int selectedIndex = 0;
  bool notFound = false;

  final bookingController = TextEditingController();
  final lastNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    bookingController.addListener(_clearNotFound);
    lastNameController.addListener(_clearNotFound);
  }

  @override
  void dispose() {
    bookingController.dispose();
    lastNameController.dispose();
    super.dispose();
  }

  void _clearNotFound() {
    if (notFound) {
      setState(() => notFound = false);
    }
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void search() {
    if (bookingController.text.trim().isEmpty ||
        lastNameController.text.trim().isEmpty) {
      _showMessage('Isi kode booking dan nama belakang terlebih dahulu.');
      return;
    }

    final booking = findBooking(
      airline: airlines[selectedIndex].name,
      code: bookingController.text,
      lastName: lastNameController.text,
    );

    if (booking == null) {
      setState(() => notFound = true);
      return;
    }

    setState(() => notFound = false);

    switch (booking.status) {
      case TripStatus.finished:
        _showMessage('Penerbangan ini sudah selesai.');
        return;
      case TripStatus.notOpen:
        _showMessage(
          'Check-in belum dibuka. Check-in dibuka 24 jam sebelum keberangkatan.',
        );
        return;
      case TripStatus.checkInOpen:
        break;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FlightDetailScreen(booking: booking),
      ),
    );
  }

  Future<void> _addFlight() async {
    final added = await Navigator.push<Booking>(
      context,
      MaterialPageRoute(
        builder: (_) => AddFlightScreen(
          initialAirlineIndex: selectedIndex,
          initialCode: bookingController.text.trim().toUpperCase(),
        ),
      ),
    );

    if (added == null || !mounted) return;

    final index = airlines.indexWhere((a) => a.name == added.airline);

    setState(() {
      if (index >= 0) selectedIndex = index;
      notFound = false;
    });

    bookingController.text = added.code;
    lastNameController.text = lastNameOf(added.passengers.first.name);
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pilih maskapai penerbanganmu',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 14),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: airlines.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 2.4,
                      ),
                      itemBuilder: (context, index) {
                        return _AirlineCard(
                          airline: airlines[index],
                          selected: index == selectedIndex,
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                              notFound = false;
                            });
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                    InputField(
                      label: 'Kode booking',
                      hint: 'K7P2QX',
                      controller: bookingController,
                    ),
                    const SizedBox(height: 22),
                    InputField(
                      label: 'Nama belakang',
                      hint: 'Rasendria',
                      controller: lastNameController,
                    ),
                    if (notFound) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Pemesanan tidak ditemukan. Periksa maskapai, '
                        'kode booking, dan nama belakang.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFFD32F2F),
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _addFlight,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 36),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        alignment: Alignment.centerLeft,
                      ),
                      child: const Text(
                        'Belum terdaftar? Tambah penerbangan',
                        style: TextStyle(fontSize: 14, color: blue),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: MainButton(
                text: 'Cari Penerbangan',
                onPressed: search,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AirlineCard extends StatelessWidget {
  final Airline airline;
  final bool selected;
  final VoidCallback onTap;

  const _AirlineCard({
    required this.airline,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFDDEBFF) : Colors.white,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? blue : const Color(0xFFE3E8F0),
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: selected
                      ? Colors.white
                      : const Color(0xFFE3EEFB),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Image.asset(
                  airline.logo,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.flight,
                      color: blue,
                      size: 24,
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  airline.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: navy,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}