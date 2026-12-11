import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/api_config.dart';
import '../../config/theme_config.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/admin_service.dart';
import '../../services/api_service.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Admin Comms tab with `"Broadcast" | "Disputes & Reports"` segments.
class AdminDisputesBroadcastScreen extends StatefulWidget {
  const AdminDisputesBroadcastScreen({super.key});

  @override
  State<AdminDisputesBroadcastScreen> createState() =>
      _AdminDisputesBroadcastScreenState();
}

class _AdminDisputesBroadcastScreenState
    extends State<AdminDisputesBroadcastScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();

  int _segment = 0;
  String _audience = 'ALL_USERS';
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<AdminProvider>().loadCommsAndQueues(token);
  }

  Future<void> _sendBroadcast() async {
    if (!_formKey.currentState!.validate()) return;

    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    setState(() => _sending = true);
    try {
      await context.read<AdminService>().sendBroadcast(
            token: token,
            targetAudience: _audience,
            subject: _subjectController.text,
            body: _bodyController.text,
          );
      if (!mounted) return;
      _subjectController.clear();
      _bodyController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('broadcast_sent')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      await _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: ThemeConfig.errorRed),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _reviewItem(String reviewPath, String status) async {
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    try {
      await context.read<AdminService>().reviewQueueItem(
            token: token,
            path: reviewPath,
            status: status,
            note: 'Reviewed by admin',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('queue_reviewed')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      await _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: ThemeConfig.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<AdminProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SegmentedButton<int>(
            segments: [
              ButtonSegment<int>(
                value: 0,
                label: Text(lang.t('broadcast_tab')),
              ),
              ButtonSegment<int>(
                value: 1,
                label: Text(lang.t('disputes_reports_tab')),
              ),
            ],
            selected: {_segment},
            onSelectionChanged: (s) => setState(() => _segment = s.first),
          ),
        ),
        Expanded(
          child: provider.isLoading &&
                  provider.broadcasts.isEmpty &&
                  provider.roomReports.isEmpty
              ? LoadingWidget(message: lang.t('loading'))
              : _segment == 0
                  ? _buildBroadcastTab(provider, lang)
                  : _buildDisputesTab(provider, lang),
        ),
      ],
    );
  }

  Widget _buildBroadcastTab(AdminProvider provider, LanguageProvider lang) {
    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: _audience,
                      decoration: InputDecoration(
                        labelText: lang.t('target_audience'),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'ALL_USERS',
                          child: Text('ALL_USERS'),
                        ),
                        DropdownMenuItem(
                          value: 'STUDENTS',
                          child: Text('STUDENTS'),
                        ),
                        DropdownMenuItem(
                          value: 'WORKERS',
                          child: Text('WORKERS'),
                        ),
                        DropdownMenuItem(
                          value: 'LANDLORDS',
                          child: Text('LANDLORDS'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _audience = v);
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
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _bodyController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: lang.t('report_details_label'),
                      ),
                      validator: (v) => Validators.requiredField(
                        v,
                        lang.t('report_details_required'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    CustomButton(
                      label: lang.t('send_broadcast'),
                      isLoading: _sending,
                      onPressed: _sendBroadcast,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (provider.broadcasts.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              lang.t('recent_broadcasts'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...provider.broadcasts.map(
              (b) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    title: Text(
                      (b['subject'] ?? b['title'] ?? 'Broadcast').toString(),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text((b['message'] ?? b['body'] ?? '').toString()),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDisputesTab(AdminProvider provider, LanguageProvider lang) {
    final allItems = <({String kind, int id, String title, String desc, String path})>[
      for (final r in provider.roomReports)
        (
          kind: 'ROOM_REPORT',
          id: ((r['reportId'] ?? r['id'] ?? 0) as num).toInt(),
          title: (r['reason'] ?? 'Room Report').toString(),
          desc: (r['description'] ?? '').toString(),
          path: ApiConfig.reviewRoomReport(
            ((r['reportId'] ?? r['id'] ?? 0) as num).toInt(),
          ),
        ),
      for (final d in provider.disputeReports)
        (
          kind: 'DISPUTE',
          id: ((d['disputeId'] ?? d['id'] ?? 0) as num).toInt(),
          title: (d['subject'] ?? d['title'] ?? 'Dispute').toString(),
          desc: (d['description'] ?? '').toString(),
          path: ApiConfig.reviewDisputeReport(
            ((d['disputeId'] ?? d['id'] ?? 0) as num).toInt(),
          ),
        ),
      for (final s in provider.supportRequests)
        (
          kind: 'SUPPORT',
          id: ((s['requestId'] ?? s['id'] ?? 0) as num).toInt(),
          title: (s['subject'] ?? s['category'] ?? 'Support').toString(),
          desc: (s['message'] ?? s['description'] ?? '').toString(),
          path: ApiConfig.reviewSupportRequest(
            ((s['requestId'] ?? s['id'] ?? 0) as num).toInt(),
          ),
        ),
    ];

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: _refresh,
      child: allItems.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: Text(
                    lang.t('no_pending_rooms_desc'),
                    style: const TextStyle(color: ThemeConfig.textMuted),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: allItems.length,
              itemBuilder: (context, index) {
                final item = allItems[index];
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
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              StatusBadge(status: item.kind),
                            ],
                          ),
                          if (item.desc.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(item.desc),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () =>
                                      _reviewItem(item.path, 'REJECTED'),
                                  child: Text(lang.t('reject')),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () =>
                                      _reviewItem(item.path, 'RESOLVED'),
                                  child: Text(lang.t('resolve')),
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
    );
  }
}
