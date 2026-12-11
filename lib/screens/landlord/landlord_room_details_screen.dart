import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/room_model.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/status_badge.dart';

/// Landlord room details view with dual status pills, reviews link, and edit/status bar.
class LandlordRoomDetailsScreen extends StatelessWidget {
  final RoomModel room;

  const LandlordRoomDetailsScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('room_details')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: ListView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          SizedBox(
            height: 220,
            child: room.primaryPhotoUrl != null
                ? CachedNetworkImage(
                    imageUrl: room.primaryPhotoUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      color: ThemeConfig.surfaceContainer,
                      child: const Icon(Icons.bedroom_parent_outlined, size: 48),
                    ),
                  )
                : Container(
                    color: ThemeConfig.surfaceContainer,
                    child: const Icon(
                      Icons.bedroom_parent_outlined,
                      size: 48,
                      color: ThemeConfig.textMuted,
                    ),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(status: room.moderationStatus),
                    const SizedBox(width: 8),
                    StatusBadge(status: room.status),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        room.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${MoneyUtils.formatUsdCompact(room.monthlyRent)}${lang.t('per_mo_short')}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${room.address}, ${room.district}, ${room.city}',
                  style: const TextStyle(color: ThemeConfig.textMuted),
                ),
                if (room.description.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    lang.t('description'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(room.description),
                ],
                const SizedBox(height: 16),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.rate_review_outlined,
                      color: ThemeConfig.primaryEmerald,
                    ),
                    title: Text(lang.t('ratings_and_reviews')),
                    subtitle: Text(
                      '${room.averageRating.toStringAsFixed(1)} (${room.ratingCount})',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pushNamed(
                      RouteConfig.roomReviews,
                      arguments: room,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: ThemeConfig.surfaceCard,
            border: Border(top: BorderSide(color: ThemeConfig.border)),
          ),
          child: CustomButton(
            label: lang.t('edit_room'),
            icon: Icons.edit_outlined,
            onPressed: () => Navigator.of(context).pushNamed(
              RouteConfig.editRoom,
              arguments: room,
            ),
          ),
        ),
      ),
    );
  }
}
