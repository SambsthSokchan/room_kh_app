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

  Future<void> _showReviewDialog({
    required String reviewPath,
    required String itemTitle,
    required String defaultStatus,
  }) async {
    final lang = context.read<LanguageProvider>();
    final result =
        await showModalBottomSheet<({String status, String note})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ThemeConfig.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ReviewQueueSheet(
        itemTitle: itemTitle,
        defaultStatus: defaultStatus,
        lang: lang,
      ),
    );

    if (result != null && mounted) {
      await _reviewItem(reviewPath, result.status, note: result.note);
    }
  }

  Future<void> _reviewItem(
    String reviewPath,
    String status, {
    String note = 'Reviewed by admin',
  }) async {
    final token = context.read<AuthProvider>().token;
    final lang = context.read<LanguageProvider>();
    if (token == null || token.isEmpty) return;

    try {
      await context.read<AdminService>().reviewQueueItem(
            token: token,
            path: reviewPath,
            status: status,
            note: note,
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Text(
            lang.t('disputes_reports_tab'),
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: ThemeConfig.textDark,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: ThemeConfig.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _CommsTabPill(
                    label: lang.t('broadcast_tab'),
                    selected: _segment == 0,
                    onTap: () => setState(() => _segment = 0),
                  ),
                ),
                Expanded(
                  child: _CommsTabPill(
                    label: lang.t('disputes_reports_tab'),
                    selected: _segment == 1,
                    onTap: () => setState(() => _segment = 1),
                  ),
                ),
              ],
            ),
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
          id: ((r['roomReportId'] ?? r['reportId'] ?? r['id'] ?? 0) as num)
              .toInt(),
          title: (r['reason'] ?? 'Room Report').toString(),
          desc: (r['description'] ?? '').toString(),
          path: ApiConfig.reviewRoomReport(
            ((r['roomReportId'] ?? r['reportId'] ?? r['id'] ?? 0) as num)
                .toInt(),
          ),
        ),
      for (final d in provider.disputeReports)
        (
          kind: 'DISPUTE',
          id: ((d['disputeReportId'] ?? d['disputeId'] ?? d['id'] ?? 0) as num)
              .toInt(),
          title: (d['subject'] ??
                  d['title'] ??
                  d['disputeType'] ??
                  'Dispute')
              .toString(),
          desc: (d['disputeDescription'] ?? d['description'] ?? '').toString(),
          path: ApiConfig.reviewDisputeReport(
            ((d['disputeReportId'] ?? d['disputeId'] ?? d['id'] ?? 0) as num)
                .toInt(),
          ),
        ),
      for (final s in provider.supportRequests)
        (
          kind: 'SUPPORT',
          id: ((s['supportId'] ??
                  s['supportRequestId'] ??
                  s['requestId'] ??
                  s['id'] ??
                  0) as num)
              .toInt(),
          title: (s['supportSubject'] ??
                  s['subject'] ??
                  s['supportCategory'] ??
                  s['category'] ??
                  'Support')
              .toString(),
          desc: (s['supportDescription'] ??
                  s['message'] ??
                  s['description'] ??
                  '')
              .toString(),
          path: ApiConfig.reviewSupportRequest(
            ((s['supportId'] ??
                    s['supportRequestId'] ??
                    s['requestId'] ??
                    s['id'] ??
                    0) as num)
                .toInt(),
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
                                  onPressed: () => _showReviewDialog(
                                    reviewPath: item.path,
                                    itemTitle: item.title,
                                    defaultStatus: 'REJECTED',
                                  ),
                                  child: Text(lang.t('reject')),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: FilledButton(
                                  onPressed: () => _showReviewDialog(
                                    reviewPath: item.path,
                                    itemTitle: item.title,
                                    defaultStatus: 'APPROVED',
                                  ),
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

class _CommsTabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CommsTabPill({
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
        padding: const EdgeInsets.symmetric(vertical: 9),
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
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? ThemeConfig.textDark : ThemeConfig.textMuted,
          ),
        ),
      ),
    );
  }
}

class _ReviewQueueSheet extends StatefulWidget {
  final String itemTitle;
  final String defaultStatus;
  final LanguageProvider lang;

  const _ReviewQueueSheet({
    required this.itemTitle,
    required this.defaultStatus,
    required this.lang,
  });

  @override
  State<_ReviewQueueSheet> createState() => _ReviewQueueSheetState();
}

class _ReviewQueueSheetState extends State<_ReviewQueueSheet> {
  final _noteCtrl = TextEditingController();
  late String _selectedStatus = widget.defaultStatus;

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final isReject = widget.defaultStatus == 'REJECTED';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                isReject ? lang.t('reject') : lang.t('resolve'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.itemTitle,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: ThemeConfig.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              if (!isReject) ...[
                Row(
                  children: ['APPROVED', 'REVIEWED'].map((statusOption) {
                    final selected = _selectedStatus == statusOption;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: statusOption == 'APPROVED' ? 8 : 0,
                        ),
                        child: _CommsTabPill(
                          label: statusOption,
                          selected: selected,
                          onTap: () =>
                              setState(() => _selectedStatus = statusOption),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _noteCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: lang.isKhmer
                      ? 'កំណត់ចំណាំ (ស្រេចចិត្ត)'
                      : 'Review note (optional)',
                  hintText: 'Reviewed by admin',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(lang.isKhmer ? 'បោះបង់' : 'Cancel'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        final note = _noteCtrl.text.trim().isEmpty
                            ? 'Reviewed by admin'
                            : _noteCtrl.text.trim();
                        Navigator.of(context).pop((
                          status: _selectedStatus,
                          note: note,
                        ));
                      },
                      child: Text(
                        isReject ? lang.t('reject') : lang.t('resolve'),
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
  }
}
