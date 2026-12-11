import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/language_toggle_chip.dart';
import 'incoming_bookings_screen.dart';
import 'landlord_dashboard_screen.dart';
import 'landlord_monthly_billing_screen.dart';
import 'landlord_room_management_screen.dart';

/// Landlord (`LANDLORD`) shell with Dashboard, Rooms, Bookings, and Billing tabs.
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

  Future<void> _logout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(RouteConfig.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    final pages = [
      LandlordDashboardScreen(onRefresh: _refreshAll),
      const LandlordRoomManagementScreen(),
      const IncomingBookingsScreen(),
      const LandlordMonthlyBillingScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_tabTitle(_selectedIndex, lang)),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 4),
            child: Center(child: LanguageToggleChip()),
          ),
          IconButton(
            tooltip: lang.t('refresh'),
            onPressed: _refreshAll,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: lang.t('sign_out'),
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: pages[_selectedIndex],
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

  String _tabTitle(int index, LanguageProvider lang) {
    switch (index) {
      case 0:
        return lang.t('landlord_dashboard');
      case 1:
        return lang.t('rooms');
      case 2:
        return lang.t('bookings');
      case 3:
      default:
        return lang.t('billing');
    }
  }
}
