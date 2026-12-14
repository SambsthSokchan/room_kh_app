import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../models/landlord_upgrade_request_model.dart';
import '../../models/room_model.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../services/admin_service.dart';
import '../../services/api_service.dart';
import '../../utils/money_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Admin Moderation tab with segmented `"Rooms" | "Landlord Upgrades"` queues.
class RoomModerationScreen extends StatefulWidget {
  const RoomModerationScreen({super.key});

  @override
  State<RoomModerationScreen> createState() => _RoomModerationScreenState();
}

class _RoomModerationScreenState extends State<RoomModerationScreen> {
  int _segment = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<AdminProvider>().loadModerationQueues(token);
  }

  Future<void> _moderateRoom(RoomModel room, bool approved) async {
    final lang = context.read<LanguageProvider>();
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    final noteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(approved ? lang.t('approve') : lang.t('reject')),
        content: TextField(
          controller: noteCtrl,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: lang.t('moderation_note_optional'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(lang.t('close')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(approved ? lang.t('approve') : lang.t('reject')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await context.read<AdminService>().moderateRoom(
            token: token,
            roomId: room.roomId,
            approved: approved,
            note: noteCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('room_moderated')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      await _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: ThemeConfig.errorRed),
      );
    }
  }

  Future<void> _reviewUpgrade(
    LandlordUpgradeRequestModel req,
    bool approved,
  ) async {
    final lang = context.read<LanguageProvider>();
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;

    final noteCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(approved ? lang.t('approve') : lang.t('reject')),
        content: TextField(
          controller: noteCtrl,
          maxLines: 2,
          decoration: InputDecoration(
            labelText: lang.t('moderation_note_optional'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(lang.t('close')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(approved ? lang.t('approve') : lang.t('reject')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await context.read<AdminService>().reviewUpgrade(
            token: token,
            requestId: req.requestId,
            approved: approved,
            note: noteCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang.t('upgrade_reviewed')),
          backgroundColor: ThemeConfig.primaryEmerald,
        ),
      );
      await _refresh();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: ThemeConfig.errorRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<AdminProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: ThemeConfig.surfaceContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ModerationTabPill(
                    label: '${lang.t('rooms')} (${provider.pendingRooms.length})',
                    selected: _segment == 0,
                    onTap: () => setState(() => _segment = 0),
                  ),
                ),
                Expanded(
                  child: _ModerationTabPill(
                    label:
                        '${lang.t('landlord_upgrades_tab')} (${provider.pendingUpgrades.length})',
                    selected: _segment == 1,
                    onTap: () => setState(() => _segment = 1),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: provider.isLoading &&
                  provider.pendingRooms.isEmpty &&
                  provider.pendingUpgrades.isEmpty
              ? LoadingWidget(message: lang.t('loading'))
              : provider.error != null &&
                      provider.pendingRooms.isEmpty &&
                      provider.pendingUpgrades.isEmpty
                  ? ErrorStateWidget(
                      title: lang.t('unable_to_load_dashboard'),
                      message: provider.error!,
                      retryLabel: lang.t('retry'),
                      onRetry: _refresh,
                    )
                  : _segment == 0
                      ? _buildRoomsQueue(provider.pendingRooms, lang)
                      : _buildUpgradesQueue(provider.pendingUpgrades, lang),
        ),
      ],
    );
  }

  Widget _buildRoomsQueue(List<RoomModel> rooms, LanguageProvider lang) {
    if (rooms.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.fact_check_outlined,
        title: lang.t('no_pending_rooms'),
        message: lang.t('no_pending_rooms_desc'),
      );
    }

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: rooms.length,
        itemBuilder: (context, index) {
          final room = rooms[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (room.primaryPhotoUrl != null)
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: !room.primaryPhotoUrl!.startsWith('http') && !kIsWeb
                          ? Image.file(
                              File(room.primaryPhotoUrl!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: ThemeConfig.surfaceContainer,
                                child: const Icon(
                                  Icons.bedroom_parent_outlined,
                                  size: 40,
                                  color: ThemeConfig.textMuted,
                                ),
                              ),
                            )
                          : CachedNetworkImage(
                              imageUrl: room.primaryPhotoUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => Container(
                                color: ThemeConfig.surfaceContainer,
                                child: const Icon(
                                  Icons.bedroom_parent_outlined,
                                  size: 40,
                                  color: ThemeConfig.textMuted,
                                ),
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
                            Expanded(
                              child: Text(
                                room.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: ThemeConfig.textDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${MoneyUtils.formatUsdCompact(room.monthlyRent)}${lang.t('per_mo_short')}',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: ThemeConfig.primaryEmerald,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            if (room.landlordBusinessName.isNotEmpty)
                              room.landlordBusinessName,
                            if (room.district.isNotEmpty) room.district,
                            if (room.nearbyUniversity.isNotEmpty)
                              room.nearbyUniversity,
                          ].join(' • '),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: ThemeConfig.textMuted,
                          ),
                        ),
                        if (room.facilities.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: room.facilities
                                .take(4)
                                .map(
                                  (f) => Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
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
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: ThemeConfig.textDark,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _moderateRoom(room, false),
                            child: Text(lang.t('reject')),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _moderateRoom(room, true),
                            child: Text(lang.t('approve')),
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
    );
  }

  Widget _buildUpgradesQueue(
    List<LandlordUpgradeRequestModel> requests,
    LanguageProvider lang,
  ) {
    if (requests.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.verified_user_outlined,
        title: lang.t('no_pending_upgrades'),
        message: lang.t('no_pending_upgrades_desc'),
      );
    }

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: _refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: requests.length,
        itemBuilder: (context, index) {
          final r = requests[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            r.businessName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        StatusBadge(status: r.status),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${r.businessType} • ${r.district}, ${r.city}',
                      style: const TextStyle(color: ThemeConfig.textMuted),
                    ),
                    const SizedBox(height: 4),
                    Text('${r.idType}: ${r.idNumber}'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => _reviewUpgrade(r, false),
                            child: Text(lang.t('reject')),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => _reviewUpgrade(r, true),
                            child: Text(lang.t('approve')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ModerationTabPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModerationTabPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? ThemeConfig.surfaceCard : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? ThemeConfig.textDark : ThemeConfig.textMuted,
          ),
        ),
      ),
    );
  }
}
