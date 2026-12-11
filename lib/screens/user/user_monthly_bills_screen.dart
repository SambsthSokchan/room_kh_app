import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/payment_model.dart';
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

/// Monthly rent & utility bills screen wired to `GET /api/payments/me`.
class UserMonthlyBillsScreen extends StatefulWidget {
  const UserMonthlyBillsScreen({super.key});

  @override
  State<UserMonthlyBillsScreen> createState() => _UserMonthlyBillsScreenState();
}

class _UserMonthlyBillsScreenState extends State<UserMonthlyBillsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<RenterTenancyProvider>().loadBookingsAndPayments(token);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<RenterTenancyProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('monthly_bills_title')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: provider.isLoading
          ? LoadingWidget(message: lang.t('loading'))
          : provider.error != null
              ? ErrorStateWidget(
                  title: lang.t('unable_to_load_dashboard'),
                  message: provider.error!,
                  retryLabel: lang.t('retry'),
                  onRetry: _load,
                )
              : provider.payments.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.receipt_long_outlined,
                      title: lang.t('no_bills_yet'),
                      message: lang.t('no_bills_desc'),
                    )
                  : RefreshIndicator(
                      color: ThemeConfig.primaryEmerald,
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.payments.length,
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: PaymentBillCard(
                            payment: provider.payments[index],
                          ),
                        ),
                      ),
                    ),
    );
  }
}

/// Reusable itemized monthly invoice card with ABA QR / offline payment sheet.
class PaymentBillCard extends StatelessWidget {
  final PaymentModel payment;

  const PaymentBillCard({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        payment.roomTitle,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppDateUtils.formatMonthYear(payment.billingMonth),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: ThemeConfig.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: payment.status),
              ],
            ),
            const Divider(height: 20),
            _LineItem(
              label: lang.t('base_rent'),
              amount: MoneyUtils.formatUsd(payment.baseRent),
            ),
            _LineItem(
              label: lang.t('water_fee'),
              amount: MoneyUtils.formatUsd(payment.waterFee),
            ),
            _LineItem(
              label: lang.t('electricity_fee'),
              amount: MoneyUtils.formatUsd(payment.electricityFee),
            ),
            if (payment.otherFee > 0)
              _LineItem(
                label: lang.t('other_fee'),
                amount: MoneyUtils.formatUsd(payment.otherFee),
              ),
            const Divider(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    lang.t('total_amount'),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  MoneyUtils.formatUsd(payment.totalAmount),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: ThemeConfig.primaryEmerald,
                  ),
                ),
              ],
            ),
            if (!payment.isPaid) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => _showPaymentSheet(context, lang),
                icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                label: Text(lang.t('payment_instructions')),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showPaymentSheet(BuildContext context, LanguageProvider lang) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ThemeConfig.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              lang.t('aba_qr_instructions_title'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Text(
              lang.t('aba_qr_instructions_body'),
              style: const TextStyle(color: ThemeConfig.textMuted),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: ThemeConfig.emeraldSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.payments_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${lang.t('total_amount')}: ${MoneyUtils.formatUsd(payment.totalAmount)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(lang.t('close')),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineItem extends StatelessWidget {
  final String label;
  final String amount;

  const _LineItem({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13.5, color: ThemeConfig.textMuted),
            ),
          ),
          Text(
            amount,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
