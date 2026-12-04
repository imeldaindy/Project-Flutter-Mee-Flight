import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/booking.dart';
import '../../widgets/input_field.dart';
import '../../widgets/main_button.dart';
import 'flight_detail_screen.dart';

class _Airline {
  final String name;
  final String logo;

  const _Airline(this.name, this.logo);
}

const List<_Airline> _airlines = [
  _Airline(
    'Garuda Indonesia',
    'assets/images/logo/garuda_indonesia.png',
  ),
  _Airline(
    'Batik Air',
    'assets/images/logo/batik_air.png',
  ),
  _Airline(
    'Lion Air',
    'assets/images/logo/lion_air.png',
  ),
  _Airline(
    'AirAsia',
    'assets/images/logo/airasia.png',
  ),
  _Airline(
    'Citilink',
    'assets/images/logo/citilink.png',
  ),
  _Airline(
    'Super Air Jet',
    'assets/images/logo/super_air_jet.png',
  ),
];

class AirlineSelectionScreen extends StatefulWidget {
  const AirlineSelectionScreen({super.key});

  @override
  State<AirlineSelectionScreen> createState() =>
      _AirlineSelectionScreenState();
}

class _AirlineSelectionScreenState
    extends State<AirlineSelectionScreen> {
  int selectedIndex = 0;

  final bookingController = TextEditingController();
  final lastNameController = TextEditingController();

  @override
  void dispose() {
    bookingController.dispose();
    lastNameController.dispose();
    super.dispose();
  }

  void search() {
    if (bookingController.text.trim().isEmpty ||
        lastNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Isi kode booking dan nama belakang terlebih dahulu.',
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FlightDetailScreen(
          booking: Booking.sample(
            code: bookingController.text.trim().toUpperCase(),
          ),
        ),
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
                      itemCount: _airlines.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 2.4,
                      ),
                      itemBuilder: (context, index) {
                        return _AirlineCard(
                          airline: _airlines[index],
                          selected: index == selectedIndex,
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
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
  final _Airline airline;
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