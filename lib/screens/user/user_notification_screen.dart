import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/notification_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../utils/date_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';

/// Notifications center matching the Stitch layout with filter pills & unread dots.
class UserNotificationScreen extends StatefulWidget {
  const UserNotificationScreen({super.key});

  @override
  State<UserNotificationScreen> createState() => _UserNotificationScreenState();
}

class _UserNotificationScreenState extends State<UserNotificationScreen> {
  String _filter = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<RenterTenancyProvider>().loadNotifications(token);
  }

  Future<void> _markAllRead() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    final provider = context.read<RenterTenancyProvider>();
    for (final n in provider.notifications.where((n) => !n.isRead)) {
      await provider.markNotificationRead(token, n.notificationId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final token = context.watch<AuthProvider>().token;
    final provider = context.watch<RenterTenancyProvider>();

    final filtered = provider.notifications.where((n) {
      if (_filter == 'ALL') return true;
      final hay = '${n.title} ${n.message}'.toUpperCase();
      if (_filter == 'BOOKINGS') {
        return hay.contains('BOOK') || hay.contains('CONTRACT');
      }
      if (_filter == 'PAYMENTS') {
        return hay.contains('BILL') || hay.contains('PAY');
      }
      return true;
    }).toList();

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
                      lang.t('notifications'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.textDark,
                      ),
                    ),
                  ),
                  if (provider.notifications.any((n) => !n.isRead))
                    TextButton(
                      onPressed: _markAllRead,
                      child: Text(
                        lang.t('clear_label'),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: ThemeConfig.primaryEmerald,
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
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  _FilterPill(
                    label: lang.t('all_types'),
                    selected: _filter == 'ALL',
                    onTap: () => setState(() => _filter = 'ALL'),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: lang.t('tab_bookings'),
                    selected: _filter == 'BOOKINGS',
                    onTap: () => setState(() => _filter = 'BOOKINGS'),
                  ),
                  const SizedBox(width: 8),
                  _FilterPill(
                    label: lang.t('tab_payments'),
                    selected: _filter == 'PAYMENTS',
                    onTap: () => setState(() => _filter = 'PAYMENTS'),
                  ),
                ],
              ),
            ),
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
                      : filtered.isEmpty
                          ? EmptyStateWidget(
                              icon: Icons.notifications_none_rounded,
                              title: lang.t('no_notifications_yet'),
                              message: lang.t('no_notifications_desc'),
                            )
                          : RefreshIndicator(
                              color: ThemeConfig.primaryEmerald,
                              onRefresh: _load,
                              child: ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: filtered.length,
                                itemBuilder: (context, index) {
                                  final n = filtered[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Card(
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(14),
                                        onTap: () {
                                          if (token != null && !n.isRead) {
                                            provider.markNotificationRead(
                                              token,
                                              n.notificationId,
                                            );
                                          }
                                          _openNotificationDetail(n, lang);
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  color: n.isRead
                                                      ? ThemeConfig
                                                          .surfaceContainer
                                                      : ThemeConfig.emeraldSoft,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Icon(
                                                  Icons
                                                      .notifications_none_rounded,
                                                  color: n.isRead
                                                      ? ThemeConfig.textMuted
                                                      : ThemeConfig
                                                          .primaryEmerald,
                                                  size: 20,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      n.title,
                                                      style: TextStyle(
                                                        fontSize: 14.5,
                                                        fontWeight: n.isRead
                                                            ? FontWeight.w600
                                                            : FontWeight.w800,
                                                        color: ThemeConfig
                                                            .textDark,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      n.message,
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        color: ThemeConfig
                                                            .textMuted,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
                                                    Text(
                                                      AppDateUtils
                                                          .formatDateTime(
                                                        n.createdAt,
                                                      ),
                                                      style: const TextStyle(
                                                        fontSize: 11.5,
                                                        color: ThemeConfig
                                                            .textMuted,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              if (!n.isRead)
                                                const Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 8,
                                                    top: 4,
                                                  ),
                                                  child: CircleAvatar(
                                                    radius: 4.5,
                                                    backgroundColor: ThemeConfig
                                                        .primaryEmerald,
                                                  ),
                                                ),
                                            ],
                                          ),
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

  void _openNotificationDetail(NotificationModel n, LanguageProvider lang) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: ThemeConfig.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ThemeConfig.emeraldSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      n.type,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    AppDateUtils.formatDateTime(n.createdAt),
                    style: const TextStyle(
                      fontSize: 12,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                n.title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: ThemeConfig.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                n.message.isNotEmpty ? n.message : '-',
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.45,
                  color: ThemeConfig.textDark,
                ),
              ),
              const SizedBox(height: 18),
              OutlinedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(lang.isKhmer ? 'បិទ' : 'Close'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : ThemeConfig.textDark,
        ),
      ),
      backgroundColor:
          selected ? ThemeConfig.primaryEmerald : ThemeConfig.surfaceCard,
      side: selected
          ? BorderSide.none
          : const BorderSide(color: ThemeConfig.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onPressed: onTap,
    );
  }
}
