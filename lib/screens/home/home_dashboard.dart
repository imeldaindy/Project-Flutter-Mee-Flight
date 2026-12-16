import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/booking.dart';
import '../../models/booking_store.dart';
import '../../models/next_booking.dart';
import '../../models/notification_store.dart';
import '../../models/user_profile.dart';
import '../baggage/baggage_information_screen.dart';
import '../boarding_pass/open_boarding_pass.dart';
import '../flights/add_flight_screen.dart';
import '../flights/airline_selection_screen.dart';
import '../flights/flight_detail_screen.dart';
import '../flights/flight_history_screen.dart';
import '../support/help_center_screen.dart';
import '../support/request_assistance_screen.dart';
import 'notifications_screen.dart';
import 'widgets/flight_ticket_card.dart';
import 'widgets/service_card.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  /// Nama depan akun, atau "Traveler" kalau nama belum ada.
  String get _firstName {
    final parts = userProfile.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    return parts.isEmpty ? 'Traveler' : parts.first;
  }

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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Selamat Pagi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable: notificationsChanged,
                        builder: (context, _, __) {
                          final unread = unreadNotificationCount();

                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                width: 43,
                                height: 43,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.85),
                                  borderRadius:
                                      BorderRadius.circular(15),
                                ),
                                child: IconButton(
                                  onPressed: () => open(
                                    const NotificationsScreen(),
                                  ),
                                  icon: const Icon(
                                    Icons.notifications_none,
                                    color: blue,
                                  ),
                                ),
                              ),
                              if (unread > 0)
                                Positioned(
                                  top: -5,
                                  right: -5,
                                  child: IgnorePointer(
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minWidth: 20,
                                        minHeight: 20,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE5484D),
                                        borderRadius:
                                            BorderRadius.circular(10),
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        unread > 9 ? '9+' : '$unread',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Halo, $_firstName!',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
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
                child: ValueListenableBuilder<int>(
                  valueListenable: bookingsChanged,
                  builder: (context, _, __) {
                    final booking = nextBooking();

                    return FlightTicketCard(
                      booking: booking,
                      onTap: () {
                        if (booking == null) {
                          open(const AddFlightScreen());
                          return;
                        }

                        // Check-in dibuka atau sudah check-in: buka detail.
                        if (booking.status == TripStatus.checkInOpen ||
                            booking.allCheckedIn) {
                          open(FlightDetailScreen(booking: booking));
                          return;
                        }

                        final message = booking.status == TripStatus.notOpen
                            ? 'Check-in belum dibuka untuk penerbangan ini.'
                            : 'Penerbangan ini sudah selesai.';

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(message)),
                        );
                      },
                    );
                  },
                ),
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
                    const SizedBox(height: 4),
                    const Text(
                      'Semua kebutuhan bandaramu di satu tempat',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 16),

                    FeaturedServiceCard(
                      icon: Icons.check_circle_outline,
                      title: 'Check-in Online',
                      subtitle: 'Buka 24 jam sebelum terbang',
                      actionLabel: 'Mulai',
                      onTap: () =>
                          open(const AirlineSelectionScreen()),
                    ),
                    const SizedBox(height: 14),

                    SizedBox(
                      height: 146,
                      child: Row(
                        children: [
                          Expanded(
                            child: ServiceCard(
                              icon: Icons.airplane_ticket_outlined,
                              title: 'Boarding Pass',
                              subtitle: 'E-ticket kamu',
                              accent: orange,
                              onTap: () => openBoardingPass(context),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ServiceCard(
                              icon: Icons.luggage_outlined,
                              title: 'Bagasi',
                              subtitle: 'Info & aturan',
                              accent: const Color(0xFF12A594),
                              onTap: () => open(
                                const BaggageInformationScreen(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    WideServiceCard(
                      icon: Icons.accessible_forward,
                      title: 'Request Assistance',
                      subtitle: 'Kursi roda, lansia, ibu hamil',
                      accent: const Color(0xFF7C5CFC),
                      onTap: () =>
                          open(const RequestAssistanceScreen()),
                    ),
                    const SizedBox(height: 14),

                    SizedBox(
                      height: 146,
                      child: Row(
                        children: [
                          Expanded(
                            child: ServiceCard(
                              icon: Icons.help_outline,
                              title: 'Bantuan',
                              subtitle: 'FAQ & Keluhan',
                              accent: const Color(0xFFE5484D),
                              onTap: () => open(
                                const HelpCenterScreen(
                                  showBackButton: true,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: ServiceCard(
                              icon: Icons.history,
                              title: 'Riwayat',
                              subtitle: 'Penerbangan lalu',
                              accent: const Color(0xFF2F6FED),
                              onTap: () =>
                                  open(const FlightHistoryScreen()),
                            ),
                          ),
                        ],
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