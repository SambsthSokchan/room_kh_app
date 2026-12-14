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
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';
import 'user_monthly_bills_screen.dart';

/// Bookings & Payments tab inside `UserMainShell` matching the Stitch segmented layout.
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

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    lang.t('bookings_and_payments'),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                ),
                const LanguageToggleChip(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: ThemeConfig.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SegmentPill(
                      label: lang.t('tab_bookings'),
                      selected: _segment == 0,
                      onTap: () => setState(() => _segment = 0),
                    ),
                  ),
                  Expanded(
                    child: _SegmentPill(
                      label: lang.t('bills_tab'),
                      selected: _segment == 1,
                      onTap: () => setState(() => _segment = 1),
                    ),
                  ),
                ],
              ),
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
      ),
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
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: provider.bookings.length + 1,
        itemBuilder: (context, index) {
          if (index == provider.bookings.length) {
            return _SupportDisputesFooter(lang: lang);
          }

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
                              color: ThemeConfig.textDark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(status: b.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${AppDateUtils.formatShortDate(b.moveInDate)}${b.monthlyRent > 0 ? ' • ${MoneyUtils.formatUsdCompact(b.monthlyRent)}${lang.t('per_mo_short')}' : ''}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                    if (canCancel) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pushNamed(
                            RouteConfig.cancelBooking,
                            arguments: b,
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: ThemeConfig.errorRed,
                            side: const BorderSide(color: ThemeConfig.errorRed),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            lang.t('cancel_booking'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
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
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount: provider.payments.length + 1,
        itemBuilder: (context, index) {
          if (index == provider.payments.length) {
            return _SupportDisputesFooter(lang: lang);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PaymentBillCard(payment: provider.payments[index]),
          );
        },
      ),
    );
  }
}

class _SegmentPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentPill({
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
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? ThemeConfig.primaryEmerald : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : ThemeConfig.textMuted,
          ),
        ),
      ),
    );
  }
}

class _SupportDisputesFooter extends StatelessWidget {
  final LanguageProvider lang;

  const _SupportDisputesFooter({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: () =>
              Navigator.of(context).pushNamed(RouteConfig.supportDispute),
          child: Text(
            lang.t('support_dispute'),
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: ThemeConfig.primaryEmerald,
            ),
          ),
        ),
      ),
    );
  }
}
