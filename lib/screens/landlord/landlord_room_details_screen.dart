import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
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

/// Landlord room details view matching the Stitch layout with photo carousel & edit actions.
class LandlordRoomDetailsScreen extends StatefulWidget {
  final RoomModel room;

  const LandlordRoomDetailsScreen({super.key, required this.room});

  @override
  State<LandlordRoomDetailsScreen> createState() =>
      _LandlordRoomDetailsScreenState();
}

class _LandlordRoomDetailsScreenState extends State<LandlordRoomDetailsScreen> {
  int _photoIndex = 0;

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final room = widget.room;
    final photos = room.photos;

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
                      room.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.textDark,
                      ),
                    ),
                  ),
                  const LanguageToggleChip(),
                  const SizedBox(width: 8),
                  Material(
                    color: ThemeConfig.surfaceCard,
                    shape: const CircleBorder(
                      side: BorderSide(color: ThemeConfig.border),
                    ),
                    child: IconButton(
                      tooltip: lang.t('edit_room'),
                      onPressed: () => Navigator.of(context).pushNamed(
                        RouteConfig.editRoom,
                        arguments: room,
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 19),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(
              child: ListView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  // Photo carousel with dual status pills & price badge
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      height: 220,
                      child: Stack(
                        children: [
                          if (photos.isEmpty)
                            Container(
                              color: ThemeConfig.surfaceContainer,
                              child: const Center(
                                child: Icon(
                                  Icons.bedroom_parent_outlined,
                                  size: 48,
                                  color: ThemeConfig.textMuted,
                                ),
                              ),
                            )
                          else
                            PageView.builder(
                              itemCount: photos.length,
                              onPageChanged: (i) =>
                                  setState(() => _photoIndex = i),
                              itemBuilder: (_, index) {
                                final url = photos[index].photoUrl;
                                if (!url.startsWith('http') && !kIsWeb) {
                                  return Image.file(
                                    File(url),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: ThemeConfig.surfaceContainer,
                                      child: const Icon(
                                        Icons.bedroom_parent_outlined,
                                        size: 48,
                                      ),
                                    ),
                                  );
                                }
                                return CachedNetworkImage(
                                  imageUrl: url,
                                  fit: BoxFit.cover,
                                  errorWidget: (_, _, _) => Container(
                                    color: ThemeConfig.surfaceContainer,
                                    child: const Icon(
                                      Icons.bedroom_parent_outlined,
                                      size: 48,
                                    ),
                                  ),
                                );
                              },
                            ),
                          Positioned(
                            top: 10,
                            left: 10,
                            child: Row(
                              children: [
                                StatusBadge(status: room.moderationStatus),
                                const SizedBox(width: 6),
                                StatusBadge(status: room.status),
                              ],
                            ),
                          ),
                          Positioned(
                            bottom: 10,
                            left: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: ThemeConfig.primaryEmerald,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${MoneyUtils.formatUsdCompact(room.monthlyRent)}${lang.t('per_mo_short')}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          if (photos.isNotEmpty)
                            Positioned(
                              bottom: 10,
                              right: 10,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${_photoIndex + 1} / ${photos.length}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Room info & facilities card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            room.title,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            [
                              if (room.address.isNotEmpty) room.address,
                              if (room.district.isNotEmpty) room.district,
                              if (room.nearbyUniversity.isNotEmpty)
                                room.nearbyUniversity,
                            ].join(' • '),
                            style: const TextStyle(
                              fontSize: 13,
                              color: ThemeConfig.textMuted,
                            ),
                          ),
                          if (room.facilities.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: room.facilities
                                  .map(
                                    (f) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: ThemeConfig.background,
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: ThemeConfig.border,
                                        ),
                                      ),
                                      child: Text(
                                        f.facilityName,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: ThemeConfig.textDark,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (room.description.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Text(
                              lang.t('description'),
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              room.description,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: ThemeConfig.textMuted,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Reviews card
                  Card(
                    child: ListTile(
                      leading: const Icon(
                        Icons.rate_review_outlined,
                        color: ThemeConfig.primaryEmerald,
                      ),
                      title: Text(
                        lang.t('ratings_and_reviews'),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: ThemeConfig.warningContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${room.averageRating.toStringAsFixed(1)} ★ (${room.ratingCount})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: ThemeConfig.warningAmber,
                          ),
                        ),
                      ),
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
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: const BoxDecoration(
            color: ThemeConfig.surfaceCard,
            border: Border(top: BorderSide(color: ThemeConfig.border)),
          ),
          child: Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: lang.t('change_status'),
                  outlined: true,
                  onPressed: () => Navigator.of(context).pushNamed(
                    RouteConfig.editRoom,
                    arguments: room,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: CustomButton(
                  label: lang.t('edit_room'),
                  icon: Icons.edit_outlined,
                  onPressed: () => Navigator.of(context).pushNamed(
                    RouteConfig.editRoom,
                    arguments: room,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
