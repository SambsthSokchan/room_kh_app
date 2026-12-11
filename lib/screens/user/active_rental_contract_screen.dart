import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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

/// Active rental contract screen wired to `GET /api/contracts/me`.
class ActiveRentalContractScreen extends StatefulWidget {
  const ActiveRentalContractScreen({super.key});

  @override
  State<ActiveRentalContractScreen> createState() =>
      _ActiveRentalContractScreenState();
}

class _ActiveRentalContractScreenState
    extends State<ActiveRentalContractScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<RenterTenancyProvider>().loadContracts(token);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<RenterTenancyProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('active_contract_title')),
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
              : provider.contracts.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.description_outlined,
                      title: lang.t('no_contracts_yet'),
                      message: lang.t('no_contracts_desc'),
                    )
                  : RefreshIndicator(
                      color: ThemeConfig.primaryEmerald,
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.contracts.length,
                        itemBuilder: (context, index) {
                          final c = provider.contracts[index];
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
                                            c.roomTitle,
                                            style: const TextStyle(
                                              fontSize: 17,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                        StatusBadge(status: c.status),
                                      ],
                                    ),
                                    if (c.landlordName.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        c.landlordName,
                                        style: const TextStyle(
                                          color: ThemeConfig.textMuted,
                                        ),
                                      ),
                                    ],
                                    const Divider(height: 22),
                                    _ContractRow(
                                      label: lang.t('lease_period'),
                                      value:
                                          '${AppDateUtils.formatShortDate(c.startDate)} → ${AppDateUtils.formatShortDate(c.endDate)}',
                                    ),
                                    _ContractRow(
                                      label: lang.t('monthly_rent_label'),
                                      value: MoneyUtils.formatUsd(c.monthlyRent),
                                    ),
                                    _ContractRow(
                                      label: lang.t('security_deposit'),
                                      value:
                                          MoneyUtils.formatUsd(c.depositAmount),
                                    ),
                                    _ContractRow(
                                      label: lang.t('payment_due_day'),
                                      value: 'Day ${c.paymentDueDay}',
                                    ),
                                    if (c.terms.isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Text(
                                        lang.t('contract_terms'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        c.terms,
                                        style: const TextStyle(
                                          fontSize: 13.5,
                                          color: ThemeConfig.textMuted,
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
                    ),
    );
  }
}

class _ContractRow extends StatelessWidget {
  final String label;
  final String value;

  const _ContractRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: ThemeConfig.textMuted),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: ThemeConfig.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
