import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../models/room_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/room_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/room_card.dart';

/// Public room search screen matching the Stitch `Search Room` & `Search Filters` UI.
class SearchRoomScreen extends StatefulWidget {
  const SearchRoomScreen({super.key});

  @override
  State<SearchRoomScreen> createState() => _SearchRoomScreenState();
}

class _SearchRoomScreenState extends State<SearchRoomScreen> {
  final _keywordController = TextEditingController();
  String _sortMode = 'best';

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

  int _activeFilterCount(RoomSearchFilter filter) {
    int count = 0;
    if (filter.minRent != null || filter.maxRent != null) count++;
    if (filter.district != null && filter.district!.isNotEmpty) count++;
    if (filter.nearbyUniversity != null && filter.nearbyUniversity!.isNotEmpty) {
      count++;
    }
    if (filter.roomType != null && filter.roomType!.isNotEmpty) count++;
    if (filter.city != null && filter.city!.isNotEmpty) count++;
    if (filter.facility != null && filter.facility!.isNotEmpty) count++;
    return count;
  }

  List<Widget> _buildActiveFilterChips(
    RoomProvider provider,
    String? token,
    LanguageProvider lang,
  ) {
    final f = provider.filter;
    final chips = <Widget>[
      _SearchPillChip(
        label: lang.t('clear_label'),
        selected: false,
        onTap: () {
          _keywordController.clear();
          setState(() => _sortMode = 'best');
          provider.clearFilters();
        },
      ),
    ];

    if (f.minRent != null || f.maxRent != null) {
      final minLabel = f.minRent != null ? '\$${f.minRent!.toStringAsFixed(0)}' : '\$0';
      final maxLabel = f.maxRent != null ? '\$${f.maxRent!.toStringAsFixed(0)}' : '+';
      chips.add(const SizedBox(width: 8));
      chips.add(_SearchPillChip(
        label: '$minLabel - $maxLabel  ×',
        selected: true,
        onTap: () => provider.searchRooms(
          token: token,
          newFilter: f.copyWith(clearMinRent: true, clearMaxRent: true),
        ),
      ));
    }

    if (f.district != null && f.district!.isNotEmpty) {
      chips.add(const SizedBox(width: 8));
      chips.add(_SearchPillChip(
        label: '${f.district}  ×',
        selected: true,
        onTap: () => provider.searchRooms(
          token: token,
          newFilter: f.copyWith(clearDistrict: true),
        ),
      ));
    }

    if (f.nearbyUniversity != null && f.nearbyUniversity!.isNotEmpty) {
      chips.add(const SizedBox(width: 8));
      chips.add(_SearchPillChip(
        label: '${f.nearbyUniversity}  ×',
        selected: true,
        onTap: () => provider.searchRooms(
          token: token,
          newFilter: f.copyWith(clearUniversity: true),
        ),
      ));
    }

    if (f.roomType != null && f.roomType!.isNotEmpty) {
      chips.add(const SizedBox(width: 8));
      chips.add(_SearchPillChip(
        label: '${f.roomType}  ×',
        selected: true,
        onTap: () => provider.searchRooms(
          token: token,
          newFilter: f.copyWith(clearRoomType: true),
        ),
      ));
    }

    return chips;
  }

  List<RoomModel> _sortedResults(List<RoomModel> input) {
    final list = List<RoomModel>.from(input);
    switch (_sortMode) {
      case 'price_low':
        list.sort((a, b) => a.monthlyRent.compareTo(b.monthlyRent));
        break;
      case 'price_high':
        list.sort((a, b) => b.monthlyRent.compareTo(a.monthlyRent));
        break;
      case 'near_uni':
        list.sort((a, b) {
          final aHasUni = a.nearbyUniversity.isNotEmpty ? 0 : 1;
          final bHasUni = b.nearbyUniversity.isNotEmpty ? 0 : 1;
          if (aHasUni != bHasUni) return aHasUni.compareTo(bHasUni);
          return b.averageRating.compareTo(a.averageRating);
        });
        break;
      default:
        break;
    }
    return list;
  }

