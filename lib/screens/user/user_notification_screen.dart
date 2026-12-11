import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/renter_tenancy_provider.dart';
import '../../utils/date_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';

/// Notifications center wired to `/api/notifications/me` and `/read`.
class UserNotificationScreen extends StatefulWidget {
  const UserNotificationScreen({super.key});

  @override
  State<UserNotificationScreen> createState() => _UserNotificationScreenState();
}

class _UserNotificationScreenState extends State<UserNotificationScreen> {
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

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final token = context.watch<AuthProvider>().token;
    final provider = context.watch<RenterTenancyProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('notifications')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: provider.isLoading
          ? LoadingWidget(message: lang.t('loading'))
          : provider.error != null
              ? ErrorStateWidget(
                  title: lang.t('unable_to_load_dashboard'),
                  message: provider.error!,
                  retryLabel: lang.t('retry'),
                  onRetry: _load,
                )
              : provider.notifications.isEmpty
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
                        itemCount: provider.notifications.length,
                        itemBuilder: (context, index) {
                          final n = provider.notifications[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Card(
                              color: n.isRead
                                  ? ThemeConfig.surfaceCard
                                  : ThemeConfig.emeraldSoft
                                      .withValues(alpha: 0.45),
                              child: ListTile(
                                leading: Stack(
                                  children: [
                                    const Icon(
                                      Icons.notifications_outlined,
                                      color: ThemeConfig.primaryEmerald,
                                    ),
                                    if (!n.isRead)
                                      const Positioned(
                                        right: 0,
                                        top: 0,
                                        child: CircleAvatar(
                                          radius: 4.5,
                                          backgroundColor:
                                              ThemeConfig.warningAmber,
                                        ),
                                      ),
                                  ],
                                ),
                                title: Text(
                                  n.title,
                                  style: TextStyle(
                                    fontWeight: n.isRead
                                        ? FontWeight.w600
                                        : FontWeight.w800,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(n.message),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppDateUtils.formatDateTime(n.createdAt),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        color: ThemeConfig.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                                onTap: () {
                                  if (token != null && !n.isRead) {
                                    provider.markNotificationRead(
                                      token,
                                      n.notificationId,
                                    );
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
