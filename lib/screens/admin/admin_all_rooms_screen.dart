import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/room_card.dart';
import '../../widgets/status_badge.dart';

/// Platform-wide rooms directory matching the Stitch `All Rooms` layout.
class AdminAllRoomsScreen extends StatefulWidget {
  const AdminAllRoomsScreen({super.key});

  @override
  State<AdminAllRoomsScreen> createState() => _AdminAllRoomsScreenState();
}

class _AdminAllRoomsScreenState extends State<AdminAllRoomsScreen> {
  final _searchCtrl = TextEditingController();
  String _filter = 'ALL';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<AdminProvider>().loadOversight(token);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<AdminProvider>();
    final q = _searchCtrl.text.trim().toLowerCase();

    final filtered = provider.allRooms.where((r) {
      final matchesQuery = q.isEmpty ||
          r.title.toLowerCase().contains(q) ||
          r.district.toLowerCase().contains(q) ||
          r.landlordBusinessName.toLowerCase().contains(q);
      if (!matchesQuery) return false;
      switch (_filter) {
        case 'APPROVED':
          return r.moderationStatus.toUpperCase() == 'APPROVED';
        case 'PENDING':
          return r.moderationStatus.toUpperCase().contains('PENDING');
        case 'VACANT':
          return r.status.toUpperCase() == 'VACANT';
        default:
          return true;
      }
    }).toList();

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
                      lang.t('all_rooms_directory'),
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: ThemeConfig.textDark,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: ThemeConfig.emeraldSoft,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${provider.allRooms.length}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: ThemeConfig.primaryEmerald,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const LanguageToggleChip(),
                ],
              ),
            ),
            const Divider(height: 1, color: ThemeConfig.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: lang.t('search_bar_hint'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  ('ALL', lang.t('all_filter')),
                  ('APPROVED', lang.t('approved_label')),
                  ('PENDING', lang.t('pending_filter')),
                  ('VACANT', lang.t('vacant_filter')),
                ].map((item) {
                  final selected = _filter == item.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : ThemeConfig.textDark,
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
                      onPressed: () => setState(() => _filter = item.$1),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: provider.isLoading && provider.allRooms.isEmpty
                  ? LoadingWidget(message: lang.t('loading'))
                  : filtered.isEmpty
                      ? EmptyStateWidget(
                          icon: Icons.apartment_outlined,
                          title: lang.t('all_rooms_directory'),
                          message: provider.error ?? lang.t('no_rooms_desc'),
                        )
                      : RefreshIndicator(
                          color: ThemeConfig.primaryEmerald,
                          onRefresh: _refresh,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final r = filtered[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Card(
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () =>
                                        Navigator.of(context).pushNamed(
                                      RouteConfig.roomDetails,
                                      arguments: r,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            child: SizedBox(
                                              width: 72,
                                              height: 72,
                                              child: RoomThumbnail(
                                                photoUrl: r.primaryPhotoUrl,
                                                iconSize: 28,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        r.title,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontSize: 15,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: ThemeConfig
                                                              .textDark,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      '${MoneyUtils.formatUsdCompact(r.monthlyRent)}${lang.t('per_mo_short')}',
                                                      style: const TextStyle(
                                                        fontSize: 13.5,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        color: ThemeConfig
                                                            .primaryEmerald,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 3),
                                                Text(
                                                  [
                                                    if (r.landlordBusinessName
                                                        .isNotEmpty)
                                                      r.landlordBusinessName,
                                                    if (r.district.isNotEmpty)
                                                      r.district,
                                                  ].join(' • '),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color:
                                                        ThemeConfig.textMuted,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Wrap(
                                                  spacing: 6,
                                                  runSpacing: 6,
                                                  children: [
                                                    StatusBadge(
                                                      status:
                                                          r.moderationStatus,
                                                    ),
                                                    StatusBadge(
                                                      status: r.status,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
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
      ),
    );
  }
}