  Future<void> _openFilterSheet() async {
    final provider = context.read<RoomProvider>();
    final lang = context.read<LanguageProvider>();
    final token = context.read<AuthProvider>().token;
    final current = provider.filter;

    final minCtrl = TextEditingController(
      text: current.minRent != null ? current.minRent!.toStringAsFixed(0) : '',
    );
    final maxCtrl = TextEditingController(
      text: current.maxRent != null ? current.maxRent!.toStringAsFixed(0) : '',
    );
    String selectedSort = _sortMode;
    String selectedDistrict = current.district ?? '';
    String selectedUniversity = current.nearbyUniversity ?? '';
    String selectedType = current.roomType ?? '';

    const districts = [
      'Tuol Kork',
      'Sen Sok',
      'Chamkarmon',
      'Daun Penh',
      '7 Makara',
    ];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: ThemeConfig.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final minVal = minCtrl.text.trim();
            final maxVal = maxCtrl.text.trim();
            final rangeLabel = (minVal.isNotEmpty || maxVal.isNotEmpty)
                ? '\$${minVal.isEmpty ? '0' : minVal} - \$${maxVal.isEmpty ? '500+' : maxVal}'
                : '\$0 - \$500+';

            void resetAll() {
              setSheetState(() {
                selectedSort = 'best';
                selectedDistrict = '';
                selectedUniversity = '';
                selectedType = '';
                minCtrl.clear();
                maxCtrl.clear();
              });
            }

            return SizedBox(
              height: MediaQuery.of(sheetCtx).size.height * 0.9,
              child: Column(
                children: [
                  // Modal header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 16, 8),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang.t('search_filters_title'),
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: ThemeConfig.textDark,
                                ),
                              ),
                              Text(
                                lang.t('search_filters_subtitle'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: ThemeConfig.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: resetAll,
                          child: Text(
                            lang.t('reset_label'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: ThemeConfig.primaryEmerald,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1, color: ThemeConfig.border),

                  // Scrollable filter cards
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Sort By card
                        _FilterSectionCard(
                          icon: Icons.swap_vert_rounded,
                          title: lang.t('sort_by_label'),
                          child: GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                            childAspectRatio: 3.3,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              _FilterOptionPill(
                                label: lang.t('sort_best'),
                                selected: selectedSort == 'best',
                                onTap: () => setSheetState(
                                    () => selectedSort = 'best'),
                              ),
                              _FilterOptionPill(
                                label: lang.t('sort_price_low'),
                                selected: selectedSort == 'price_low',
                                onTap: () => setSheetState(
                                    () => selectedSort = 'price_low'),
                              ),
                              _FilterOptionPill(
                                label: lang.t('sort_price_high'),
                                selected: selectedSort == 'price_high',
                                onTap: () => setSheetState(
                                    () => selectedSort = 'price_high'),
                              ),
                              _FilterOptionPill(
                                label: lang.t('sort_near_uni'),
                                selected: selectedSort == 'near_uni',
                                onTap: () => setSheetState(
                                    () => selectedSort = 'near_uni'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Monthly Price Range card
                        _FilterSectionCard(
                          icon: Icons.payments_outlined,
                          title: lang.t('monthly_price_range'),
                          trailingText: rangeLabel,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: minCtrl,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => setSheetState(() {}),
                                      decoration: InputDecoration(
                                        labelText: lang.t('min_usd'),
                                        hintText: '80',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: maxCtrl,
                                      keyboardType: TextInputType.number,
                                      onChanged: (_) => setSheetState(() {}),
                                      decoration: InputDecoration(
                                        labelText: lang.t('max_usd'),
                                        hintText: '180',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _FilterOptionPill(
                                    label: lang.t('price_under_100'),
                                    selected:
                                        minVal.isEmpty && maxVal == '100',
                                    onTap: () => setSheetState(() {
                                      minCtrl.clear();
                                      maxCtrl.text = '100';
                                    }),
                                  ),
                                  _FilterOptionPill(
                                    label: lang.t('price_100_150'),
                                    selected:
                                        minVal == '100' && maxVal == '150',
                                    onTap: () => setSheetState(() {
                                      minCtrl.text = '100';
                                      maxCtrl.text = '150';
                                    }),
                                  ),
                                  _FilterOptionPill(
                                    label: lang.t('price_150_250'),
                                    selected:
                                        minVal == '150' && maxVal == '250',
                                    onTap: () => setSheetState(() {
                                      minCtrl.text = '150';
                                      maxCtrl.text = '250';
                                    }),
                                  ),
                                  _FilterOptionPill(
                                    label: lang.t('price_over_250'),
                                    selected:
                                        minVal == '250' && maxVal.isEmpty,
                                    onTap: () => setSheetState(() {
                                      minCtrl.text = '250';
                                      maxCtrl.clear();
                                    }),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // District & Area card
                        _FilterSectionCard(
                          icon: Icons.location_on_outlined,
                          title: lang.t('district_area'),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              ...districts.map(
                                (d) => _FilterOptionPill(
                                  label: d,
                                  selected: selectedDistrict == d,
                                  onTap: () => setSheetState(() {
                                    selectedDistrict =
                                        selectedDistrict == d ? '' : d;
                                  }),
                                ),
                              ),
                              _FilterOptionPill(
                                label: lang.t('quick_filter_near_rupp'),
                                selected: selectedUniversity == 'RUPP',
                                onTap: () => setSheetState(() {
                                  selectedUniversity =
                                      selectedUniversity == 'RUPP' ? '' : 'RUPP';
                                }),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Room Type card
                        _FilterSectionCard(
                          icon: Icons.bed_outlined,
                          title: lang.t('room_type'),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _FilterOptionPill(
                                label: lang.t('all_types'),
                                selected: selectedType.isEmpty,
                                onTap: () =>
                                    setSheetState(() => selectedType = ''),
                              ),
                              _FilterOptionPill(
                                label: lang.t('room_type_single'),
                                selected: selectedType == 'SINGLE_ROOM',
                                onTap: () => setSheetState(
                                    () => selectedType = 'SINGLE_ROOM'),
                              ),
                              _FilterOptionPill(
                                label: lang.t('room_type_studio'),
                                selected: selectedType == 'STUDIO',
                                onTap: () =>
                                    setSheetState(() => selectedType = 'STUDIO'),
                              ),
                              _FilterOptionPill(
                                label: lang.t('room_type_shared'),
                                selected: selectedType == 'SHARED_ROOM',
                                onTap: () => setSheetState(
                                    () => selectedType = 'SHARED_ROOM'),
                              ),
                              _FilterOptionPill(
                                label: lang.t('room_type_apartment'),
                                selected: selectedType == 'APARTMENT',
                                onTap: () => setSheetState(
                                    () => selectedType = 'APARTMENT'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom action bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                    decoration: const BoxDecoration(
                      color: ThemeConfig.surfaceCard,
                      border: Border(top: BorderSide(color: ThemeConfig.border)),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 108,
                          child: CustomButton(
                            label: lang.t('clear_label'),
                            outlined: true,
                            onPressed: () {
                              Navigator.of(sheetCtx).pop();
                              _keywordController.clear();
                              setState(() => _sortMode = 'best');
                              provider.clearFilters();
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            label: lang.t('apply_filters'),
                            icon: Icons.check_rounded,
                            onPressed: () {
                              Navigator.of(sheetCtx).pop();
                              setState(() => _sortMode = selectedSort);
                              provider.searchRooms(
                                token: token,
                                newFilter: RoomSearchFilter(
                                  keyword: _keywordController.text,
                                  district: selectedDistrict.isEmpty
                                      ? null
                                      : selectedDistrict,
                                  nearbyUniversity: selectedUniversity.isEmpty
                                      ? null
                                      : selectedUniversity,
                                  roomType: selectedType.isEmpty
                                      ? null
                                      : selectedType,
                                  minRent: double.tryParse(minCtrl.text.trim()),
                                  maxRent: double.tryParse(maxCtrl.text.trim()),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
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
    final sorted = _sortedResults(roomProvider.searchResults);

    return SafeArea(
      bottom: false,
      child: Column(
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
                Badge(
                  isLabelVisible: _activeFilterCount(roomProvider.filter) > 0,
                  backgroundColor: ThemeConfig.warningAmber,
                  label: Text('${_activeFilterCount(roomProvider.filter)}'),
                  child: Material(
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
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: roomProvider.filter.hasActiveFilters
                ? Row(
                    children: _buildActiveFilterChips(
                      roomProvider,
                      auth.token,
                      lang,
                    ),
                  )
                : Row(
                    children: [
                      _SearchPillChip(
                        label: lang.t('sort_price_low'),
                        selected: _sortMode == 'price_low',
                        onTap: () => setState(
                          () => _sortMode =
                              _sortMode == 'price_low' ? 'best' : 'price_low',
                        ),
                      ),
                      const SizedBox(width: 8),
                      _SearchPillChip(
                        label: lang.t('filter_available_only'),
                        selected: !roomProvider.filter.hasActiveFilters &&
                            _sortMode == 'best',
                        onTap: () {
                          _keywordController.clear();
                          setState(() => _sortMode = 'best');
                          roomProvider.clearFilters();
                        },
                      ),
                      const SizedBox(width: 8),
                      _SearchPillChip(
                        label: lang.t('room_type_single'),
                        selected: roomProvider.filter.roomType == 'SINGLE_ROOM',
                        onTap: () => roomProvider.searchRooms(
                          token: auth.token,
                          newFilter: roomProvider.filter.copyWith(
                            roomType:
                                roomProvider.filter.roomType == 'SINGLE_ROOM'
                                    ? null
                                    : 'SINGLE_ROOM',
                            clearRoomType:
                                roomProvider.filter.roomType == 'SINGLE_ROOM',
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
          if (!roomProvider.isSearchLoading &&
              roomProvider.searchError == null &&
              sorted.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  Text(
                    '${sorted.length} ${lang.t('rooms_found_suffix')}',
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
            child: _buildResultsBody(
              roomProvider,
              favProvider,
              auth.token,
              lang,
              sorted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsBody(
    RoomProvider roomProvider,
    FavoriteProvider favProvider,
    String? token,
    LanguageProvider lang,
    List<RoomModel> sorted,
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
    if (sorted.isEmpty) {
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
        itemCount: sorted.length + (roomProvider.hasMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == sorted.length) {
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

          final room = sorted[index];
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

class _FilterSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? trailingText;
  final Widget child;

  const _FilterSectionCard({
    required this.icon,
    required this.title,
    this.trailingText,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: ThemeConfig.primaryEmerald),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.textDark,
                    ),
                  ),
                ),
                if (trailingText != null)
                  Text(
                    trailingText!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: ThemeConfig.primaryEmerald,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _FilterOptionPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterOptionPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color:
              selected ? ThemeConfig.primaryEmerald : ThemeConfig.surfaceCard,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? ThemeConfig.primaryEmerald : ThemeConfig.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : ThemeConfig.textDark,
          ),
        ),
      ),
    );
  }
}
