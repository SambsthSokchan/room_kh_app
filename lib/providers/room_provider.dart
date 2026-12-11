import 'package:flutter/foundation.dart';

import '../models/room_model.dart';
import '../services/api_service.dart';
import '../services/room_service.dart';

/// Filter parameters for public room search.
class RoomSearchFilter {
  final String keyword;
  final String? city;
  final String? district;
  final String? nearbyUniversity;
  final String? roomType;
  final double? minRent;
  final double? maxRent;
  final String? facility;

  const RoomSearchFilter({
    this.keyword = '',
    this.city,
    this.district,
    this.nearbyUniversity,
    this.roomType,
    this.minRent,
    this.maxRent,
    this.facility,
  });

  bool get hasActiveFilters =>
      keyword.trim().isNotEmpty ||
      (city != null && city!.isNotEmpty) ||
      (district != null && district!.isNotEmpty) ||
      (nearbyUniversity != null && nearbyUniversity!.isNotEmpty) ||
      (roomType != null && roomType!.isNotEmpty) ||
      minRent != null ||
      maxRent != null ||
      (facility != null && facility!.isNotEmpty);

  RoomSearchFilter copyWith({
    String? keyword,
    String? city,
    String? district,
    String? nearbyUniversity,
    String? roomType,
    double? minRent,
    double? maxRent,
    String? facility,
    bool clearCity = false,
    bool clearDistrict = false,
    bool clearUniversity = false,
    bool clearRoomType = false,
    bool clearMinRent = false,
    bool clearMaxRent = false,
    bool clearFacility = false,
  }) {
    return RoomSearchFilter(
      keyword: keyword ?? this.keyword,
      city: clearCity ? null : (city ?? this.city),
      district: clearDistrict ? null : (district ?? this.district),
      nearbyUniversity: clearUniversity
          ? null
          : (nearbyUniversity ?? this.nearbyUniversity),
      roomType: clearRoomType ? null : (roomType ?? this.roomType),
      minRent: clearMinRent ? null : (minRent ?? this.minRent),
      maxRent: clearMaxRent ? null : (maxRent ?? this.maxRent),
      facility: clearFacility ? null : (facility ?? this.facility),
    );
  }
}

/// Manages featured rooms, paginated search results, and active filters.
class RoomProvider extends ChangeNotifier {
  final RoomService _roomService;

  RoomProvider({required this._roomService});

  List<RoomModel> _featuredRooms = [];
  List<RoomModel> _searchResults = [];
  RoomSearchFilter _filter = const RoomSearchFilter();

  bool _isFeaturedLoading = false;
  bool _isSearchLoading = false;
  bool _isLoadingMore = false;
  String? _featuredError;
  String? _searchError;
  int _currentPage = 0;
  bool _hasMore = false;
  String? _lastToken;

  List<RoomModel> get featuredRooms => _featuredRooms;
  List<RoomModel> get searchResults => _searchResults;
  RoomSearchFilter get filter => _filter;
  bool get isFeaturedLoading => _isFeaturedLoading;
  bool get isSearchLoading => _isSearchLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get featuredError => _featuredError;
  String? get searchError => _searchError;
  bool get hasMore => _hasMore;

  Future<void> loadFeaturedRooms({String? token}) async {
    if (token != null) _lastToken = token;
    _isFeaturedLoading = true;
    _featuredError = null;
    notifyListeners();

    try {
      final result = await _roomService.fetchPublicRooms(
        token: token ?? _lastToken,
        page: 0,
        size: 6,
      );
      _featuredRooms = result.rooms;
      _isFeaturedLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _featuredError = e.message;
      _isFeaturedLoading = false;
      notifyListeners();
    } catch (e) {
      _featuredError = 'Unexpected error: $e';
      _isFeaturedLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchRooms({RoomSearchFilter? newFilter, String? token}) async {
    if (token != null) _lastToken = token;
    if (newFilter != null) {
      _filter = newFilter;
    }
    _isSearchLoading = true;
    _searchError = null;
    _currentPage = 0;
    notifyListeners();

    try {
      final result = await _roomService.fetchPublicRooms(
        token: token ?? _lastToken,
        keyword: _filter.keyword,
        city: _filter.city,
        district: _filter.district,
        nearbyUniversity: _filter.nearbyUniversity,
        roomType: _filter.roomType,
        minRent: _filter.minRent,
        maxRent: _filter.maxRent,
        facility: _filter.facility,
        page: 0,
        size: 10,
      );
      _searchResults = result.rooms;
      _currentPage = result.page;
      _hasMore = !result.last;
      _isSearchLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _searchError = e.message;
      _isSearchLoading = false;
      notifyListeners();
    } catch (e) {
      _searchError = 'Unexpected error: $e';
      _isSearchLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreSearchResults({String? token}) async {
    if (_isLoadingMore || !_hasMore) return;
    _isLoadingMore = true;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final result = await _roomService.fetchPublicRooms(
        token: token ?? _lastToken,
        keyword: _filter.keyword,
        city: _filter.city,
        district: _filter.district,
        nearbyUniversity: _filter.nearbyUniversity,
        roomType: _filter.roomType,
        minRent: _filter.minRent,
        maxRent: _filter.maxRent,
        facility: _filter.facility,
        page: nextPage,
        size: 10,
      );
      _searchResults = [..._searchResults, ...result.rooms];
      _currentPage = result.page;
      _hasMore = !result.last;
      _isLoadingMore = false;
      notifyListeners();
    } catch (_) {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void clearFilters() {
    searchRooms(newFilter: const RoomSearchFilter());
  }
}
