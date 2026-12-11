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
      appBar: AppBar(
        title: Text(lang.t('contracts_list_title')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: ['ALL', 'ACTIVE', 'ENDED'].map((code) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(code),
                    selected: _filter == code,
                    selectedColor: ThemeConfig.emeraldSoft,
                    onSelected: (_) => setState(() => _filter = code),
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
      appBar: AppBar(
        title: Text(lang.t('manage_contract')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: ListView(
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
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      StatusBadge(status: c.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${lang.t('lease_period')}: ${AppDateUtils.formatShortDate(c.startDate)} → ${AppDateUtils.formatShortDate(c.endDate)}',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${lang.t('monthly_rent_label')}: ${MoneyUtils.formatUsd(c.monthlyRent)}',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${lang.t('security_deposit')}: ${MoneyUtils.formatUsd(c.depositAmount)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          CustomButton(
            label: lang.t('renew_contract'),
            isLoading: _isWorking,
            onPressed: _renew,
          ),
          const SizedBox(height: 12),
          CustomButton(
            label: lang.t('close_contract'),
            outlined: true,
            isLoading: _isWorking,
            onPressed: _close,
          ),
        ],
      ),
    );
  }
}
