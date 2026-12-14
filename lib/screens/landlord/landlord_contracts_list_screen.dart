import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/rental_contract_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/api_service.dart';
import '../../services/landlord_service.dart';
import '../../utils/date_utils.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Landlord Rental Contracts list with status filters and quick actions.
class LandlordContractsListScreen extends StatefulWidget {
  const LandlordContractsListScreen({super.key});

  @override
  State<LandlordContractsListScreen> createState() =>
      _LandlordContractsListScreenState();
}

class _LandlordContractsListScreenState
    extends State<LandlordContractsListScreen> {
  String _filter = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<LandlordProvider>().loadBookingsAndContracts(token);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<LandlordProvider>();

    final contracts = _filter == 'ALL'
        ? provider.contracts
        : provider.contracts
            .where((c) => c.status.toUpperCase() == _filter)
            .toList();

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
                      lang.t('contracts_list_title'),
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
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: ['ALL', 'ACTIVE', 'ENDED'].map((code) {
                  final selected = _filter == code;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        code,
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
                      onPressed: () => setState(() => _filter = code),
                    ),
                  );
                }).toList(),
              ),
            ),
          Expanded(
            child: provider.isLoading && provider.contracts.isEmpty
                ? LoadingWidget(message: lang.t('loading'))
                : contracts.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.description_outlined,
                        title: lang.t('no_contracts_yet'),
                        message: lang.t('no_contracts_desc'),
                      )
                    : RefreshIndicator(
                        color: ThemeConfig.primaryEmerald,
                        onRefresh: _refresh,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: contracts.length,
                          itemBuilder: (context, index) {
                            final c = contracts[index];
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
                                              c.roomTitle,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                          StatusBadge(status: c.status),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '${c.renterName} • ${MoneyUtils.formatUsd(c.monthlyRent)}${lang.t('per_mo_short')}',
                                        style: const TextStyle(
                                          color: ThemeConfig.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${AppDateUtils.formatShortDate(c.startDate)} → ${AppDateUtils.formatShortDate(c.endDate)}',
                                        style: const TextStyle(fontSize: 12.5),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton(
                                              onPressed: () =>
                                                  Navigator.of(context)
                                                      .pushNamed(
                                                RouteConfig.recordBill,
                                                arguments: c,
                                              ),
                                              child: Text(lang.t('record_bill')),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: FilledButton(
                                              onPressed: () async {
                                                await Navigator.of(context)
                                                    .pushNamed(
                                                  RouteConfig
                                                      .landlordContractManage,
                                                  arguments: c,
                                                );
                                                _refresh();
                                              },
                                              child: Text(
                                                lang.t('manage_contract'),
                                              ),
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
          ),
        ],
        ),
      ),
    );
  }
}

/// Manage a single contract: Renew (+6 months) or Close.
class LandlordContractManageScreen extends StatefulWidget {
  final RentalContractModel contract;

  const LandlordContractManageScreen({super.key, required this.contract});

  @override
  State<LandlordContractManageScreen> createState() =>
      _LandlordContractManageScreenState();
}

class _LandlordContractManageScreenState
    extends State<LandlordContractManageScreen> {
  bool _isWorking = false;

  Future<void> _renew() async {
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isWorking = true);
    try {
      final baseEnd = widget.contract.endDate ?? DateTime.now();
      await context.read<LandlordService>().renewContract(
            token: token,
            contractId: widget.contract.contractId,
            newEndDate: baseEnd.add(const Duration(days: 180)),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('contract_renewed')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: ThemeConfig.errorRed),
      );
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  Future<void> _close() async {
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isWorking = true);
    try {
      await context.read<LandlordService>().closeContract(
            token: token,
            contractId: widget.contract.contractId,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('contract_closed')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: ThemeConfig.errorRed),
      );
    } finally {
      if (mounted) setState(() => _isWorking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final c = widget.contract;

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
                      lang.t('manage_contract'),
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
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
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
                                  c.roomTitle,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                              ),
                              StatusBadge(status: c.status),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: ThemeConfig.background,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lang.t('lease_period'),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          color: ThemeConfig.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${AppDateUtils.formatShortDate(c.startDate)} → ${AppDateUtils.formatShortDate(c.endDate)}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      lang.t('security_deposit'),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: ThemeConfig.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      MoneyUtils.formatUsd(c.depositAmount),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: ThemeConfig.primaryEmerald,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            lang.t('renew_contract'),
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          CustomButton(
                            label: lang.t('renew_contract'),
                            isLoading: _isWorking,
                            onPressed: _renew,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            lang.t('close_contract'),
                            style: const TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.errorRed,
                            ),
                          ),
                          const SizedBox(height: 12),
                          CustomButton(
                            label: lang.t('close_contract'),
                            backgroundColor: ThemeConfig.errorRed,
                            isLoading: _isWorking,
                            onPressed: _close,
                          ),
                        ],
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
