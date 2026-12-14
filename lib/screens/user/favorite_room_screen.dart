import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';

/// Saved / Favorite Rooms list matching the Stitch layout with View Details & Book Now actions.
class FavoriteRoomScreen extends StatefulWidget {
  const FavoriteRoomScreen({super.key});

  @override
  State<FavoriteRoomScreen> createState() => _FavoriteRoomScreenState();
}

class _FavoriteRoomScreenState extends State<FavoriteRoomScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      context.read<FavoriteProvider>().loadFavorites(token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final favProvider = context.watch<FavoriteProvider>();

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
                      lang.t('saved_rooms'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.textDark,
                      ),
                    ),
                  ),
                  const LanguageToggleChip(),
                ],
              ),
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            Expanded(
              child: favProvider.isLoading
                  ? LoadingWidget(message: lang.t('loading'))
                  : favProvider.favoriteRooms.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.favorite_border_rounded,
                          title: lang.t('no_saved_rooms'),
                          message: lang.t('no_saved_rooms_desc'),
                        )
                      : RefreshIndicator(
                          color: ThemeConfig.primaryEmerald,
                          onRefresh: () =>
                              favProvider.loadFavorites(auth.token),
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: favProvider.favoriteRooms.length,
                            itemBuilder: (context, index) {
                              final room = favProvider.favoriteRooms[index];
                              final subtitleParts = <String>[
                                if (room.nearbyUniversity.isNotEmpty)
                                  room.nearbyUniversity,
                                if (room.district.isNotEmpty) room.district,
                                if (room.facilities.isNotEmpty)
                                  room.facilities
                                      .take(2)
                                      .map((f) => f.facilityName)
                                      .join(', '),
                              ];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 14),
                                child: Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Stack(
                                        children: [
                                          AspectRatio(
                                            aspectRatio: 16 / 9,
                                            child: room.primaryPhotoUrl != null
                                                ? (!room.primaryPhotoUrl!
                                                            .startsWith(
                                                                'http') &&
                                                        !kIsWeb
                                                    ? Image.file(
                                                        File(room
                                                            .primaryPhotoUrl!),
                                                        fit: BoxFit.cover,
                                                        errorBuilder:
                                                            (_, _, _) =>
                                                                Container(
                                                          color: ThemeConfig
                                                              .surfaceContainer,
                                                          child: const Icon(
                                                            Icons
                                                                .bedroom_parent_outlined,
                                                            size: 40,
                                                            color: ThemeConfig
                                                                .textMuted,
                                                          ),
                                                        ),
                                                      )
                                                    : CachedNetworkImage(
                                                        imageUrl: room
                                                            .primaryPhotoUrl!,
                                                        fit: BoxFit.cover,
                                                        errorWidget:
                                                            (_, _, _) =>
                                                                Container(
                                                          color: ThemeConfig
                                                              .surfaceContainer,
                                                          child: const Icon(
                                                            Icons
                                                                .bedroom_parent_outlined,
                                                            size: 40,
                                                            color: ThemeConfig
                                                                .textMuted,
                                                          ),
                                                        ),
                                                      ))
                                                : Container(
                                                    color: ThemeConfig
                                                        .surfaceContainer,
                                                    child: const Icon(
                                                      Icons
                                                          .bedroom_parent_outlined,
                                                      size: 40,
                                                      color:
                                                          ThemeConfig.textMuted,
                                                    ),
                                                  ),
                                          ),
                                          Positioned(
                                            top: 10,
                                            right: 10,
                                            child: Material(
                                              color: Colors.white
                                                  .withValues(alpha: 0.94),
                                              shape: const CircleBorder(),
                                              child: IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                onPressed: () =>
                                                    favProvider.toggleFavorite(
                                                  room,
                                                  auth.token,
                                                ),
                                                icon: const Icon(
                                                  Icons.favorite_rounded,
                                                  color: ThemeConfig.errorRed,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            bottom: 10,
                                            left: 10,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 5,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    ThemeConfig.primaryEmerald,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                '${MoneyUtils.formatUsdCompact(room.monthlyRent)}${lang.t('per_mo_short')}',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    room.title,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color:
                                                          ThemeConfig.textDark,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: ThemeConfig
                                                        .warningContainer,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      8,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      const Icon(
                                                        Icons.star_rounded,
                                                        size: 13,
                                                        color: ThemeConfig
                                                            .warningAmber,
                                                      ),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        room.averageRating
                                                            .toStringAsFixed(1),
                                                        style: const TextStyle(
                                                          fontSize: 11.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: ThemeConfig
                                                              .warningAmber,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            if (subtitleParts.isNotEmpty) ...[
                                              const SizedBox(height: 4),
                                              Text(
                                                subtitleParts.join(' • '),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: ThemeConfig.textMuted,
                                                ),
                                              ),
                                            ],
                                            const SizedBox(height: 12),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: CustomButton(
                                                    label: lang.t('view_room'),
                                                    outlined: true,
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pushNamed(
                                                      RouteConfig.roomDetails,
                                                      arguments: room,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: CustomButton(
                                                    label: lang.t('book_now'),
                                                    onPressed: () =>
                                                        Navigator.of(context)
                                                            .pushNamed(
                                                      RouteConfig
                                                          .bookingRequest,
                                                      arguments: room,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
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
}
