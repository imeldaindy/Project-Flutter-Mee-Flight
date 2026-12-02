import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../baggage/baggage_information_screen.dart';
import '../boarding_pass/boarding_pass_screen.dart';
import '../flights/airline_selection_screen.dart';
import '../flights/flight_history_screen.dart';
import '../support/help_center_screen.dart';
import '../support/request_assistance_screen.dart';
import 'widgets/flight_ticket_card.dart';
import 'widgets/service_card.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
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
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 17),
                child: FlightTicketCard(),
              ),
            ),

            Transform.translate(
              offset: const Offset(0, -65),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Layanan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 27),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 38,
                      crossAxisSpacing: 35,
                      childAspectRatio: 0.98,
                      children: [
                        ServiceCard(
                          icon: Icons.check,
                          title: 'Check-in Online',
                          subtitle: 'Buka 24 jam sebelum terbang',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AirlineSelectionScreen(),
                              ),
                            );
                          },
                        ),
                        ServiceCard(
                          icon: Icons.airplane_ticket_outlined,
                          title: 'Boarding Pass',
                          subtitle: 'E-ticket kamu',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const BoardingPassScreen(),
                              ),
                            );
                          },
                        ),
                        ServiceCard(
                          icon: Icons.luggage_outlined,
                          title: 'Bagasi',
                          subtitle: 'Info & aturan',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const BaggageInformationScreen(),
                              ),
                            );
                          },
                        ),
                        ServiceCard(
                          icon: Icons.person_outline,
                          title: 'Request Assistance',
                          subtitle: 'Kursi roda, lansia, ibu hamil',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const RequestAssistanceScreen(),
                              ),
                            );
                          },
                        ),
                        ServiceCard(
                          icon: Icons.question_mark,
                          title: 'Help Center',
                          subtitle: 'FAQ & Keluhan',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const HelpCenterScreen(),
                              ),
                            );
                          },
                        ),
                        ServiceCard(
                          icon: Icons.history,
                          title: 'Riwayat',
                          subtitle: 'Penerbangan lalu',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const FlightHistoryScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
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