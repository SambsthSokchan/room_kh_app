import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/status_badge.dart';

/// Renter Profile tab with Become a Landlord banner and links to all Slice 4 screens.
class UserProfileScreen extends StatelessWidget {
  final Future<void> Function() onLogout;

  const UserProfileScreen({super.key, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final lang = context.watch<LanguageProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: ThemeConfig.emeraldSoft,
                  child: Text(
                    (user?.fullName.isNotEmpty ?? false)
                        ? user!.fullName[0].toUpperCase()
                        : 'R',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.primaryEmerald,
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
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '',
                        style: const TextStyle(
                          fontSize: 13,
                          color: ThemeConfig.textMuted,
                        ),
                      ),
                      if (user != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          '${user.userSegment.label} • ${user.phoneNumber}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: ThemeConfig.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (user != null) StatusBadge(status: user.status),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Become a Landlord banner
        Card(
          color: ThemeConfig.emeraldSoft,
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: ThemeConfig.primaryEmerald,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.apartment_rounded, color: Colors.white),
            ),
            title: Text(
              lang.t('become_landlord_title'),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: ThemeConfig.primaryEmerald,
              ),
            ),
            subtitle: Text(
              lang.t('become_landlord_banner_desc'),
              style: const TextStyle(fontSize: 12.5),
            ),
            trailing: const Icon(
              Icons.chevron_right_rounded,
              color: ThemeConfig.primaryEmerald,
            ),
            onTap: () =>
                Navigator.of(context).pushNamed(RouteConfig.becomeLandlord),
          ),
        ),
        const SizedBox(height: 12),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.edit_outlined,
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
                  Icons.favorite_outline_rounded,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(lang.t('saved_rooms')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.of(context).pushNamed(RouteConfig.favoriteRooms),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.description_outlined,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(lang.t('active_contract_title')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.of(context).pushNamed(RouteConfig.activeContract),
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
                  Icons.chat_bubble_outline_rounded,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(lang.t('messages_title')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.of(context).pushNamed(RouteConfig.messagesInbox),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.support_agent_outlined,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(lang.t('support_dispute_title')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.of(context).pushNamed(RouteConfig.supportDispute),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.lock_outline,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(lang.t('change_password_title')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    Navigator.of(context).pushNamed(RouteConfig.changePassword),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.language_outlined,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(lang.t('preferred_language')),
                trailing: const LanguageToggleChip(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: onLogout,
          icon: const Icon(Icons.logout_rounded),
          label: Text(lang.t('sign_out')),
        ),
      ],
    );
  }
}
