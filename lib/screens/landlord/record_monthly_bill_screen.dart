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
      appBar: AppBar(
        title: Text(lang.t('record_bill')),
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
                            child: Text('${c.roomTitle} (${c.renterName})'),
                          ),
                        )
                        .toList(),
                    onChanged: (id) {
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
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(lang.t('billing_month')),
                    subtitle: Text(AppDateUtils.formatMonthYear(_billingMonth)),
                    trailing: const Icon(Icons.edit_calendar_outlined),
                    onTap: _pickMonth,
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _baseRentCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: lang.t('base_rent')),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _waterCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration:
                              InputDecoration(labelText: lang.t('water_fee')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _electricCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: lang.t('electricity_fee'),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _otherCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: lang.t('other_fees')),
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lang.t('total_amount'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        MoneyUtils.formatUsd(_total),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: ThemeConfig.primaryEmerald,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          CustomButton(
            label: lang.t('submit_bill'),
            isLoading: _isSubmitting,
            onPressed: _selectedContract == null ? null : _submit,
          ),
        ],
      ),
    );
  }
}
