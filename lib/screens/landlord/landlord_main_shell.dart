import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/language_toggle_chip.dart';
import 'incoming_bookings_screen.dart';
import 'landlord_dashboard_screen.dart';
import 'landlord_monthly_billing_screen.dart';
import 'landlord_room_management_screen.dart';

/// Landlord (`LANDLORD`) shell matching the Stitch top header & 4-tab navigation.
class LandlordMainShell extends StatefulWidget {
  const LandlordMainShell({super.key});

  @override
  State<LandlordMainShell> createState() => _LandlordMainShellState();
}

class _LandlordMainShellState extends State<LandlordMainShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshAll());
  }

  Future<void> _refreshAll() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    final provider = context.read<LandlordProvider>();
    await Future.wait([
      provider.loadDashboard(token),
      provider.loadMyRooms(token),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final landlord = context.watch<LandlordProvider>();

    final businessName = landlord.dashboard?.businessName ??
        auth.user?.fullName ??
        lang.t('landlord');

    final pages = [
      LandlordDashboardScreen(
        onRefresh: _refreshAll,
        onOpenTab: (i) => setState(() => _selectedIndex = i),
      ),
      const LandlordRoomManagementScreen(),
      const IncomingBookingsScreen(),
      const LandlordMonthlyBillingScreen(),
    ];

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Shared Stitch Landlord header
            Container(
              color: ThemeConfig.surfaceCard,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteConfig.landlordProfile),
                      borderRadius: BorderRadius.circular(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  businessName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.verified_rounded,
                                size: 16,
                                color: ThemeConfig.primaryEmerald,
                              ),
                            ],
                          ),
                          Text(
                            lang.t('landlord'),
                            style: const TextStyle(
                              fontSize: 12,
                              color: ThemeConfig.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const LanguageToggleChip(),
                  const SizedBox(width: 8),
                  Material(
                    color: ThemeConfig.surfaceCard,
                    shape: const CircleBorder(
                      side: BorderSide(color: ThemeConfig.border),
                    ),
                    child: IconButton(
                      tooltip: lang.t('notifications'),
                      onPressed: () => Navigator.of(context)
                          .pushNamed(RouteConfig.landlordNotifications),
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        color: ThemeConfig.textDark,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(child: pages[_selectedIndex]),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard_rounded),
            label: lang.t('tab_dashboard'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.meeting_room_outlined),
            selectedIcon: const Icon(Icons.meeting_room_rounded),
            label: lang.t('tab_rooms'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note_rounded),
            label: lang.t('tab_bookings'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.payments_outlined),
            selectedIcon: const Icon(Icons.payments_rounded),
            label: lang.t('tab_billing'),
          ),
        ],
      ),
    );
  }
}
