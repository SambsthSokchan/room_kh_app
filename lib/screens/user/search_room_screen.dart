import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/room_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/room_card.dart';

/// Public room search screen matching the Stitch `Search Room` layout.
class SearchRoomScreen extends StatefulWidget {
  const SearchRoomScreen({super.key});

  @override
  State<SearchRoomScreen> createState() => _SearchRoomScreenState();
}

class _SearchRoomScreenState extends State<SearchRoomScreen> {
  final _keywordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final roomProvider = context.read<RoomProvider>();
      final token = context.read<AuthProvider>().token;
      _keywordController.text = roomProvider.filter.keyword;
      if (roomProvider.searchResults.isEmpty && !roomProvider.isSearchLoading) {
        roomProvider.searchRooms(token: token);
      }
    });
  }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  void _runKeywordSearch() {
    final provider = context.read<RoomProvider>();
    final token = context.read<AuthProvider>().token;
    provider.searchRooms(
      newFilter: provider.filter.copyWith(keyword: _keywordController.text),
      token: token,
    );
  }

  Future<void> _openFilterSheet() async {
    final provider = context.read<RoomProvider>();
    final lang = context.read<LanguageProvider>();
    final token = context.read<AuthProvider>().token;
    final current = provider.filter;

    final cityCtrl = TextEditingController(text: current.city ?? '');
    final districtCtrl = TextEditingController(text: current.district ?? '');
    final uniCtrl = TextEditingController(text: current.nearbyUniversity ?? '');
    final minCtrl = TextEditingController(
      text: current.minRent != null ? current.minRent!.toStringAsFixed(0) : '',
    );
    final maxCtrl = TextEditingController(
      text: current.maxRent != null ? current.maxRent!.toStringAsFixed(0) : '',
    );
    final facilityCtrl = TextEditingController(text: current.facility ?? '');
    String selectedType = current.roomType ?? '';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: ThemeConfig.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            lang.t('filters'),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            _keywordController.clear();
                            provider.clearFilters();
                          },
                          child: Text(lang.t('clear_filters')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cityCtrl,
                      decoration: InputDecoration(labelText: lang.t('city')),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: districtCtrl,
                      decoration:
                          InputDecoration(labelText: lang.t('district')),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: uniCtrl,
                      decoration: InputDecoration(
                        labelText: lang.t('nearby_university'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      decoration:
                          InputDecoration(labelText: lang.t('room_type')),
                      items: [
                        DropdownMenuItem(
                          value: '',
                          child: Text(lang.t('all_types')),
                        ),
                        const DropdownMenuItem(
                          value: 'SINGLE',
                          child: Text('SINGLE'),
                        ),
                        const DropdownMenuItem(
                          value: 'SHARED',
                          child: Text('SHARED'),
                        ),
                        const DropdownMenuItem(
                          value: 'STUDIO',
                          child: Text('STUDIO'),
                        ),
                        const DropdownMenuItem(
                          value: 'APARTMENT',
                          child: Text('APARTMENT'),
                        ),
                      ],
                      onChanged: (v) =>
                          setSheetState(() => selectedType = v ?? ''),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: minCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                InputDecoration(labelText: lang.t('min_rent')),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: maxCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                InputDecoration(labelText: lang.t('max_rent')),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: facilityCtrl,
                      decoration:
                          InputDecoration(labelText: lang.t('facility')),
                    ),
                    const SizedBox(height: 18),
                    CustomButton(
                      label: lang.t('apply_filters'),
                      onPressed: () {
                        Navigator.of(sheetCtx).pop();
                        provider.searchRooms(
                          token: token,
                          newFilter: RoomSearchFilter(
                            keyword: _keywordController.text,
                            city: cityCtrl.text.trim(),
                            district: districtCtrl.text.trim(),
                            nearbyUniversity: uniCtrl.text.trim(),
                            roomType:
                                selectedType.isEmpty ? null : selectedType,
                            minRent: double.tryParse(minCtrl.text.trim()),
                            maxRent: double.tryParse(maxCtrl.text.trim()),
                            facility: facilityCtrl.text.trim(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final roomProvider = context.watch<RoomProvider>();
    final favProvider = context.watch<FavoriteProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _keywordController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _runKeywordSearch(),
                  decoration: InputDecoration(
                    hintText: lang.t('search_bar_hint'),
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _keywordController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _keywordController.clear();
                              _runKeywordSearch();
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: roomProvider.filter.hasActiveFilters
                    ? ThemeConfig.primaryEmerald
                    : ThemeConfig.surfaceCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: roomProvider.filter.hasActiveFilters
                        ? ThemeConfig.primaryEmerald
                        : ThemeConfig.border,
                  ),
                ),
                child: IconButton(
                  onPressed: _openFilterSheet,
                  icon: Icon(
                    Icons.tune_rounded,
                    color: roomProvider.filter.hasActiveFilters
                        ? Colors.white
                        : ThemeConfig.textDark,
                  ),
                ),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              _SearchPillChip(
                label: lang.t('filter_available_only'),
                selected: !roomProvider.filter.hasActiveFilters,
                onTap: () {
                  _keywordController.clear();
                  roomProvider.clearFilters();
                },
              ),
              const SizedBox(width: 8),
              _SearchPillChip(
                label: lang.t('filter_budget_range'),
                selected: roomProvider.filter.minRent == 60 &&
                    roomProvider.filter.maxRent == 150,
                onTap: () => roomProvider.searchRooms(
                  token: auth.token,
                  newFilter: roomProvider.filter.copyWith(
                    minRent: 60,
                    maxRent: 150,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _SearchPillChip(
                label: lang.t('quick_filter_ac'),
                selected: roomProvider.filter.facility == 'AC',
                onTap: () => roomProvider.searchRooms(
                  token: auth.token,
                  newFilter: roomProvider.filter.copyWith(facility: 'AC'),
                ),
              ),
              const SizedBox(width: 8),
              _SearchPillChip(
                label: lang.t('filter_parking'),
                selected: roomProvider.filter.facility == 'Parking',
                onTap: () => roomProvider.searchRooms(
                  token: auth.token,
                  newFilter: roomProvider.filter.copyWith(facility: 'Parking'),
                ),
              ),
            ],
          ),
        ),
        if (!roomProvider.isSearchLoading &&
            roomProvider.searchError == null &&
            roomProvider.searchResults.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                Text(
                  '${roomProvider.searchResults.length} ${lang.t('rooms_found_suffix')}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: ThemeConfig.textDark,
                  ),
                ),
                const Spacer(),
                Text(
                  lang.t('sort_best_match'),
                  style: const TextStyle(
                    fontSize: 12,
                    color: ThemeConfig.textMuted,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: _buildResultsBody(roomProvider, favProvider, auth.token, lang),
        ),
      ],
    );
  }

  Widget _buildResultsBody(
    RoomProvider roomProvider,
    FavoriteProvider favProvider,
    String? token,
    LanguageProvider lang,
  ) {
    if (roomProvider.isSearchLoading) {
      return LoadingWidget(message: lang.t('loading'));
    }
    if (roomProvider.searchError != null) {
      return ErrorStateWidget(
        title: lang.t('unable_to_load_rooms'),
        message: roomProvider.searchError!,
        retryLabel: lang.t('retry'),
        onRetry: () => roomProvider.searchRooms(token: token),
      );
    }
    if (roomProvider.searchResults.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off_rounded,
        title: lang.t('no_rooms_found'),
        message: lang.t('no_rooms_desc'),
        action: roomProvider.filter.hasActiveFilters
            ? OutlinedButton(
                onPressed: () {
                  _keywordController.clear();
                  roomProvider.clearFilters();
                },
                child: Text(lang.t('clear_filters')),
              )
            : null,
      );
    }

    return RefreshIndicator(
      color: ThemeConfig.primaryEmerald,
      onRefresh: () => roomProvider.searchRooms(token: token),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        itemCount:
            roomProvider.searchResults.length + (roomProvider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == roomProvider.searchResults.length) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: CustomButton(
                label: lang.t('load_more'),
                outlined: true,
                isLoading: roomProvider.isLoadingMore,
                onPressed: roomProvider.loadMoreSearchResults,
              ),
            );
          }

          final room = roomProvider.searchResults[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: RoomCompactCard(
              room: room,
              isFavorite: favProvider.isFavorite(room.roomId),
              onTap: () => Navigator.of(context).pushNamed(
                RouteConfig.roomDetails,
                arguments: room,
              ),
              onToggleFavorite: () => favProvider.toggleFavorite(room, token),
            ),
          );
        },
      ),
    );
  }
}

class _SearchPillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SearchPillChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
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
