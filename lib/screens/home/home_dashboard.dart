import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/booking.dart';
import '../baggage/baggage_information_screen.dart';
import '../boarding_pass/boarding_pass_screen.dart';
import '../flights/airline_selection_screen.dart';
import '../flights/flight_detail_screen.dart';
import '../flights/flight_history_screen.dart';
import '../support/help_center_screen.dart';
import '../support/request_assistance_screen.dart';
import 'widgets/flight_ticket_card.dart';
import 'widgets/service_card.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    void open(Widget page) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => page),
      );
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 230,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
              decoration: const BoxDecoration(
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Selamat Pagi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.85),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Belum ada notifikasi baru.',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.notifications_none,
                            color: blue,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Halo, Traveler!',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            Transform.translate(
              offset: const Offset(0, -83),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17),
                child: FlightTicketCard(
                  onTap: () => open(
                    FlightDetailScreen(
                      booking: Booking.sample(code: 'MF7K2P'),
                    ),
                  ),
                ),
              ),
            ),

            Transform.translate(
              offset: const Offset(0, -65),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(left: 3),
                      child: Text(
                        'Layanan',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Material(
                      color: Colors.white,
                      elevation: 2,
                      shadowColor: navy.withOpacity(0.18),
                      surfaceTintColor: Colors.transparent,
                      borderRadius: BorderRadius.circular(28),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 12,
                        ),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ServiceCard(
                                    icon: Icons.check_circle_outline,
                                    title: 'Check-in Online',
                                    accent: blue,
                                    onTap: () => open(
                                      const AirlineSelectionScreen(),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ServiceCard(
                                    icon:
                                        Icons.airplane_ticket_outlined,
                                    title: 'Boarding Pass',
                                    accent: orange,
                                    onTap: () => open(
                                      const BoardingPassScreen(),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ServiceCard(
                                    icon: Icons.luggage_outlined,
                                    title: 'Bagasi',
                                    accent: const Color(0xFF12A594),
                                    onTap: () => open(
                                      const BaggageInformationScreen(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: ServiceCard(
                                    icon: Icons.accessible_forward,
                                    title: 'Request Assistance',
                                    accent: const Color(0xFF7C5CFC),
                                    onTap: () => open(
                                      const RequestAssistanceScreen(),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ServiceCard(
                                    icon: Icons.help_outline,
                                    title: 'Bantuan',
                                    accent: const Color(0xFFE5484D),
                                    onTap: () => open(
                                      const HelpCenterScreen(),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: ServiceCard(
                                    icon: Icons.history,
                                    title: 'Riwayat',
                                    accent: const Color(0xFF2F6FED),
                                    onTap: () => open(
                                      const FlightHistoryScreen(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}