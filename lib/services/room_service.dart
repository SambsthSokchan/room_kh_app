import '../config/api_config.dart';
import '../models/room_model.dart';
import 'api_service.dart';

/// Public room discovery and details API client.
class RoomService {
  final ApiService _apiService;

  RoomService({required this._apiService});

  /// Fetches paginated public rooms from `GET /api/rooms/public`.
  ///
  /// Safely unwraps both Spring Boot `Page<RoomResponseDTO>` (`data['content']`)
  /// and plain `List` responses.
  Future<RoomPageResult> fetchPublicRooms({
    String? token,
    String? keyword,
    String? city,
    String? district,
    String? nearbyUniversity,
    String? roomType,
    double? minRent,
    double? maxRent,
    String? facility,
    int page = 0,
    int size = 10,
  }) async {
    final query = <String, String>{
      'page': '$page',
      'size': '$size',
    };

    if (keyword != null && keyword.trim().isNotEmpty) {
      query['keyword'] = keyword.trim();
    }
    if (city != null && city.trim().isNotEmpty) {
      query['city'] = city.trim();
    }
    if (district != null && district.trim().isNotEmpty) {
      query['district'] = district.trim();
    }
    if (nearbyUniversity != null && nearbyUniversity.trim().isNotEmpty) {
      query['nearbyUniversity'] = nearbyUniversity.trim();
    }
    if (roomType != null && roomType.trim().isNotEmpty) {
      query['roomType'] = roomType.trim();
    }
    if (minRent != null) {
      query['minRent'] = minRent.toStringAsFixed(0);
    }
    if (maxRent != null) {
      query['maxRent'] = maxRent.toStringAsFixed(0);
    }
    if (facility != null && facility.trim().isNotEmpty) {
      query['facility'] = facility.trim();
    }

    final data = await _apiService.get(
      ApiConfig.publicRooms,
      token: token,
      queryParameters: query,
    );

    if (data is List) {
      final rooms = data
          .whereType<Map<String, dynamic>>()
          .map(RoomModel.fromJson)
          .toList();
      return RoomPageResult(
        rooms: rooms,
        page: page,
        totalPages: 1,
        last: true,
      );
    }

    if (data is Map<String, dynamic>) {
      final rawContent = (data['content'] as List?) ?? const [];
      final rooms = rawContent
          .whereType<Map<String, dynamic>>()
          .map(RoomModel.fromJson)
          .toList();
      final totalPages = (data['totalPages'] as num?)?.toInt() ?? 1;
      final currentPage =
          ((data['number'] ?? data['page']) as num?)?.toInt() ?? page;
      final last = (data['last'] as bool?) ?? (currentPage + 1 >= totalPages);

      return RoomPageResult(
        rooms: rooms,
        page: currentPage,
        totalPages: totalPages,
        last: last,
      );
    }

    return const RoomPageResult(
      rooms: [],
      page: 0,
      totalPages: 1,
      last: true,
    );
  }

  /// Fetches full room details from `GET /api/rooms/public/{roomId}`.
  Future<RoomModel> fetchPublicRoomDetails(int roomId, {String? token}) async {
    final data = await _apiService.get(
      ApiConfig.publicRoomDetails(roomId),
      token: token,
    );
    return RoomModel.fromJson(
      (data as Map<String, dynamic>?) ?? const {},
    );
  }
}
