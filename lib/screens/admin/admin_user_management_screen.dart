import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/admin_service.dart';
import '../../services/api_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Admin Users tab with search, role filters, user actions, and audit timeline.
class AdminUserManagementScreen extends StatefulWidget {
  const AdminUserManagementScreen({super.key});

  @override
  State<AdminUserManagementScreen> createState() =>
      _AdminUserManagementScreenState();
}

class _AdminUserManagementScreenState extends State<AdminUserManagementScreen> {
  final _searchController = TextEditingController();
  String _roleFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<AdminProvider>().loadUsers(token);
  }

  Future<void> _openActionDialog(UserModel user) async {
    final lang = context.read<LanguageProvider>();
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    String selectedAction = 'SUSPEND';
    final noteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text('${lang.t('user_action')}: ${user.fullName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: selectedAction,
                items: const [
                  DropdownMenuItem(value: 'ACTIVATE', child: Text('ACTIVATE')),
                  DropdownMenuItem(value: 'SUSPEND', child: Text('SUSPEND')),
                  DropdownMenuItem(value: 'BLOCK', child: Text('BLOCK')),
                  DropdownMenuItem(value: 'UNBLOCK', child: Text('UNBLOCK')),
                  DropdownMenuItem(value: 'DELETE', child: Text('DELETE')),
                ],
                onChanged: (v) {
                  if (v != null) setDlgState(() => selectedAction = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: lang.t('action_note_required'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(lang.t('close')),
            ),
            FilledButton(
              onPressed: () {
                if (noteCtrl.text.trim().isEmpty) return;
                Navigator.of(ctx).pop(true);
              },
              child: Text(lang.t('save_changes')),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await context.read<AdminService>().performUserAction(
            token: token,
            userId: user.userId,
            action: selectedAction,
            note: noteCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('user_action_applied')),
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

  Future<void> _openAuditSheet(UserModel user) async {
    final lang = context.read<LanguageProvider>();
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    List<Map<String, dynamic>> logs = const [];
    try {
      logs = await context.read<AdminService>().fetchUserAudit(
            token,
            user.userId,
          );
    } catch (_) {}

    if (!mounted) return;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ThemeConfig.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${lang.t('audit_timeline')} • ${user.fullName}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            if (logs.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  lang.t('no_dashboard_data'),
                  style: const TextStyle(color: ThemeConfig.textMuted),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: logs.length,
                  itemBuilder: (_, i) {
                    final item = logs[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text((item['action'] ?? 'EVENT').toString()),
                      subtitle: Text((item['note'] ?? item['reason'] ?? '').toString()),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<AdminProvider>();
    final query = _searchController.text.trim().toLowerCase();

    final filtered = provider.users.where((u) {
      final matchesRole =
          _roleFilter == 'ALL' || u.role.apiValue == _roleFilter;
      final matchesQuery = query.isEmpty ||
          u.fullName.toLowerCase().contains(query) ||
          u.email.toLowerCase().contains(query);
      return matchesRole && matchesQuery;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  lang.t('user_management_title'),
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: ThemeConfig.textDark,
                  ),
                ),
              ),
              Text(
                '${filtered.length}',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: ThemeConfig.textMuted,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: lang.t('search_users_hint'),
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: ['ALL', 'RENTER', 'LANDLORD', 'ADMIN'].map((role) {
              final selected = _roleFilter == role;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ActionChip(
                  label: Text(
                    role,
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
                  onPressed: () => setState(() => _roleFilter = role),
                ),
              );
            }).toList(),
          ),
        ),
        Expanded(
          child: provider.isLoading && provider.users.isEmpty
              ? LoadingWidget(message: lang.t('loading'))
              : filtered.isEmpty
                  ? EmptyStateWidget(
                      icon: Icons.people_outline,
                      title: lang.t('user_management_title'),
                      message: lang.t('oversight_404_note'),
                    )
                  : RefreshIndicator(
                      color: ThemeConfig.primaryEmerald,
                      onRefresh: _refresh,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final u = filtered[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              child: ListTile(
                                title: Text(
                                  u.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Text(
                                  '${u.email} • ${u.role.apiValue}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    StatusBadge(status: u.status),
                                    IconButton(
                                      tooltip: lang.t('view_audit'),
                                      onPressed: () => _openAuditSheet(u),
                                      icon: const Icon(Icons.history_rounded),
                                    ),
                                    IconButton(
                                      tooltip: lang.t('user_action'),
                                      onPressed: () => _openActionDialog(u),
                                      icon: const Icon(Icons.more_vert_rounded),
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
    );
  }
}
