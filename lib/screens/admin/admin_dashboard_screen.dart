import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/admin_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/dashboard_widgets.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';

/// Admin Overview tab with 2x2 KPIs, pending alert banner, financial summary, and quick links.
class AdminDashboardScreen extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenModeration;

  const AdminDashboardScreen({
    super.key,
    required this.onRefresh,
    required this.onOpenModeration,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<AdminProvider>();

    if (provider.isLoading && provider.dashboard == null) {
      return LoadingWidget(message: lang.t('loading'));
    }
    if (provider.error != null && provider.dashboard == null) {
      return ErrorStateWidget(
        title: lang.t('unable_to_load_dashboard'),
        message: provider.error!,
        retryLabel: lang.t('retry'),
        onRetry: onRefresh,
      );
    }

    final data = provider.dashboard;
    if (data == null) {
      return ErrorStateWidget(
        title: lang.t('unable_to_load_dashboard'),
        message: lang.t('no_dashboard_data'),
        retryLabel: lang.t('retry'),
        onRetry: onRefresh,
      );
    }

    final pendingTotal =
        data.pendingModerationRooms + data.pendingLandlordRequests;

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lang.t('admin_overview'),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: ThemeConfig.textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: ThemeConfig.emeraldSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  DateFormat('MMM yyyy').format(DateTime.now()),
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: ThemeConfig.primaryEmerald,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (pendingTotal > 0) ...[
            Card(
              color: ThemeConfig.warningContainer,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(
                  Icons.pending_actions_rounded,
                  color: ThemeConfig.warningAmber,
                ),
                title: Text(
                  lang.t('pending_action_needed'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ThemeConfig.warningAmber,
                  ),
                ),
                subtitle: Text(
                  '${data.pendingModerationRooms} ${lang.t('rooms')} • ${data.pendingLandlordRequests} ${lang.t('landlord_upgrades_tab')}',
                ),
                trailing: const Icon(
                  Icons.chevron_right_rounded,
                  color: ThemeConfig.warningAmber,
                ),
                onTap: onOpenModeration,
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 2x2 KPI grid
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.24,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              KpiStatCard(
                label: lang.t('total_users'),
                value: '${data.totalUsers}',
                icon: Icons.people_outline,
                subtitle:
                    '${data.activeRenters} / ${data.activeLandlords}',
              ),
              KpiStatCard(
                label: lang.t('total_rooms'),
                value: '${data.totalRooms}',
                icon: Icons.apartment_outlined,
                subtitle:
                    '${data.approvedVacantRooms} ${lang.t('vacant_label')} • ${data.approvedOccupiedRooms} ${lang.t('occupied_label')}',
              ),
              KpiStatCard(
                label: lang.t('active_contracts'),
                value: '${data.activeContracts}',
                icon: Icons.description_outlined,
                subtitle:
                    '${data.pendingBookings} ${lang.t('pending_bookings')}',
              ),
              KpiStatCard(
                label: lang.t('reports_queue'),
                value:
                    '${data.pendingRoomReports + data.pendingDisputeReports + data.pendingSupportRequests}',
                icon: Icons.flag_outlined,
                accentColor: ThemeConfig.warningAmber,
                badgeBackground: ThemeConfig.warningContainer,
                subtitle:
                    '${data.pendingRoomReports} / ${data.pendingDisputeReports} / ${data.pendingSupportRequests}',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Financial breakdown card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lang.t('financial_summary'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Text(
                        'USD',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ThemeConfig.primaryEmerald,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: ThemeConfig.emeraldSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.t('paid_revenue'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: ThemeConfig.primaryEmerald,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                MoneyUtils.formatUsdCompact(
                                  data.totalPaidRevenue,
                                ),
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: ThemeConfig.primaryEmerald,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: ThemeConfig.warningContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.t('unpaid_amount'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: ThemeConfig.warningAmber,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                MoneyUtils.formatUsdCompact(
                                  data.totalUnpaidAmount,
                                ),
                                style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w800,
                                  color: ThemeConfig.warningAmber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Quick links
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.apartment_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('all_rooms_directory')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.adminAllRooms),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.payments_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('payment_oversight')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.adminPayments),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.analytics_outlined,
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
                    Icons.settings_outlined,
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
                    Icons.admin_panel_settings_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('admin_profile')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      Navigator.of(context).pushNamed(RouteConfig.adminProfile),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
