import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/room_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/room_card.dart';

/// Renter Home tab matching the Stitch `Renter Dashboard` layout.
class UserDashboardScreen extends StatelessWidget {
  final UserDashboardData? dashboard;
  final bool isDashboardLoading;
  final String? dashboardError;
  final Future<void> Function() onRefresh;
  final void Function(RoomSearchFilter filter) onOpenSearch;

  const UserDashboardScreen({
    super.key,
    required this.dashboard,
    required this.isDashboardLoading,
    required this.dashboardError,
    required this.onRefresh,
    required this.onOpenSearch,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final roomProvider = context.watch<RoomProvider>();
    final favProvider = context.watch<FavoriteProvider>();

    if (isDashboardLoading && dashboard == null) {
      return LoadingWidget(message: lang.t('loading'));
    }
    if (dashboardError != null && dashboard == null) {
      return ErrorStateWidget(
        title: lang.t('unable_to_load_dashboard'),
        message: dashboardError!,
        retryLabel: lang.t('retry'),
        onRetry: onRefresh,
      );
    }

    final data = dashboard;
    final fullName = data?.fullName ?? auth.user?.fullName ?? 'Renter';
    final firstName = fullName.trim().split(' ').first;

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Greeting header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lang.t('location_cambodia'),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${lang.t('hello_prefix')} $firstName',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.textDark,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: lang.t('saved_rooms'),
                onPressed: () =>
                    Navigator.of(context).pushNamed(RouteConfig.favoriteRooms),
                icon: Badge(
                  isLabelVisible: favProvider.favoriteIds.isNotEmpty,
                  label: Text('${favProvider.favoriteIds.length}'),
                  child: const Icon(
                    Icons.favorite_border_rounded,
                    color: ThemeConfig.primaryEmerald,
                  ),
                ),
              ),
              Material(
                color: ThemeConfig.surfaceCard,
                shape: const CircleBorder(
                  side: BorderSide(color: ThemeConfig.border),
                ),
                child: IconButton(
                  tooltip: lang.t('notifications'),
                  onPressed: () => Navigator.of(context)
                      .pushNamed(RouteConfig.userNotifications),
                  icon: Badge(
                    isLabelVisible: (data?.unreadNotificationsCount ?? 0) > 0,
                    backgroundColor: ThemeConfig.warningAmber,
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Search bar entry
          InkWell(
            onTap: () => onOpenSearch(const RoomSearchFilter()),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: ThemeConfig.surfaceCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: ThemeConfig.border),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.search_rounded,
                    color: ThemeConfig.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      lang.t('search_bar_hint'),
                      style: const TextStyle(
                        fontSize: 14,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Quick filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _QuickFilterChip(
                  label: lang.t('quick_filter_phnom_penh'),
                  selected: true,
                  onTap: () => onOpenSearch(
                    const RoomSearchFilter(city: 'Phnom Penh'),
                  ),
                ),
                const SizedBox(width: 8),
                _QuickFilterChip(
                  label: lang.t('siem_reap'),
                  onTap: () => onOpenSearch(
                    const RoomSearchFilter(city: 'Siem Reap'),
                  ),
                ),
                const SizedBox(width: 8),
                _QuickFilterChip(
                  label: lang.t('quick_filter_under_100'),
                  onTap: () => onOpenSearch(
                    const RoomSearchFilter(maxRent: 100),
                  ),
                ),
                const SizedBox(width: 8),
                _QuickFilterChip(
                  label: lang.t('quick_filter_near_rupp'),
                  onTap: () => onOpenSearch(
                    const RoomSearchFilter(nearbyUniversity: 'RUPP'),
                  ),
                ),
                const SizedBox(width: 8),
                _QuickFilterChip(
                  label: lang.t('quick_filter_wifi'),
                  onTap: () => onOpenSearch(
                    const RoomSearchFilter(facility: 'Wi-Fi'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Compact Active Booking / Next Rent Due summary card
          if (data != null) ...[
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => Navigator.of(context)
                    .pushNamed(RouteConfig.activeContract),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.t('active_booking'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${data.activeContracts}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ThemeConfig.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.t('next_rent_due'),
                              style: const TextStyle(
                                fontSize: 12,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              MoneyUtils.formatUsdCompact(data.totalDueAmount),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: ThemeConfig.primaryEmerald,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: ThemeConfig.emeraldSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chevron_right_rounded,
                          color: ThemeConfig.primaryEmerald,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],

          // Featured verified rooms header
          Row(
            children: [
              Expanded(
                child: Text(
                  lang.t('featured_rooms'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: ThemeConfig.textDark,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onOpenSearch(const RoomSearchFilter()),
                child: Text(
                  lang.t('see_all'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ThemeConfig.primaryEmerald,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (roomProvider.isFeaturedLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: LoadingWidget(),
            )
          else if (roomProvider.featuredError != null)
            ErrorStateWidget(
              title: lang.t('unable_to_load_rooms'),
              message: roomProvider.featuredError!,
              retryLabel: lang.t('retry'),
              onRetry: () => roomProvider.loadFeaturedRooms(token: auth.token),
            )
          else if (roomProvider.featuredRooms.isEmpty)
            EmptyStateWidget(
              icon: Icons.bedroom_parent_outlined,
              title: lang.t('no_rooms_found'),
              message: lang.t('no_rooms_desc'),
            )
          else
            ...roomProvider.featuredRooms.map(
              (room) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RoomCard(
                  room: room,
                  isFavorite: favProvider.isFavorite(room.roomId),
                  onTap: () => Navigator.of(context).pushNamed(
                    RouteConfig.roomDetails,
                    arguments: room,
                  ),
                  onToggleFavorite: () =>
                      favProvider.toggleFavorite(room, auth.token),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _QuickFilterChip({
    required this.label,
    this.selected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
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
