import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/room_provider.dart';
import '../../services/api_service.dart';
import '../../services/dashboard_service.dart';
import '../../widgets/language_toggle_chip.dart';
import 'my_bookings_screen.dart';
import 'search_room_screen.dart';
import 'user_dashboard_screen.dart';
import 'user_profile_screen.dart';

/// Renter (`RENTER`) shell with Home, Search, Bookings, and Profile tabs.
class UserMainShell extends StatefulWidget {
  const UserMainShell({super.key});

  @override
  State<UserMainShell> createState() => _UserMainShellState();
}

class _UserMainShellState extends State<UserMainShell> {
  int _selectedIndex = 0;
  UserDashboardData? _dashboard;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitialData());
  }

  Future<void> _loadInitialData() async {
    final token = context.read<AuthProvider>().token;
    final roomProvider = context.read<RoomProvider>();
    final favProvider = context.read<FavoriteProvider>();

    await Future.wait([
      _loadDashboard(),
      roomProvider.loadFeaturedRooms(token: token),
      favProvider.loadFavorites(token),
    ]);
  }

  Future<void> _loadDashboard() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final data =
          await context.read<DashboardService>().fetchUserDashboard(token);
      if (!mounted) return;
      setState(() {
        _dashboard = data;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Unexpected error: $e';
        _isLoading = false;
      });
    }
  }

  void _openSearchWithFilter(RoomSearchFilter filter) {
    final token = context.read<AuthProvider>().token;
    setState(() => _selectedIndex = 1);
    context.read<RoomProvider>().searchRooms(newFilter: filter, token: token);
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
      UserDashboardScreen(
        dashboard: _dashboard,
        isDashboardLoading: _isLoading,
        dashboardError: _error,
        onRefresh: _loadInitialData,
        onOpenSearch: _openSearchWithFilter,
      ),
      const SearchRoomScreen(),
      const MyBookingsScreen(),
      UserProfileScreen(onLogout: _logout),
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
            onPressed: _loadInitialData,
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
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: lang.t('tab_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.search_outlined),
            selectedIcon: const Icon(Icons.search_rounded),
            label: lang.t('tab_search'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.book_online_outlined),
            selectedIcon: const Icon(Icons.book_online_rounded),
            label: lang.t('tab_bookings'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person_rounded),
            label: lang.t('tab_profile'),
          ),
        ],
      ),
    );
  }

  String _tabTitle(int index, LanguageProvider lang) {
    switch (index) {
      case 0:
        return lang.t('renter_home');
      case 1:
        return lang.t('search_rooms');
      case 2:
        return lang.t('bookings');
      case 3:
      default:
        return lang.t('profile');
    }
  }
}
