import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../utils/date_utils.dart';
import '../../utils/money_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';
import 'user_monthly_bills_screen.dart';

/// Bookings tab inside `UserMainShell` with segmented `"Bookings" | "Payments"` views.
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  int _segment = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<RenterTenancyProvider>().loadBookingsAndPayments(token);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<RenterTenancyProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment<int>(
                      value: 0,
                      label: Text(lang.t('tab_bookings')),
                    ),
                    ButtonSegment<int>(
                      value: 1,
                      label: Text(lang.t('tab_payments')),
                    ),
                  ],
                  selected: {_segment},
                  onSelectionChanged: (s) => setState(() => _segment = s.first),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: lang.t('active_contract_title'),
                onPressed: () => Navigator.of(context)
                    .pushNamed(RouteConfig.activeContract),
                icon: const Icon(
                  Icons.description_outlined,
                  color: ThemeConfig.primaryEmerald,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: provider.isLoading
              ? LoadingWidget(message: lang.t('loading'))
              : provider.error != null
                  ? ErrorStateWidget(
                      title: lang.t('bookings'),
                      message: provider.error!,
                      retryLabel: lang.t('retry'),
                      onRetry: _refresh,
                    )
                  : _segment == 0
                      ? _buildBookingsList(provider, lang)
                      : _buildPaymentsList(provider, lang),
        ),
      ],
    );
  }

  Widget _buildBookingsList(
    RenterTenancyProvider provider,
    LanguageProvider lang,
  ) {
    if (provider.bookings.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.calendar_month_outlined,
        title: lang.t('no_bookings_yet'),
        message: lang.t('no_bookings_desc'),
      );
    }

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.bookings.length,
        itemBuilder: (context, index) {
          final b = provider.bookings[index];
          final canCancel = b.status.toUpperCase() == 'PENDING';
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            b.roomTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        StatusBadge(status: b.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${lang.t('move_in_date')}: ${AppDateUtils.formatShortDate(b.moveInDate)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                    if (b.monthlyRent > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        '${MoneyUtils.formatUsdCompact(b.monthlyRent)}${lang.t('per_mo_short')}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: ThemeConfig.primaryEmerald,
                        ),
                      ),
                    ],
                    if (canCancel) ...[
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pushNamed(
                          RouteConfig.cancelBooking,
                          arguments: b,
                        ),
                        child: Text(lang.t('cancel_booking')),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentsList(
    RenterTenancyProvider provider,
    LanguageProvider lang,
  ) {
    if (provider.payments.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.receipt_long_outlined,
        title: lang.t('no_bills_yet'),
        message: lang.t('no_bills_desc'),
      );
    }

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: provider.payments.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PaymentBillCard(payment: provider.payments[index]),
          );
        },
      ),
    );
  }
}
