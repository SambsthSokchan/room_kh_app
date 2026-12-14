import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/landlord_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Landlord Rooms tab with status filter chips, dual pills, and + Post Room CTA.
class LandlordRoomManagementScreen extends StatefulWidget {
  const LandlordRoomManagementScreen({super.key});

  @override
  State<LandlordRoomManagementScreen> createState() =>
      _LandlordRoomManagementScreenState();
}

class _LandlordRoomManagementScreenState
    extends State<LandlordRoomManagementScreen> {
  String _selectedFilter = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<LandlordProvider>().loadMyRooms(token);
  }

  List<RoomModel> _applyFilter(List<RoomModel> rooms) {
    switch (_selectedFilter) {
      case 'VACANT':
        return rooms.where((r) => r.status.toUpperCase() == 'VACANT').toList();
      case 'OCCUPIED':
        return rooms
            .where((r) => r.status.toUpperCase() == 'OCCUPIED')
            .toList();
      case 'PENDING':
        return rooms
            .where((r) => r.moderationStatus.toUpperCase().contains('PENDING'))
            .toList();
      case 'INACTIVE':
        return rooms
            .where((r) => r.status.toUpperCase() == 'INACTIVE')
            .toList();
      default:
        return rooms;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<LandlordProvider>();
    final filtered = _applyFilter(provider.myRooms);

    final filters = <({String code, String label})>[
      (code: 'ALL', label: lang.t('all_filter')),
      (code: 'VACANT', label: lang.t('vacant_filter')),
      (code: 'OCCUPIED', label: lang.t('occupied_filter')),
      (code: 'PENDING', label: lang.t('pending_filter')),
      (code: 'INACTIVE', label: lang.t('inactive_filter')),
    ];

    return Scaffold(
      backgroundColor: ThemeConfig.background,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    lang.t('my_rooms'),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                ),
                Text(
                  '${provider.myRooms.length} ${lang.t('rooms')}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: ThemeConfig.textMuted,
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: filters
                  .map(
                    (f) {
                      final selected = _selectedFilter == f.code;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(
                            f.label,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : ThemeConfig.textDark,
                            ),
                          ),
                          backgroundColor: selected
                              ? ThemeConfig.primaryEmerald
                              : ThemeConfig.surfaceCard,
                          side: selected
                              ? BorderSide.none
                              : const BorderSide(color: ThemeConfig.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onPressed: () =>
                              setState(() => _selectedFilter = f.code),
                        ),
                      );
                    },
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: provider.isLoading && provider.myRooms.isEmpty
                ? LoadingWidget(message: lang.t('loading'))
                : provider.error != null && provider.myRooms.isEmpty
                    ? ErrorStateWidget(
                        title: lang.t('unable_to_load_rooms'),
                        message: provider.error!,
                        retryLabel: lang.t('retry'),
                        onRetry: _refresh,
                      )
                    : filtered.isEmpty
                        ? EmptyStateWidget(
                            icon: Icons.meeting_room_outlined,
                            title: lang.t('no_landlord_rooms'),
                            message: lang.t('no_landlord_rooms_desc'),
                          )
                        : RefreshIndicator(
                            color: ThemeConfig.primaryEmerald,
                            onRefresh: _refresh,
                            child: ListView.builder(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 80),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                final room = filtered[index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Card(
                                    clipBehavior: Clip.antiAlias,
                                    child: InkWell(
                                      onTap: () =>
                                          Navigator.of(context).pushNamed(
                                        RouteConfig.landlordRoomDetails,
                                        arguments: room,
                                      ),
                                      child: Padding(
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
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                                Text(
                                                  '${MoneyUtils.formatUsdCompact(room.monthlyRent)}${lang.t('per_mo_short')}',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    color: ThemeConfig
                                                        .primaryEmerald,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${room.district} • ${room.city}',
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                color: ThemeConfig.textMuted,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: [
                                                StatusBadge(
                                                  status: room.moderationStatus,
                                                ),
                                                const SizedBox(width: 8),
                                                StatusBadge(
                                                  status: room.status,
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: ThemeConfig.primaryEmerald,
        foregroundColor: Colors.white,
        onPressed: () async {
          await Navigator.of(context).pushNamed(RouteConfig.postRoom);
          _refresh();
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(lang.t('post_room')),
      ),
    );
  }
}
