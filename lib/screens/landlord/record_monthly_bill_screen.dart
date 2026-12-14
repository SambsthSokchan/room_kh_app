import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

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
import '../../widgets/language_toggle_chip.dart';

/// Record Monthly Bill form wired to `POST /api/payments`.
class RecordMonthlyBillScreen extends StatefulWidget {
  final RentalContractModel? initialContract;

  const RecordMonthlyBillScreen({super.key, this.initialContract});

  @override
  State<RecordMonthlyBillScreen> createState() =>
      _RecordMonthlyBillScreenState();
}

class _RecordMonthlyBillScreenState extends State<RecordMonthlyBillScreen> {
  final _baseRentCtrl = TextEditingController();
  final _waterCtrl = TextEditingController(text: '0');
  final _electricCtrl = TextEditingController(text: '0');
  final _otherCtrl = TextEditingController(text: '0');

  RentalContractModel? _selectedContract;
  DateTime _billingMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedContract = widget.initialContract;
    if (_selectedContract != null) {
      _baseRentCtrl.text = _selectedContract!.monthlyRent.toStringAsFixed(2);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final token = context.read<AuthProvider>().token;
      final provider = context.read<LandlordProvider>();
      if (token != null && provider.contracts.isEmpty) {
        await provider.loadBookingsAndContracts(token);
      }
      if (mounted && _selectedContract == null && provider.contracts.isNotEmpty) {
        setState(() {
          _selectedContract = provider.contracts.first;
          _baseRentCtrl.text =
              _selectedContract!.monthlyRent.toStringAsFixed(2);
        });
      }
    });
  }

  @override
  void dispose() {
    _baseRentCtrl.dispose();
    _waterCtrl.dispose();
    _electricCtrl.dispose();
    _otherCtrl.dispose();
    super.dispose();
  }

  double get _total {
    final base = double.tryParse(_baseRentCtrl.text) ?? 0;
    final water = double.tryParse(_waterCtrl.text) ?? 0;
    final electric = double.tryParse(_electricCtrl.text) ?? 0;
    final other = double.tryParse(_otherCtrl.text) ?? 0;
    return base + water + electric + other;
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _billingMonth,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() {
        _billingMonth = DateTime(picked.year, picked.month, 1);
      });
    }
  }

  Future<void> _submit() async {
    final contract = _selectedContract;
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (contract == null || token == null || token.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      await context.read<LandlordService>().recordBill(
            token: token,
            contractId: contract.contractId,
            billingMonth: _billingMonth,
            baseRent: double.tryParse(_baseRentCtrl.text) ?? 0,
            waterFee: double.tryParse(_waterCtrl.text) ?? 0,
            electricityFee: double.tryParse(_electricCtrl.text) ?? 0,
            otherFee: double.tryParse(_otherCtrl.text) ?? 0,
          );
      if (!mounted) return;
      await context.read<LandlordProvider>().loadPayments(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('bill_recorded')),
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final contracts = context.watch<LandlordProvider>().contracts;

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
                      lang.t('record_bill'),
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
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<int>(
                            initialValue: _selectedContract?.contractId,
                            decoration: InputDecoration(
                              labelText: lang.t('select_contract'),
                            ),
                            items: contracts
                                .map(
                                  (c) => DropdownMenuItem<int>(
                                    value: c.contractId,
                                    child: Text(
                                      '${c.roomTitle} (${c.renterName})',
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: contracts.isEmpty
                                ? null
                                : (id) {
                                    final match = contracts.firstWhere(
                                      (c) => c.contractId == id,
                                    );
                                    setState(() {
                                      _selectedContract = match;
                                      _baseRentCtrl.text =
                                          match.monthlyRent.toStringAsFixed(2);
                                    });
                                  },
                          ),
                          if (contracts.isEmpty) ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: ThemeConfig.warningContainer,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                lang.t('no_contracts_desc'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: ThemeConfig.warningAmber,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: _pickMonth,
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: InputDecoration(
                                labelText: lang.t('billing_month'),
                                suffixIcon:
                                    const Icon(Icons.edit_calendar_outlined),
                              ),
                              child: Text(
                                AppDateUtils.formatMonthYear(_billingMonth),
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  lang.t('monthly_bills_title'),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeConfig.textDark,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: ThemeConfig.surfaceContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'USD (\$)',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: ThemeConfig.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          TextField(
                            controller: _baseRentCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: lang.t('base_rent'),
                              prefixText: '\$ ',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _waterCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: lang.t('water_fee'),
                              prefixText: '\$ ',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _electricCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: lang.t('electricity_fee'),
                              prefixText: '\$ ',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _otherCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: InputDecoration(
                              labelText: lang.t('other_fees'),
                              prefixText: '\$ ',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: ThemeConfig.emeraldSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: ThemeConfig.primaryEmerald.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            lang.t('total_amount'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.primaryEmerald,
                            ),
                          ),
                        ),
                        Text(
                          MoneyUtils.formatUsd(_total),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: ThemeConfig.primaryEmerald,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: ThemeConfig.surfaceCard,
            border: Border(top: BorderSide(color: ThemeConfig.border)),
          ),
          child: CustomButton(
            label: lang.t('submit_bill'),
            icon: Icons.receipt_long_outlined,
            isLoading: _isSubmitting,
            onPressed: _selectedContract == null ? null : _submit,
          ),
        ),
      ),
    );
  }
}
