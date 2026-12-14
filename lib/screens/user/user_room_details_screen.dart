import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/room_comment_model.dart';
import '../../models/room_model.dart';
import '../../models/room_rating_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/review_service.dart';
import '../../services/room_service.dart';
import '../../utils/money_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/status_badge.dart';
import '../shared/messages_inbox_screen.dart';

/// Full room details screen with photo carousel, facilities, reviews preview, and booking bar.
class UserRoomDetailsScreen extends StatefulWidget {
  final RoomModel initialRoom;

  const UserRoomDetailsScreen({super.key, required this.initialRoom});

  @override
  State<UserRoomDetailsScreen> createState() => _UserRoomDetailsScreenState();
}

class _UserRoomDetailsScreenState extends State<UserRoomDetailsScreen> {
  late RoomModel _room;
  int _photoIndex = 0;
  List<RoomRatingModel> _ratings = const [];
  List<RoomCommentModel> _comments = const [];

  @override
  void initState() {
    super.initState();
    _room = widget.initialRoom;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadExtras());
  }

  Future<void> _loadExtras() async {
    final roomService = context.read<RoomService>();
    final reviewService = context.read<ReviewService>();
    final token = context.read<AuthProvider>().token;

    try {
      final results = await Future.wait([
        roomService.fetchPublicRoomDetails(_room.roomId, token: token),
        reviewService.fetchRatings(_room.roomId, token: token),
        reviewService.fetchComments(_room.roomId, token: token),
      ]);
      if (!mounted) return;
      setState(() {
        _room = results[0] as RoomModel;
        _ratings = results[1] as List<RoomRatingModel>;
        _comments = results[2] as List<RoomCommentModel>;
      });
    } catch (_) {
      // Keep initialRoom data if optional refresh fails.
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final favProvider = context.watch<FavoriteProvider>();
    final isFav = favProvider.isFavorite(_room.roomId);

    final photos = _room.photos;
    final locationParts = <String>[
      if (_room.address.isNotEmpty) _room.address,
      if (_room.district.isNotEmpty) _room.district,
      if (_room.city.isNotEmpty) _room.city,
    ];

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: ListView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          // Hero photo carousel with floating back & favorite buttons
          SizedBox(
            height: 270,
            child: Stack(
              children: [
                if (photos.isEmpty)
                  Container(
                    color: ThemeConfig.surfaceContainer,
                    child: const Center(
                      child: Icon(
                        Icons.bedroom_parent_outlined,
                        size: 56,
                        color: ThemeConfig.textMuted,
                      ),
                    ),
                  )
                else
                  PageView.builder(
                    itemCount: photos.length,
                    onPageChanged: (i) => setState(() => _photoIndex = i),
                    itemBuilder: (_, index) {
                      final url = photos[index].photoUrl;
                      if (!url.startsWith('http') && !kIsWeb) {
                        return Image.file(
                          File(url),
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            color: ThemeConfig.surfaceContainer,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              color: ThemeConfig.textMuted,
                            ),
                          ),
                        );
                      }
                      return CachedNetworkImage(
                        imageUrl: url,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          color: ThemeConfig.surfaceContainer,
                        ),
                        errorWidget: (_, _, _) => Container(
                          color: ThemeConfig.surfaceContainer,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: ThemeConfig.textMuted,
                          ),
                        ),
                      );
                    },
                  ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 14,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.94),
                    shape: const CircleBorder(),
                    elevation: 1,
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: ThemeConfig.textDark,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  right: 14,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: 0.94),
                        shape: const CircleBorder(),
                        elevation: 1,
                        child: IconButton(
                          tooltip: lang.t('report_room'),
                          onPressed: () => Navigator.of(context).pushNamed(
                            RouteConfig.reportRoom,
                            arguments: _room,
                          ),
                          icon: const Icon(
                            Icons.flag_outlined,
                            color: ThemeConfig.textDark,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: Colors.white.withValues(alpha: 0.94),
                        shape: const CircleBorder(),
                        elevation: 1,
                        child: IconButton(
                          tooltip: lang.t('saved_rooms'),
                          onPressed: () =>
                              favProvider.toggleFavorite(_room, auth.token),
                          icon: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: isFav
                                ? ThemeConfig.primaryEmerald
                                : ThemeConfig.textDark,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (photos.isNotEmpty)
                  Positioned(
                    bottom: 12,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.62),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_photoIndex + 1} / ${photos.length}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusBadge(status: _room.status),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: ThemeConfig.primaryEmerald,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${MoneyUtils.formatUsdCompact(_room.monthlyRent)} / ${lang.t('per_month')}',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _room.title,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: ThemeConfig.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                if (locationParts.isNotEmpty)
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: ThemeConfig.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          locationParts.join(', '),
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: ThemeConfig.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                if (_room.nearbyUniversity.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.school_outlined,
                        size: 16,
                        color: ThemeConfig.primaryEmerald,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _room.nearbyUniversity,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: ThemeConfig.primaryEmerald,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),

                // Description
                if (_room.description.isNotEmpty) ...[
                  Text(
                    lang.t('description'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _room.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Facilities
                if (_room.facilities.isNotEmpty) ...[
                  Text(
                    lang.t('facilities'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _room.facilities
                        .map(
                          (f) => Chip(
                            label: Text(f.facilityName),
                            backgroundColor: ThemeConfig.surfaceContainer,
                            side: BorderSide.none,
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Verified landlord card
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: ThemeConfig.emeraldSoft,
                      child: const Icon(
                        Icons.verified_user_outlined,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                    title: Text(
                      _room.landlordBusinessName.isNotEmpty
                          ? _room.landlordBusinessName
                          : (_room.landlordName.isNotEmpty
                              ? _room.landlordName
                              : lang.t('verified_landlord')),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      _room.landlordPhone.isNotEmpty
                          ? _room.landlordPhone
                          : lang.t('verified_landlord'),
                    ),
                    trailing: const StatusBadge(status: 'VERIFIED'),
                  ),
                ),
                const SizedBox(height: 16),

                // Ratings & comments preview
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () async {
                      await Navigator.of(context).pushNamed(
                        RouteConfig.roomReviews,
                        arguments: _room,
                      );
                      _loadExtras();
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  lang.t('ratings_and_reviews'),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${_room.averageRating.toStringAsFixed(1)} (${_ratings.length})',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_ratings.isEmpty && _comments.isEmpty)
                            Text(
                              lang.t('no_reviews_yet'),
                              style: const TextStyle(
                                fontSize: 13,
                                color: ThemeConfig.textMuted,
                              ),
                            )
                          else ...[
                            if (_ratings.isNotEmpty)
                              Text(
                                '${_ratings.first.userName}: "${_ratings.first.review}"',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            if (_comments.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                '${_comments.first.userName}: ${_comments.first.content}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: ThemeConfig.textMuted,
                                ),
                              ),
                            ],
                          ],
                          const SizedBox(height: 12),
                          OutlinedButton(
                            onPressed: () async {
                              await Navigator.of(context).pushNamed(
                                RouteConfig.roomReviews,
                                arguments: _room,
                              );
                              _loadExtras();
                            },
                            child: Text(lang.t('view_all_reviews')),
                          ),
                        ],
                      ),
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
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: CustomButton(
                  label: lang.t('message_landlord'),
                  outlined: true,
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: () {
                    final peer = _room.landlordBusinessName.isNotEmpty
                        ? _room.landlordBusinessName
                        : (_room.landlordName.isNotEmpty
                            ? _room.landlordName
                            : lang.t('verified_landlord'));
                    Navigator.of(context).pushNamed(
                      RouteConfig.roomChat,
                      arguments: RoomChatArgs(
                        roomId: _room.roomId,
                        roomTitle: _room.title,
                        peerName: peer,
                        monthlyRent: _room.monthlyRent,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: CustomButton(
                  label: lang.t('book_room'),
                  icon: Icons.event_available_rounded,
                  onPressed: () => Navigator.of(context).pushNamed(
                    RouteConfig.bookingRequest,
                    arguments: _room,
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
