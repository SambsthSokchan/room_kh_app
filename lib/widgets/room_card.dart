import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/theme_config.dart';
import '../models/room_model.dart';
import '../providers/language_provider.dart';
import '../utils/money_utils.dart';
import 'status_badge.dart';

/// Featured vertical room card matching the Stitch `Renter Dashboard` layout.
class RoomCard extends StatelessWidget {
  final RoomModel room;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const RoomCard({
    super.key,
    required this.room,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final subtitleParts = <String>[
      if (room.nearbyUniversity.isNotEmpty) room.nearbyUniversity,
      if (room.district.isNotEmpty) room.district,
      if (room.facilities.isNotEmpty)
        room.facilities.take(3).map((f) => f.facilityName).join(', '),
    ];
    final subtitle =
        subtitleParts.isNotEmpty ? subtitleParts.join(' • ') : room.city;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: RoomThumbnail(photoUrl: room.primaryPhotoUrl),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: StatusBadge(status: room.status),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.92),
                    shape: const CircleBorder(),
                    child: IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: onToggleFavorite,
                      icon: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite
                            ? ThemeConfig.errorRed
                            : ThemeConfig.textMuted,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: ThemeConfig.primaryEmerald,
                      borderRadius: BorderRadius.circular(10),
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
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          room.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: ThemeConfig.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StarRatingPill(rating: room.averageRating),
                    ],
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact horizontal room card matching the Stitch `Search Room` list layout.
class RoomCompactCard extends StatelessWidget {
  final RoomModel room;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const RoomCompactCard({
    super.key,
    required this.room,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final subtitleParts = <String>[
      if (room.nearbyUniversity.isNotEmpty) room.nearbyUniversity,
      if (room.district.isNotEmpty) room.district,
      if (room.roomType.isNotEmpty) room.roomType,
    ];
    final subtitle =
        subtitleParts.isNotEmpty ? subtitleParts.join(' • ') : room.city;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: RoomThumbnail(photoUrl: room.primaryPhotoUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            room.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.textDark,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: onToggleFavorite,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(
                              isFavorite
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 20,
                              color: isFavorite
                                  ? ThemeConfig.primaryEmerald
                                  : ThemeConfig.textMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: ThemeConfig.textMuted,
                        ),
                      ),
                    ],
                    if (room.facilities.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: room.facilities
                            .take(4)
                            .map(
                              (f) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Icon(
                                  _facilityIcon(f.facilityName),
                                  size: 15,
                                  color: ThemeConfig.textMuted,
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          '${MoneyUtils.formatUsdCompact(room.monthlyRent)}${lang.t('per_mo_short')}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: ThemeConfig.primaryEmerald,
                          ),
                        ),
                        const Spacer(),
                        _StarRatingPill(rating: room.averageRating),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static IconData _facilityIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('wifi') || lower.contains('wi-fi')) {
      return Icons.wifi_rounded;
    }
    if (lower.contains('ac') || lower.contains('air')) {
      return Icons.ac_unit_rounded;
    }
    if (lower.contains('park') || lower.contains('moto')) {
      return Icons.local_parking_rounded;
    }
    if (lower.contains('bath') || lower.contains('shower')) {
      return Icons.bathtub_outlined;
    }
    return Icons.check_circle_outline_rounded;
  }
}

class _StarRatingPill extends StatelessWidget {
  final double rating;

  const _StarRatingPill({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: ThemeConfig.warningContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 14,
            color: ThemeConfig.warningAmber,
          ),
          const SizedBox(width: 3),
          Text(
            rating > 0 ? rating.toStringAsFixed(1) : 'New',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ThemeConfig.warningAmber,
            ),
          ),
        ],
      ),
    );
  }
}

class RoomThumbnail extends StatelessWidget {
  final String? photoUrl;
  final double iconSize;

  const RoomThumbnail({
    super.key,
    required this.photoUrl,
    this.iconSize = 36,
  });

  @override
  Widget build(BuildContext context) {
    if (photoUrl == null || photoUrl!.isEmpty) {
      return _placeholder();
    }
    if (!photoUrl!.startsWith('http') && !kIsWeb) {
      return Image.file(
        File(photoUrl!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }
    return CachedNetworkImage(
      imageUrl: photoUrl!,
      fit: BoxFit.cover,
      placeholder: (_, _) => _placeholder(),
      errorWidget: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      color: ThemeConfig.surfaceContainer,
      child: Center(
        child: Icon(
          Icons.bedroom_parent_outlined,
          size: iconSize,
          color: ThemeConfig.textMuted,
        ),
      ),
    );
  }
}
