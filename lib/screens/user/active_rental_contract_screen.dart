import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../utils/date_utils.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';
import '../shared/messages_inbox_screen.dart';

/// Active rental contract screen matching the Stitch `Rental Contract` layout.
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
    final activeContract =
        provider.contracts.isNotEmpty ? provider.contracts.first : null;

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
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
                      lang.t('active_contract_title'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.textDark,
                      ),
                    ),
                  ),
                  if (activeContract != null) ...[
                    StatusBadge(status: activeContract.status),
                    const SizedBox(width: 8),
                  ],
                  const LanguageToggleChip(),
                ],
              ),
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(
              child: provider.isLoading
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
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      // Room & Landlord summary card
                                      Card(
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 52,
                                                height: 52,
                                                decoration: BoxDecoration(
                                                  color: ThemeConfig
                                                      .surfaceContainer,
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                ),
                                                child: const Icon(
                                                  Icons.bedroom_parent_outlined,
                                                  color: ThemeConfig
                                                      .primaryEmerald,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      c.roomTitle,
                                                      style: const TextStyle(
                                                        fontSize: 15.5,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: ThemeConfig
                                                            .textDark,
                                                      ),
                                                    ),
                                                    if (c.landlordName
                                                        .isNotEmpty) ...[
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        c.landlordName,
                                                        style: const TextStyle(
                                                          fontSize: 12.5,
                                                          color: ThemeConfig
                                                              .textMuted,
                                                        ),
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),

                                      // Contract Details 2-column grid card
                                      Card(
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                lang.t('lease_period'),
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: ThemeConfig.textDark,
                                                ),
                                              ),
                                              const SizedBox(height: 14),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _GridCell(
                                                      label: lang.t(
                                                        'move_in_date',
                                                      ),
                                                      value: AppDateUtils
                                                          .formatShortDate(
                                                        c.startDate,
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: _GridCell(
                                                      label: lang.t(
                                                        'move_out_date_optional',
                                                      ),
                                                      value: AppDateUtils
                                                          .formatShortDate(
                                                        c.endDate,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _GridCell(
                                                      label: lang.t(
                                                        'monthly_rent_label',
                                                      ),
                                                      value:
                                                          MoneyUtils.formatUsd(
                                                        c.monthlyRent,
                                                      ),
                                                      valueColor: ThemeConfig
                                                          .primaryEmerald,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: _GridCell(
                                                      label: lang.t(
                                                        'security_deposit',
                                                      ),
                                                      value:
                                                          MoneyUtils.formatUsd(
                                                        c.depositAmount,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 12),
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: _GridCell(
                                                      label: lang.t(
                                                        'payment_due_day',
                                                      ),
                                                      value:
                                                          'Day ${c.paymentDueDay}',
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: _GridCell(
                                                      label: 'Contract ID',
                                                      value:
                                                          '#RC-${c.contractId}',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      if (c.terms.isNotEmpty) ...[
                                        const SizedBox(height: 12),
                                        Card(
                                          child: Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  lang.t('contract_terms'),
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w700,
                                                    color: ThemeConfig.textDark,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  c.terms,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    height: 1.5,
                                                    color:
                                                        ThemeConfig.textMuted,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 18),
                                    ],
                                  );
                                },
                              ),
                            ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: activeContract == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: ThemeConfig.surfaceCard,
                  border: Border(top: BorderSide(color: ThemeConfig.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        label: lang.t('message_landlord'),
                        outlined: true,
                        onPressed: () => Navigator.of(context).pushNamed(
                          RouteConfig.roomChat,
                          arguments: RoomChatArgs(
                            roomId: activeContract.roomId,
                            roomTitle: activeContract.roomTitle,
                            peerName: activeContract.landlordName.isNotEmpty
                                ? activeContract.landlordName
                                : lang.t('landlord'),
                            monthlyRent: activeContract.monthlyRent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomButton(
                        label: lang.t('monthly_bills_title'),
                        onPressed: () => Navigator.of(context)
                            .pushNamed(RouteConfig.monthlyBills),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _GridCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _GridCell({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: ThemeConfig.textMuted,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: valueColor ?? ThemeConfig.textDark,
          ),
        ),
      ],
    );
  }
}
