import 'package:flutter/foundation.dart';

import '../models/room_model.dart';
import '../services/favorite_service.dart';
import '../services/room_service.dart';

/// Manages saved favorite room IDs and resolved [RoomModel] items.
class FavoriteProvider extends ChangeNotifier {
  final FavoriteService _favoriteService;
  final RoomService _roomService;

  FavoriteProvider({
    required this._favoriteService,
    required this._roomService,
  });

  Set<int> _favoriteIds = {};
  List<RoomModel> _favoriteRooms = [];
  bool _isLoading = false;
  String? _error;

  Set<int> get favoriteIds => _favoriteIds;
  List<RoomModel> get favoriteRooms => _favoriteRooms;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isFavorite(int roomId) => _favoriteIds.contains(roomId);

  Future<void> loadFavorites(String? token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _favoriteService.fetchFavorites(token);
      _favoriteIds = result.ids;

      if (result.rooms.isNotEmpty) {
        _favoriteRooms = result.rooms;
      } else if (_favoriteIds.isNotEmpty) {
        final resolved = <RoomModel>[];
        for (final id in _favoriteIds) {
          try {
            resolved.add(
              await _roomService.fetchPublicRoomDetails(id, token: token),
            );
          } catch (_) {
            // Skip room if it is no longer public.
          }
        }
        _favoriteRooms = resolved;
      } else {
        _favoriteRooms = [];
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load saved rooms: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFavorite(RoomModel room, String? token) async {
    final currentlyFavorite = _favoriteIds.contains(room.roomId);
    if (currentlyFavorite) {
      _favoriteIds = {..._favoriteIds}..remove(room.roomId);
      _favoriteRooms =
          _favoriteRooms.where((r) => r.roomId != room.roomId).toList();
      notifyListeners();
      await _favoriteService.removeFavorite(room.roomId, token);
    } else {
      _favoriteIds = {..._favoriteIds, room.roomId};
      if (!_favoriteRooms.any((r) => r.roomId == room.roomId)) {
        _favoriteRooms = [room, ..._favoriteRooms];
      }
      notifyListeners();
      await _favoriteService.addFavorite(room.roomId, token);
    }
  }
}
