import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/language_toggle_chip.dart';
import 'admin_dashboard_screen.dart';
import 'admin_disputes_broadcast_screen.dart';
import 'admin_user_management_screen.dart';
import 'room_moderation_screen.dart';

/// Admin (`ADMIN`) shell with Overview, Moderation, Users, and Comms tabs.
class AdminMainShell extends StatefulWidget {
  const AdminMainShell({super.key});

  @override
  State<AdminMainShell> createState() => _AdminMainShellState();
}

class _AdminMainShellState extends State<AdminMainShell> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshAll());
  }

  Future<void> _refreshAll() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<AdminProvider>().loadDashboard(token);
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
      AdminDashboardScreen(
        onRefresh: _refreshAll,
        onOpenModeration: () => setState(() => _selectedIndex = 1),
      ),
      const RoomModerationScreen(),
      const AdminUserManagementScreen(),
      const AdminDisputesBroadcastScreen(),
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
            icon: const Icon(Icons.analytics_outlined),
            selectedIcon: const Icon(Icons.analytics_rounded),
            label: lang.t('tab_overview'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.fact_check_outlined),
            selectedIcon: const Icon(Icons.fact_check_rounded),
            label: lang.t('tab_moderation'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.people_outline),
            selectedIcon: const Icon(Icons.people_rounded),
            label: lang.t('tab_users'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.forum_outlined),
            selectedIcon: const Icon(Icons.forum_rounded),
            label: lang.t('tab_comms'),
          ),
        ],
      ),
    );
  }

  String _tabTitle(int index, LanguageProvider lang) {
    switch (index) {
      case 0:
        return lang.t('admin_overview');
      case 1:
        return lang.t('moderation');
      case 2:
        return lang.t('users');
      case 3:
      default:
        return lang.t('comms');
    }
  }
}
