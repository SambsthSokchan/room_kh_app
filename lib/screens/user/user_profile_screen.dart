import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/message_provider.dart';
import '../../widgets/language_toggle_chip.dart';

/// Renter Profile tab matching the Stitch `My Profile` layout.
class UserProfileScreen extends StatelessWidget {
  final Future<void> Function() onLogout;

  const UserProfileScreen({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final lang = context.watch<LanguageProvider>();
    final favCount = context.watch<FavoriteProvider>().favoriteIds.length;
    final unreadMsgCount =
        context.watch<MessageProvider>().totalUnreadCount;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lang.t('profile'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: ThemeConfig.textDark,
                  ),
                ),
              ),
              const LanguageToggleChip(),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: ThemeConfig.primaryEmerald,
                    child: Text(
                      (user?.fullName.isNotEmpty ?? false)
                          ? user!.fullName[0].toUpperCase()
                          : 'R',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? lang.t('profile'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: ThemeConfig.textDark,
                          ),
                        ),
                        if ((user?.phoneNumber ?? '').isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            user!.phoneNumber,
                            style: const TextStyle(
                              fontSize: 13,
                              color: ThemeConfig.textMuted,
                            ),
                          ),
                        ],
                        if (user != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: ThemeConfig.emeraldSoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              user.userSegment.label,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: ThemeConfig.primaryEmerald,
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
          ),
          const SizedBox(height: 12),

          // Solid emerald Become a Landlord banner
          Card(
            color: ThemeConfig.primaryEmerald,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () =>
                  Navigator.of(context).pushNamed(RouteConfig.becomeLandlord),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lang.t('become_landlord_title'),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            lang.t('become_landlord_banner_desc'),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.favorite_outline_rounded,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('saved_rooms')),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (favCount > 0)
                        _CountBadge(
                          count: '$favCount',
                          bg: ThemeConfig.emeraldSoft,
                          fg: ThemeConfig.primaryEmerald,
                        ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.favoriteRooms),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('messages_title')),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (unreadMsgCount > 0)
                        _CountBadge(
                          count: '$unreadMsgCount',
                          bg: ThemeConfig.warningContainer,
                          fg: ThemeConfig.warningAmber,
                        ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.messagesInbox),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.person_outline_rounded,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('edit_profile_title')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      Navigator.of(context).pushNamed(RouteConfig.editProfile),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.lock_outline_rounded,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('change_password_title')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.changePassword),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.description_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('active_contract_title')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.activeContract),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.receipt_long_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('monthly_bills_title')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      Navigator.of(context).pushNamed(RouteConfig.monthlyBills),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.notifications_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('notifications')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.userNotifications),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.support_agent_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('support_dispute_title')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.supportDispute),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 46,
            child: OutlinedButton.icon(
              onPressed: onLogout,
              style: OutlinedButton.styleFrom(
                foregroundColor: ThemeConfig.errorRed,
                side: const BorderSide(color: ThemeConfig.errorRed),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: Text(
                lang.t('sign_out'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  final String count;
  final Color bg;
  final Color fg;

  const _CountBadge({
    required this.count,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        count,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
