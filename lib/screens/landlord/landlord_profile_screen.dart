import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/status_badge.dart';

/// Landlord profile & business profile settings screen.
class LandlordProfileScreen extends StatelessWidget {
  const LandlordProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final dashboard = context.watch<LandlordProvider>().dashboard;
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('landlord_profile_title')),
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
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: ThemeConfig.emeraldSoft,
                    child: const Icon(
                      Icons.apartment_rounded,
                      color: ThemeConfig.primaryEmerald,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dashboard?.businessName ??
                              user?.fullName ??
                              lang.t('landlord_profile_title'),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '',
                          style: const TextStyle(color: ThemeConfig.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (user != null) StatusBadge(status: user.status),
                ],
              ),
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
                    Icons.description_outlined,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('contracts_list_title')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.landlordContracts),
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
                      .pushNamed(RouteConfig.landlordNotifications),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: ThemeConfig.primaryEmerald,
                  ),
                  title: Text(lang.t('messages_title')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(RouteConfig.messagesInbox),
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
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.lock_outline,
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
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (!context.mounted) return;
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(RouteConfig.login, (_) => false);
            },
            icon: const Icon(Icons.logout_rounded),
            label: Text(lang.t('sign_out')),
          ),
        ],
      ),
    );
  }
}
