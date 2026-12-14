import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/payment_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/api_service.dart';
import '../../services/landlord_service.dart';
import '../../utils/date_utils.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Landlord Billing tab with Unpaid/Paid/All filter and Mark Paid bottom sheet.
class LandlordMonthlyBillingScreen extends StatefulWidget {
  const LandlordMonthlyBillingScreen({super.key});

  @override
  State<LandlordMonthlyBillingScreen> createState() =>
      _LandlordMonthlyBillingScreenState();
}

class _LandlordMonthlyBillingScreenState
    extends State<LandlordMonthlyBillingScreen> {
  String _tab = 'UNPAID';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<LandlordProvider>().loadPayments(token);
  }

  Future<void> _openMarkPaidSheet(PaymentModel payment) async {
    final lang = context.read<LanguageProvider>();
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    String method = 'ABA_PAY';
    final receiptCtrl = TextEditingController();
    bool submitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ThemeConfig.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  lang.t('mark_paid'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  lang.t('payment_method'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ('ABA_PAY', 'ABA Pay'),
                    ('WING', 'Wing'),
                    ('CASH', 'Cash'),
                  ].map((m) {
                    return ChoiceChip(
                      label: Text(m.$2),
                      selected: method == m.$1,
                      selectedColor: ThemeConfig.emeraldSoft,
                      onSelected: (_) => setSheetState(() => method = m.$1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: receiptCtrl,
                  decoration: InputDecoration(
                    labelText: lang.t('receipt_url_optional'),
                  ),
                ),
                const SizedBox(height: 16),
                CustomButton(
                  label: lang.t('confirm_mark_paid'),
                  isLoading: submitting,
                  onPressed: () async {
                    setSheetState(() => submitting = true);
                    try {
                      await context.read<LandlordService>().markPaymentPaid(
                            token: token,
                            paymentId: payment.paymentId,
                            paymentMethod: method,
                            receiptUrl: receiptCtrl.text,
                          );
                      if (!ctx.mounted) return;
                      Navigator.of(ctx).pop();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(lang.t('payment_marked_paid')),
                          backgroundColor: ThemeConfig.primaryEmerald,
                        ),
                      );
                      await _refresh();
                    } on ApiException catch (e) {
                      setSheetState(() => submitting = false);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.message),
                          backgroundColor: ThemeConfig.errorRed,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<LandlordProvider>();

    final filtered = _tab == 'ALL'
        ? provider.payments
        : _tab == 'PAID'
            ? provider.payments.where((p) => p.isPaid).toList()
            : provider.payments.where((p) => !p.isPaid).toList();

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    lang.t('monthly_bills_title'),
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
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: ThemeConfig.surfaceContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _BillTabPill(
                      label: lang.t('unpaid_tab'),
                      selected: _tab == 'UNPAID',
                      onTap: () => setState(() => _tab = 'UNPAID'),
                    ),
                  ),
                  Expanded(
                    child: _BillTabPill(
                      label: lang.t('paid_tab'),
                      selected: _tab == 'PAID',
                      onTap: () => setState(() => _tab = 'PAID'),
                    ),
                  ),
                  Expanded(
                    child: _BillTabPill(
                      label: lang.t('all_filter'),
                      selected: _tab == 'ALL',
                      onTap: () => setState(() => _tab = 'ALL'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: provider.isLoading && provider.payments.isEmpty
                ? LoadingWidget(message: lang.t('loading'))
                : provider.error != null && provider.payments.isEmpty
                    ? ErrorStateWidget(
                        title: lang.t('unable_to_load_dashboard'),
                        message: provider.error!,
                        retryLabel: lang.t('retry'),
                        onRetry: _refresh,
                      )
                    : filtered.isEmpty
                        ? EmptyStateWidget(
                            icon: Icons.receipt_long_outlined,
                            title: lang.t('no_bills_yet'),
                            message: lang.t('monthly_billing_desc'),
                          )
                        : RefreshIndicator(
                            color: ThemeConfig.primaryEmerald,
                            onRefresh: _refresh,
                            child: ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 80),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final p = filtered[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Card(
                                    child: Padding(
                                      padding: const EdgeInsets.all(16),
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
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                              StatusBadge(status: p.status),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${AppDateUtils.formatMonthYear(p.billingMonth)} • ${MoneyUtils.formatUsd(p.totalAmount)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color:
                                                  ThemeConfig.primaryEmerald,
                                            ),
                                          ),
                                          if (!p.isPaid) ...[
                                            const SizedBox(height: 12),
                                            FilledButton(
                                              onPressed: () =>
                                                  _openMarkPaidSheet(p),
                                              child: Text(lang.t('mark_paid')),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ThemeConfig.primaryEmerald,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.of(context).pushNamed(RouteConfig.recordBill);
          _refresh();
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(lang.t('record_bill')),
      ),
    );
  }
}

class _BillTabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _BillTabPill({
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
