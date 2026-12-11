import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Platform payment oversight screen with graceful 404 fallback.
class AdminPaymentOversightScreen extends StatefulWidget {
  const AdminPaymentOversightScreen({super.key});

  @override
  State<AdminPaymentOversightScreen> createState() =>
      _AdminPaymentOversightScreenState();
}

class _AdminPaymentOversightScreenState
    extends State<AdminPaymentOversightScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null) context.read<AdminProvider>().loadOversight(token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('payment_oversight')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: provider.isLoading && provider.allPayments.isEmpty
          ? LoadingWidget(message: lang.t('loading'))
          : provider.allPayments.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.payments_outlined,
                  title: lang.t('payment_oversight'),
                  message: lang.t('oversight_404_note'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.allPayments.length,
                  itemBuilder: (_, index) {
                    final p = provider.allPayments[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          title: Text(p.roomTitle),
                          subtitle: Text(MoneyUtils.formatUsd(p.totalAmount)),
                          trailing: StatusBadge(status: p.status),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

/// Platform reports & activity audit screen with graceful 404 fallback.
class AdminReportsAuditScreen extends StatefulWidget {
  const AdminReportsAuditScreen({super.key});

  @override
  State<AdminReportsAuditScreen> createState() =>
      _AdminReportsAuditScreenState();
}

class _AdminReportsAuditScreenState extends State<AdminReportsAuditScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null) context.read<AdminProvider>().loadOversight(token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('reports_and_audit')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: provider.isLoading && provider.activityLogs.isEmpty
          ? LoadingWidget(message: lang.t('loading'))
          : provider.activityLogs.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.analytics_outlined,
                  title: lang.t('reports_and_audit'),
                  message: lang.t('oversight_404_note'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.activityLogs.length,
                  itemBuilder: (_, i) {
                    final log = provider.activityLogs[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Card(
                        child: ListTile(
                          title: Text((log['action'] ?? 'LOG').toString()),
                          subtitle: Text((log['details'] ?? '').toString()),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

/// Local platform settings persisted via `SharedPreferences`.
class AdminPlatformSettingsScreen extends StatefulWidget {
  const AdminPlatformSettingsScreen({super.key});

  @override
  State<AdminPlatformSettingsScreen> createState() =>
      _AdminPlatformSettingsScreenState();
}

class _AdminPlatformSettingsScreenState
    extends State<AdminPlatformSettingsScreen> {
  bool _maintenanceMode = false;
  bool _autoApprove = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _maintenanceMode = prefs.getBool('admin_maintenance_mode') ?? false;
      _autoApprove = prefs.getBool('admin_auto_approve_rooms') ?? false;
    });
  }

  Future<void> _save(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('platform_settings')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(lang.t('maintenance_mode')),
                  value: _maintenanceMode,
                  activeThumbColor: ThemeConfig.primaryEmerald,
                  onChanged: (v) {
                    setState(() => _maintenanceMode = v);
                    _save('admin_maintenance_mode', v);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(lang.t('auto_approve_rooms')),
                  value: _autoApprove,
                  activeThumbColor: ThemeConfig.primaryEmerald,
                  onChanged: (v) {
                    setState(() => _autoApprove = v);
                    _save('admin_auto_approve_rooms', v);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Admin profile screen with `EN | KH`, Change Password, and Sign Out.
class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('admin_profile')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: ThemeConfig.emeraldSoft,
                child: const Icon(
                  Icons.admin_panel_settings_outlined,
                  color: ThemeConfig.primaryEmerald,
                ),
              ),
              title: Text(
                user?.fullName ?? 'Admin',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(user?.email ?? ''),
              trailing: user != null ? StatusBadge(status: user.status) : null,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.lock_outline,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('change_password_title')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.changePassword),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.language_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('preferred_language')),
                  trailing: const LanguageToggleChip(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(RouteConfig.login, (_) => false);
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(lang.t('sign_out')),
          ),
        ],
      ),
    );
  }
}
