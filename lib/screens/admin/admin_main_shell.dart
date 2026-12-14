import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/language_toggle_chip.dart';
import 'admin_dashboard_screen.dart';
import 'admin_disputes_broadcast_screen.dart';
import 'admin_user_management_screen.dart';
import 'room_moderation_screen.dart';

/// Admin (`ADMIN`) shell matching the Stitch top header & 4-tab navigation.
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
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: ThemeConfig.surfaceCard,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => Navigator.of(context)
                          .pushNamed(RouteConfig.adminProfile),
                      borderRadius: BorderRadius.circular(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${lang.t('app_name')} ${lang.t('admin')}',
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
                                Icons.verified_user_rounded,
                                size: 16,
                                color: ThemeConfig.primaryEmerald,
                              ),
                            ],
                          ),
                          Text(
                            lang.t('admin_overview'),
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
                      tooltip: lang.t('reports_and_audit'),
                      onPressed: () => Navigator.of(context)
                          .pushNamed(RouteConfig.adminReportsAudit),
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
}
