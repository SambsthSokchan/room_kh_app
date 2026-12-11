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

/// Landlord Dashboard tab with verified business header, 2x2 KPIs, revenue card, and quick actions.
class LandlordDashboardScreen extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const LandlordDashboardScreen({super.key, required this.onRefresh});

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

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Verified business header tapping into Business Profile
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context)
                  .pushNamed(RouteConfig.landlordProfile),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: ThemeConfig.emeraldSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.apartment_rounded,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data.businessName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '#${data.landlordProfileId} • ${data.approvedRooms} ${lang.t('approved_rooms_sub')}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: ThemeConfig.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: lang.t('messages_title'),
                      onPressed: () => Navigator.of(context)
                          .pushNamed(RouteConfig.messagesInbox),
                      icon: const Icon(Icons.chat_bubble_outline_rounded),
                    ),
                    IconButton(
                      tooltip: lang.t('notifications'),
                      onPressed: () => Navigator.of(context)
                          .pushNamed(RouteConfig.landlordNotifications),
                      icon: const Icon(Icons.notifications_none_rounded),
                    ),
                  ],
                ),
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
                  icon: Icons.add_home_outlined,
                  onPressed: () async {
                    await Navigator.of(context)
                        .pushNamed(RouteConfig.postRoom);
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
                subtitle:
                    '${data.occupiedRooms} ${lang.t('occupied_label')} • ${data.vacantRooms} ${lang.t('vacant_label')}',
              ),
              KpiStatCard(
                label: lang.t('pending_moderation'),
                value: '${data.pendingModerationRooms}',
                icon: Icons.fact_check_outlined,
                accentColor: ThemeConfig.warningAmber,
                badgeBackground: ThemeConfig.warningContainer,
                subtitle: '${data.approvedRooms} ${lang.t('approved_label')}',
              ),
              KpiStatCard(
                label: lang.t('active_contracts'),
                value: '${data.activeContracts}',
                icon: Icons.description_outlined,
                subtitle:
                    '${data.pendingBookings} ${lang.t('pending_bookings')}',
              ),
              KpiStatCard(
                label: lang.t('pending_bookings'),
                value: '${data.pendingBookings}',
                icon: Icons.hourglass_bottom_rounded,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Revenue overview card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lang.t('revenue_overview'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lang.t('collected_vs_unpaid'),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.t('paid_revenue'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              MoneyUtils.formatUsd(data.totalPaidRevenue),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: ThemeConfig.primaryEmerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.t('unpaid_amount'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              MoneyUtils.formatUsd(data.totalUnpaidAmount),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: ThemeConfig.warningAmber,
                              ),
                            ),
                            Text(
                              '${data.unpaidBillsCount} ${lang.t('unpaid_bills_sub')}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                          ],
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
