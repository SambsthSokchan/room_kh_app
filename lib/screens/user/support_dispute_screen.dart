import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../services/api_service.dart';
import '../../services/report_service.dart';
import '../../services/room_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/status_badge.dart';

/// Segmented `"Support" | "Dispute"` screen matching the Stitch layout.
class SupportDisputeScreen extends StatefulWidget {
  const SupportDisputeScreen({super.key});

  @override
  State<SupportDisputeScreen> createState() => _SupportDisputeScreenState();
}

class _SupportDisputeScreenState extends State<SupportDisputeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _amountController = TextEditingController();
  final _bodyController = TextEditingController();

  int _segment = 0;
  String _category = 'BILLING';
  String? _evidenceFileName;
  String? _evidenceFilePath;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null && token.isNotEmpty) {
        final tenancy = context.read<RenterTenancyProvider>();
        tenancy.loadSupportRequests(token);
        if (tenancy.contracts.isEmpty) {
          tenancy.loadContracts(token);
        }
      }
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _amountController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickEvidence() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    setState(() {
      _evidenceFileName = picked.name;
      _evidenceFilePath = picked.path;
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      final service = context.read<ReportService>();
      final amountText = _amountController.text.trim();
      final description = amountText.isNotEmpty && _segment == 1
          ? 'Disputed Amount: \$$amountText\n${_bodyController.text}'
          : _bodyController.text;

      if (_segment == 1) {
        final tenancy = context.read<RenterTenancyProvider>();
        if (tenancy.contracts.isEmpty) {
          await tenancy.loadContracts(token);
        }
        final contract =
            tenancy.contracts.isNotEmpty ? tenancy.contracts.first : null;
        var landlordId = contract?.landlordId ?? 0;
        if (landlordId == 0 && contract != null && contract.roomId > 0) {
          final room = await context.read<RoomService>().fetchPublicRoomDetails(
                contract.roomId,
                token: token,
              );
          landlordId = room.landlordId;
        }
        await service.submitDisputeReport(
          token: token,
          landlordId: landlordId,
          contractId: contract?.contractId,
          disputeType: _category,
          subject: _subjectController.text,
          description: description,
          evidenceImagePath: _evidenceFilePath,
        );
      } else {
        await service.submitSupportRequest(
          token: token,
          category: _category,
          subject: _subjectController.text,
          message: _bodyController.text,
          evidenceImagePath: _evidenceFilePath,
        );
      }
      if (!mounted) return;
      _subjectController.clear();
      _amountController.clear();
      _bodyController.clear();
      setState(() {
        _evidenceFileName = null;
        _evidenceFilePath = null;
      });
      await context.read<RenterTenancyProvider>().loadSupportRequests(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lang.t(_segment == 1 ? 'dispute_submitted' : 'support_submitted'),
          ),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
    } catch (e, st) {
      debugPrint('Support/Dispute submit error: $e\n$st');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unexpected error: $e'),
          backgroundColor: ThemeConfig.errorRed,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final tickets = context.watch<RenterTenancyProvider>().supportRequests;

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
                      _segment == 0
                          ? lang.t('support_dispute_title')
                          : lang.t('dispute_tab'),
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
                  // Pill segmented toggle
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: ThemeConfig.surfaceContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _TabPill(
                            label: lang.t('support_tab'),
                            selected: _segment == 0,
                            onTap: () => setState(() => _segment = 0),
                          ),
                        ),
                        Expanded(
                          child: _TabPill(
                            label: lang.t('dispute_tab'),
                            selected: _segment == 1,
                            onTap: () => setState(() => _segment = 1),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: _category,
                              decoration: InputDecoration(
                                labelText: lang.t('category_label'),
                              ),
                              items: [
                                DropdownMenuItem(
                                  value: 'BILLING',
                                  child: Text(lang.t('category_billing')),
                                ),
                                DropdownMenuItem(
                                  value: 'ACCOUNT',
                                  child: Text(lang.t('category_account')),
                                ),
                                DropdownMenuItem(
                                  value: 'ROOM',
                                  child: Text(lang.t('category_room')),
                                ),
                                DropdownMenuItem(
                                  value: 'OTHER',
                                  child: Text(lang.t('category_other')),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _category = v);
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _subjectController,
                              decoration: InputDecoration(
                                labelText: lang.t('subject_label'),
                              ),
                              validator: (v) => Validators.requiredField(
                                v,
                                lang.t('subject_required'),
                              ),
                            ),
                            if (_segment == 1) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _amountController,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Disputed Amount (\$)',
                                  hintText: '23.50',
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _bodyController,
                              maxLines: 4,
                              decoration: InputDecoration(
                                labelText: lang.t('report_details_label'),
                                hintText: lang.t('report_details_hint'),
                              ),
                              validator: (v) => Validators.requiredField(
                                v,
                                lang.t('report_details_required'),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              lang.t('attach_evidence_optional'),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: _pickEvidence,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 18,
                                ),
                                decoration: BoxDecoration(
                                  color: ThemeConfig.background,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: ThemeConfig.border,
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.add_photo_alternate_outlined,
                                      color: ThemeConfig.primaryEmerald,
                                      size: 26,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _evidenceFileName ??
                                          lang.t('attach_evidence_optional'),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        color: _evidenceFileName != null
                                            ? ThemeConfig.primaryEmerald
                                            : ThemeConfig.textMuted,
                                        fontWeight: _evidenceFileName != null
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),
                            CustomButton(
                              label: lang.t(
                                _segment == 1
                                    ? 'submit_dispute'
                                    : 'submit_support',
                              ),
                              isLoading: _isSubmitting,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (tickets.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      lang.t('recent_tickets'),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...tickets.map(
                      (t) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            title: Text(
                              (t['supportSubject'] ??
                                      t['subject'] ??
                                      t['supportCategory'] ??
                                      t['category'] ??
                                      'Ticket')
                                  .toString(),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              (t['supportDescription'] ??
                                      t['message'] ??
                                      t['description'] ??
                                      '')
                                  .toString(),
                            ),
                            trailing: StatusBadge(
                              status: (t['supportStatus'] ??
                                      t['status'] ??
                                      'PENDING')
                                  .toString(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabPill({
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
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? ThemeConfig.textDark : ThemeConfig.textMuted,
          ),
        ),
      ),
    );
  }
}
