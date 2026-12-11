import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../services/api_service.dart';
import '../../services/report_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/status_badge.dart';

/// Segmented `"Dispute" | "Support"` screen wired to `/api/dispute-reports`
/// and `/api/support-requests`.
class SupportDisputeScreen extends StatefulWidget {
  const SupportDisputeScreen({super.key});

  @override
  State<SupportDisputeScreen> createState() => _SupportDisputeScreenState();
}

class _SupportDisputeScreenState extends State<SupportDisputeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();

  int _segment = 0;
  String _category = 'BILLING';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      if (token != null && token.isNotEmpty) {
        context.read<RenterTenancyProvider>().loadSupportRequests(token);
      }
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _isSubmitting = true);
    try {
      final service = context.read<ReportService>();
      if (_segment == 0) {
        await service.submitDisputeReport(
          token: token,
          subject: _subjectController.text,
          description: _bodyController.text,
        );
      } else {
        await service.submitSupportRequest(
          token: token,
          category: _category,
          subject: _subjectController.text,
          message: _bodyController.text,
        );
      }
      if (!mounted) return;
      _subjectController.clear();
      _bodyController.clear();
      await context.read<RenterTenancyProvider>().loadSupportRequests(token);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            lang.t(_segment == 0 ? 'dispute_submitted' : 'support_submitted'),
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
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final tickets = context.watch<RenterTenancyProvider>().supportRequests;

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('support_dispute_title')),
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
          SegmentedButton<int>(
            segments: [
              ButtonSegment<int>(
                value: 0,
                label: Text(lang.t('dispute_tab')),
                icon: const Icon(Icons.gavel_outlined),
              ),
              ButtonSegment<int>(
                value: 1,
                label: Text(lang.t('support_tab')),
                icon: const Icon(Icons.support_agent_outlined),
              ),
            ],
            selected: {_segment},
            onSelectionChanged: (s) => setState(() => _segment = s.first),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_segment == 1) ...[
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
                    ],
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
                    const SizedBox(height: 16),
                    CustomButton(
                      label: lang.t(
                        _segment == 0 ? 'submit_dispute' : 'submit_support',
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
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...tickets.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(
                      (t['subject'] ?? t['category'] ?? 'Ticket').toString(),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text((t['message'] ?? t['description'] ?? '').toString()),
                    trailing: StatusBadge(
                      status: (t['status'] ?? 'PENDING').toString(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
