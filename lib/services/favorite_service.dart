import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../config/app_config.dart';
import '../models/room_model.dart';
import 'api_service.dart';

/// Saved/favorite rooms service with local `SharedPreferences` fallback
/// when backend `/api/favorites` endpoints return 404 or 501.
class FavoriteService {
  static const String _localFavoritesKey = 'roomkh_favorite_room_ids';

  final ApiService _apiService;

  FavoriteService({required this._apiService});

  /// Returns saved favorite room IDs and any full room objects returned by API.
  Future<({Set<int> ids, List<RoomModel> rooms})> fetchFavorites(
    String? token,
  ) async {
    if (token != null && token.isNotEmpty) {
      try {
        final data = await _apiService.get(ApiConfig.favorites, token: token);
        final list = data is List
            ? data
            : (data is Map<String, dynamic> && data['content'] is List
                ? data['content'] as List
                : const []);
        final rooms = <RoomModel>[];
        final ids = <int>{};
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            final room = RoomModel.fromJson(item);
            if (room.roomId > 0) {
              rooms.add(room);
              ids.add(room.roomId);
            }
          } else if (item is num) {
            ids.add(item.toInt());
          }
        }
        await _saveLocalIds(ids);
        return (ids: ids, rooms: rooms);
      } on ApiException catch (e) {
        if (e.statusCode != 403 && e.statusCode != 404 && e.statusCode != 501) {
          rethrow;
        }
      }
    }

    final localIds = await _loadLocalIds();
    return (ids: localIds, rooms: const <RoomModel>[]);
  }

  Future<void> addFavorite(int roomId, String? token) async {
    final localIds = await _loadLocalIds();
    localIds.add(roomId);
    await _saveLocalIds(localIds);

    if (token != null && token.isNotEmpty) {
      try {
        await _apiService.post(ApiConfig.favoriteByRoom(roomId), token: token);
      } on ApiException catch (e) {
        if (e.statusCode != 403 && e.statusCode != 404 && e.statusCode != 501) {
          rethrow;
        }
      }
    }
  }

  Future<void> removeFavorite(int roomId, String? token) async {
    final localIds = await _loadLocalIds();
    localIds.remove(roomId);
    await _saveLocalIds(localIds);

    if (token != null && token.isNotEmpty) {
      try {
        await _apiService.delete(
          ApiConfig.favoriteByRoom(roomId),
          token: token,
        );
      } on ApiException catch (e) {
        if (e.statusCode != 403 && e.statusCode != 404 && e.statusCode != 501) {
          rethrow;
        }
      }
    }
  }

  Future<String> _resolveKey(SharedPreferences prefs) async {
    final rawUser = prefs.getString(AppConfig.userStorageKey);
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUser);
        if (decoded is Map<String, dynamic> && decoded['userId'] != null) {
          return '${_localFavoritesKey}_${decoded['userId']}';
        }
      } catch (_) {
        // Ignore malformed cached user JSON.
      }
    }
    return '${_localFavoritesKey}_guest';
  }

  Future<Set<int>> _loadLocalIds() async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _resolveKey(prefs);
    final raw = prefs.getStringList(key) ?? const [];
    return raw.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> _saveLocalIds(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _resolveKey(prefs);
    await prefs.setStringList(
      key,
      ids.map((id) => id.toString()).toList(),
    );
  }
}
