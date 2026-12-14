import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/dashboard_widgets.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';

/// Landlord Dashboard tab matching the Stitch layout with 2x2 KPIs,
/// soft-tinted Monthly Revenue Summary, and quick actions.
class LandlordDashboardScreen extends StatelessWidget {
  final Future<void> Function() onRefresh;
  final void Function(int tabIndex) onOpenTab;

  const LandlordDashboardScreen({
    super.key,
    required this.onRefresh,
    required this.onOpenTab,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final landlord = context.watch<LandlordProvider>();
    final token = context.watch<AuthProvider>().token;

    if (landlord.isLoading && landlord.dashboard == null) {
      return LoadingWidget(message: lang.t('loading'));
    }
    if (landlord.error != null && landlord.dashboard == null) {
      return ErrorStateWidget(
        title: lang.t('unable_to_load_dashboard'),
        message: landlord.error!,
        retryLabel: lang.t('retry'),
        onRetry: onRefresh,
      );
    }

    final data = landlord.dashboard;
    if (data == null) {
      return ErrorStateWidget(
        title: lang.t('unable_to_load_dashboard'),
        message: lang.t('no_dashboard_data'),
        retryLabel: lang.t('retry'),
        onRetry: onRefresh,
      );
    }

    final monthBadge = DateFormat('MMM yyyy').format(DateTime.now());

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
                  lang.t('landlord_dashboard'),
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
                  monthBadge,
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
                label: lang.t('total_rooms'),
                value: '${data.totalRooms}',
                icon: Icons.meeting_room_outlined,
                subtitle: '${data.approvedRooms} ${lang.t('approved_label')}',
              ),
              KpiStatCard(
                label:
                    '${lang.t('vacant_label')} / ${lang.t('occupied_label')}',
                value: '${data.vacantRooms} / ${data.occupiedRooms}',
                icon: Icons.door_front_door_outlined,
              ),
              KpiStatCard(
                label: lang.t('pending_bookings'),
                value: '${data.pendingBookings}',
                icon: Icons.hourglass_bottom_rounded,
                accentColor: ThemeConfig.warningAmber,
                badgeBackground: ThemeConfig.warningContainer,
              ),
              KpiStatCard(
                label: lang.t('active_contracts'),
                value: '${data.activeContracts}',
                icon: Icons.description_outlined,
                subtitle:
                    '${data.pendingModerationRooms} ${lang.t('pending_moderation')}',
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Monthly Revenue Summary card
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
                          lang.t('revenue_overview'),
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: ThemeConfig.textDark,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => onOpenTab(3),
                        child: Text(
                          lang.t('tab_billing'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: ThemeConfig.primaryEmerald,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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

          // Quick actions
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: lang.t('post_room'),
                  icon: Icons.add_rounded,
                  onPressed: () async {
                    await Navigator.of(context).pushNamed(RouteConfig.postRoom);
                    if (token != null) {
                      landlord.loadDashboard(token);
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomButton(
                  label: lang.t('record_bill'),
                  outlined: true,
                  icon: Icons.receipt_long_outlined,
                  onPressed: () =>
                      Navigator.of(context).pushNamed(RouteConfig.recordBill),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.description_outlined,
                color: ThemeConfig.primaryEmerald,
              ),
              title: Text(lang.t('contracts_list_title')),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context)
                  .pushNamed(RouteConfig.landlordContracts),
            ),
          ),
        ],
      ),
    );
  }
}
