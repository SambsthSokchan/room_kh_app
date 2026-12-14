import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Platform payment oversight screen matching the Stitch layout.
class AdminPaymentOversightScreen extends StatefulWidget {
  const AdminPaymentOversightScreen({super.key});

  @override
  State<AdminPaymentOversightScreen> createState() =>
      _AdminPaymentOversightScreenState();
}

class _AdminPaymentOversightScreenState
    extends State<AdminPaymentOversightScreen> {
  String _filter = 'ALL';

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

    final paidTotal = provider.allPayments
        .where((p) => p.isPaid)
        .fold<double>(0, (s, p) => s + p.totalAmount);
    final unpaidTotal = provider.allPayments
        .where((p) => !p.isPaid)
        .fold<double>(0, (s, p) => s + p.totalAmount);
    final overdueTotal = provider.allPayments
        .where((p) => p.status.toUpperCase() == 'OVERDUE')
        .fold<double>(0, (s, p) => s + p.totalAmount);

    final filtered = _filter == 'ALL'
        ? provider.allPayments
        : _filter == 'PAID'
            ? provider.allPayments.where((p) => p.isPaid).toList()
            : provider.allPayments.where((p) => !p.isPaid).toList();

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Column(
          children: [
            _OversightHeader(title: lang.t('payment_oversight')),
            const Divider(height: 1, color: ThemeConfig.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: _SummaryBox(
                          label: lang.t('paid_tab'),
                          value: MoneyUtils.formatUsdCompact(paidTotal),
                          bg: ThemeConfig.emeraldSoft,
                          fg: ThemeConfig.primaryEmerald,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryBox(
                          label: lang.t('unpaid_tab'),
                          value: MoneyUtils.formatUsdCompact(unpaidTotal),
                          bg: ThemeConfig.warningContainer,
                          fg: ThemeConfig.warningAmber,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SummaryBox(
                          label: 'Overdue',
                          value: MoneyUtils.formatUsdCompact(overdueTotal),
                          bg: ThemeConfig.errorContainer,
                          fg: ThemeConfig.errorRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Row(
                children: [
                  ('ALL', lang.t('all_filter')),
                  ('PAID', lang.t('paid_tab')),
                  ('UNPAID', lang.t('unpaid_tab')),
                ].map((item) {
                  final selected = _filter == item.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : ThemeConfig.textDark,
                        ),
                      ),
                      backgroundColor: selected
                          ? ThemeConfig.primaryEmerald
                          : ThemeConfig.surfaceCard,
                      side: selected
                          ? BorderSide.none
                          : const BorderSide(color: ThemeConfig.border),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onPressed: () => setState(() => _filter = item.$1),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: provider.isLoading && provider.allPayments.isEmpty
                  ? LoadingWidget(message: lang.t('loading'))
                  : filtered.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.payments_outlined,
                          title: lang.t('payment_oversight'),
                          message: lang.t('oversight_404_note'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          itemBuilder: (_, index) {
                            final p = filtered[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              p.roomTitle,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: ThemeConfig.textDark,
                                              ),
                                            ),
                                          ),
                                          StatusBadge(status: p.status),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color:
                                                  ThemeConfig.surfaceContainer,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              p.paymentMethod.isNotEmpty
                                                  ? p.paymentMethod
                                                  : 'KHQR',
                                              style: const TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w600,
                                                color: ThemeConfig.textMuted,
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            MoneyUtils.formatUsd(p.totalAmount),
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: p.isPaid
                                                  ? ThemeConfig.primaryEmerald
                                                  : ThemeConfig.textDark,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Platform reports & activity audit screen matching the Stitch layout.
class AdminReportsAuditScreen extends StatefulWidget {
  const AdminReportsAuditScreen({super.key});

  @override
  State<AdminReportsAuditScreen> createState() =>
      _AdminReportsAuditScreenState();
}

class _AdminReportsAuditScreenState extends State<AdminReportsAuditScreen> {
  int _segment = 0;
  String _reportType = 'SYSTEM_ACTIVITY';
  String _dateRange = 'THIS_MONTH';
  String _format = 'PDF';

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
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Column(
          children: [
            _OversightHeader(title: lang.t('reports_and_audit')),
            const Divider(height: 1, color: ThemeConfig.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: ThemeConfig.surfaceContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _AuditTabPill(
                        label: lang.t('financial_summary'),
                        selected: _segment == 0,
                        onTap: () => setState(() => _segment = 0),
                      ),
                    ),
                    Expanded(
                      child: _AuditTabPill(
                        label: lang.t('reports_and_audit'),
                        selected: _segment == 1,
                        onTap: () => setState(() => _segment = 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _segment == 0
                  ? ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  lang.t('reports_and_audit'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                DropdownButtonFormField<String>(
                                  initialValue: _reportType,
                                  decoration: const InputDecoration(
                                    labelText: 'Report Type',
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'SYSTEM_ACTIVITY',
                                      child: Text('System Activity Logs'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'MONTHLY_REVENUE',
                                      child: Text('Monthly Revenue'),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _reportType = v);
                                    }
                                  },
                                ),
                                const SizedBox(height: 12),
                                GridView.count(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 8,
                                  mainAxisSpacing: 8,
                                  childAspectRatio: 3.4,
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  children: [
                                    ('LAST_7', 'Last 7 Days'),
                                    ('THIS_MONTH', 'This Month'),
                                    ('LAST_3M', 'Last 3 Months'),
                                    ('THIS_YEAR', 'This Year'),
                                  ].map((r) {
                                    final selected = _dateRange == r.$1;
                                    return _ExportOptionPill(
                                      label: r.$2,
                                      selected: selected,
                                      onTap: () =>
                                          setState(() => _dateRange = r.$1),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: ['PDF', 'CSV', 'Excel'].map((fmt) {
                                    final selected = _format == fmt;
                                    return Expanded(
                                      child: Padding(
                                        padding: EdgeInsets.only(
                                          right: fmt == 'Excel' ? 0 : 8,
                                        ),
                                        child: _ExportOptionPill(
                                          label: fmt,
                                          selected: selected,
                                          onTap: () =>
                                              setState(() => _format = fmt),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 14),
                                CustomButton(
                                  label: 'Export $_format',
                                  icon: Icons.download_rounded,
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '$_reportType ($_format) queued',
                                        ),
                                        backgroundColor:
                                            ThemeConfig.primaryEmerald,
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Recent Exports',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: ThemeConfig.textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const _ExportHistoryCard(
                          fileName: 'activity_dec_2026.pdf',
                          meta: '2.4 MB • Today, 09:30 AM',
                          isPdf: true,
                        ),
                        const SizedBox(height: 10),
                        const _ExportHistoryCard(
                          fileName: 'revenue_nov_2026.xlsx',
                          meta: '1.8 MB • 3 Dec, 04:15 PM',
                          isPdf: false,
                        ),
                      ],
                    )
                  : provider.isLoading && provider.activityLogs.isEmpty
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
                                final action =
                                    (log['action'] ?? 'LOG').toString();
                                final isNegative = action
                                        .toUpperCase()
                                        .contains('SUSPEND') ||
                                    action.toUpperCase().contains('BLOCK') ||
                                    action.toUpperCase().contains('REJECT');
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Card(
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: isNegative
                                            ? ThemeConfig.errorContainer
                                            : ThemeConfig.emeraldSoft,
                                        child: Icon(
                                          isNegative
                                              ? Icons.block_rounded
                                              : Icons
                                                  .check_circle_outline_rounded,
                                          size: 20,
                                          color: isNegative
                                              ? ThemeConfig.errorRed
                                              : ThemeConfig.primaryEmerald,
                                        ),
                                      ),
                                      title: Text(
                                        action,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      subtitle: Text(
                                        (log['details'] ?? '').toString(),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OversightHeader extends StatelessWidget {
  final String title;

  const _OversightHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        children: [
          Material(
            color: ThemeConfig.surfaceCard,
            shape: const CircleBorder(
              side: BorderSide(color: ThemeConfig.border),
            ),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 20),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: ThemeConfig.textDark,
              ),
            ),
          ),
          const LanguageToggleChip(),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String value;
  final Color bg;
  final Color fg;

  const _SummaryBox({
    required this.label,
    required this.value,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _AuditTabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _AuditTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? ThemeConfig.surfaceCard : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? ThemeConfig.textDark : ThemeConfig.textMuted,
          ),
        ),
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
  final _feeCtrl = TextEditingController(text: '3.5');
  final _elecCtrl = TextEditingController(text: '0.25');
  final _waterCtrl = TextEditingController(text: '0.50');
  bool _maintenanceMode = false;
  bool _autoApprove = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _feeCtrl.dispose();
    _elecCtrl.dispose();
    _waterCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _maintenanceMode = prefs.getBool('admin_maintenance_mode') ?? false;
      _autoApprove = prefs.getBool('admin_auto_approve_rooms') ?? false;
      _feeCtrl.text = prefs.getString('admin_platform_fee') ?? '3.5';
      _elecCtrl.text = prefs.getString('admin_max_elec') ?? '0.25';
      _waterCtrl.text = prefs.getString('admin_max_water') ?? '0.50';
    });
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('admin_maintenance_mode', _maintenanceMode);
    await prefs.setBool('admin_auto_approve_rooms', _autoApprove);
    await prefs.setString('admin_platform_fee', _feeCtrl.text.trim());
    await prefs.setString('admin_max_elec', _elecCtrl.text.trim());
    await prefs.setString('admin_max_water', _waterCtrl.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.read<LanguageProvider>().t('save_changes')),
        backgroundColor: ThemeConfig.primaryEmerald,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Column(
          children: [
            _OversightHeader(title: lang.t('platform_settings')),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            lang.t('platform_settings'),
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _feeCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Platform Fee (%)',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _elecCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Max Elec (\$/kWh)',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextField(
                                  controller: _waterCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Max Water (\$/m³)',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: Text(lang.t('auto_approve_rooms')),
                          value: _autoApprove,
                          activeThumbColor: ThemeConfig.primaryEmerald,
                          onChanged: (v) => setState(() => _autoApprove = v),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          title: Text(
                            lang.t('maintenance_mode'),
                            style: const TextStyle(color: ThemeConfig.errorRed),
                          ),
                          value: _maintenanceMode,
                          activeThumbColor: ThemeConfig.errorRed,
                          onChanged: (v) =>
                              setState(() => _maintenanceMode = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  CustomButton(
                    label: lang.t('save_changes'),
                    onPressed: _saveAll,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Admin profile screen matching the Stitch layout with `EN | KH`, Change Password, and Sign Out.
class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Column(
          children: [
            _OversightHeader(title: lang.t('admin_profile')),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: ThemeConfig.primaryEmerald,
                        child: const Icon(
                          Icons.admin_panel_settings_outlined,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        user?.fullName ?? 'Admin',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(user?.email ?? ''),
                      trailing:
                          user != null ? StatusBadge(status: user.status) : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.tune_rounded,
                            color: ThemeConfig.primaryEmerald,
                          ),
                          title: Text(lang.t('platform_settings')),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context)
                              .pushNamed(RouteConfig.adminPlatformSettings),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                            Icons.history_rounded,
                            color: ThemeConfig.primaryEmerald,
                          ),
                          title: Text(lang.t('reports_and_audit')),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context)
                              .pushNamed(RouteConfig.adminReportsAudit),
                        ),
                        const Divider(height: 1),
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
                  SizedBox(
                    height: 46,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await context.read<AuthProvider>().logout();
                        if (!context.mounted) return;
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          RouteConfig.login,
                          (_) => false,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: ThemeConfig.errorRed,
                        side: const BorderSide(color: ThemeConfig.errorRed),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.logout_rounded, size: 18),
                      label: Text(
                        lang.t('sign_out'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExportOptionPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ExportOptionPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? ThemeConfig.emeraldSoft : ThemeConfig.surfaceCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? ThemeConfig.primaryEmerald : ThemeConfig.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected ? ThemeConfig.primaryEmerald : ThemeConfig.textDark,
          ),
        ),
      ),
    );
  }
}

class _ExportHistoryCard extends StatelessWidget {
  final String fileName;
  final String meta;
  final bool isPdf;

  const _ExportHistoryCard({
    required this.fileName,
    required this.meta,
    required this.isPdf,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isPdf
                    ? ThemeConfig.errorContainer
                    : ThemeConfig.emeraldSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isPdf
                    ? Icons.picture_as_pdf_outlined
                    : Icons.table_chart_outlined,
                color:
                    isPdf ? ThemeConfig.errorRed : ThemeConfig.primaryEmerald,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    style: const TextStyle(
                      fontSize: 12,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: ThemeConfig.emeraldSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Ready',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: ThemeConfig.primaryEmerald,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
