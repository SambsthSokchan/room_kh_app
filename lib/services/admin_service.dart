import '../config/api_config.dart';
import '../models/landlord_upgrade_request_model.dart';
import '../models/payment_model.dart';
import '../models/room_model.dart';
import '../models/user_model.dart';
import 'api_service.dart';

/// Admin operations API client (Moderation, Upgrades, Users, Broadcasts, Queues).
class AdminService {
  final ApiService _apiService;

  AdminService({required this._apiService});

  Future<List<RoomModel>> fetchPendingRooms(String token) async {
    final data =
        await _apiService.get(ApiConfig.adminPendingRooms, token: token);
    return _unwrapList(data)
        .whereType<Map<String, dynamic>>()
        .map(RoomModel.fromJson)
        .toList();
  }

  Future<void> moderateRoom({
    required String token,
    required int roomId,
    required bool approved,
    String? note,
  }) async {
    await _apiService.post(
      ApiConfig.moderateRoom(roomId),
      token: token,
      body: {
        'decision': approved ? 'APPROVED' : 'REJECTED',
        'approved': approved,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        if (!approved && note != null && note.trim().isNotEmpty)
          'rejectionReason': note.trim(),
      },
    );
  }

  Future<List<LandlordUpgradeRequestModel>> fetchPendingUpgrades(
    String token,
  ) async {
    final data = await _apiService.get(
      ApiConfig.pendingLandlordUpgrades,
      token: token,
    );
    return _unwrapList(data)
        .whereType<Map<String, dynamic>>()
        .map(LandlordUpgradeRequestModel.fromJson)
        .toList();
  }

  Future<void> reviewUpgrade({
    required String token,
    required int requestId,
    required bool approved,
    String? note,
  }) async {
    await _apiService.patch(
      ApiConfig.reviewLandlordUpgrade(requestId),
      token: token,
      body: {
        'decision': approved ? 'APPROVED' : 'REJECTED',
        'approved': approved,
        if (note != null && note.trim().isNotEmpty) 'reviewNote': note.trim(),
      },
    );
  }

  Future<List<UserModel>> fetchUsers(String token) async {
    try {
      final data = await _apiService.get(ApiConfig.adminUsers, token: token);
      return _unwrapList(data)
          .whereType<Map<String, dynamic>>()
          .map(UserModel.fromJson)
          .toList();
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        return const [];
      }
      rethrow;
    }
  }

  Future<void> performUserAction({
    required String token,
    required int userId,
    required String action,
    required String note,
  }) async {
    await _apiService.post(
      ApiConfig.adminUserAction(userId),
      token: token,
      body: {
        'action': action,
        'note': note.trim(),
        'reason': note.trim(),
      },
    );
  }

  Future<List<Map<String, dynamic>>> fetchUserAudit(
    String token,
    int userId,
  ) async {
    final data = await _apiService.get(
      ApiConfig.adminUserAudit(userId),
      token: token,
    );
    return _unwrapList(data).whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> fetchBroadcasts(String token) async {
    final data =
        await _apiService.get(ApiConfig.adminBroadcasts, token: token);
    return _unwrapList(data).whereType<Map<String, dynamic>>().toList();
  }

  Future<void> sendBroadcast({
    required String token,
    required String targetAudience,
    required String subject,
    required String body,
  }) async {
    await _apiService.post(
      ApiConfig.adminBroadcasts,
      token: token,
      body: {
        'targetAudience': targetAudience,
        'targetSegment': targetAudience,
        'subject': subject.trim(),
        'title': subject.trim(),
        'message': body.trim(),
        'body': body.trim(),
      },
    );
  }

  Future<List<Map<String, dynamic>>> fetchPendingQueue(
    String token,
    String path,
  ) async {
    try {
      final data = await _apiService.get(path, token: token);
      return _unwrapList(data).whereType<Map<String, dynamic>>().toList();
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        return const [];
      }
      rethrow;
    }
  }

  Future<void> reviewQueueItem({
    required String token,
    required String path,
    required String status,
    required String note,
  }) async {
    await _apiService.patch(
      path,
      token: token,
      body: {
        'status': status,
        if (note.trim().isNotEmpty) 'reviewNote': note.trim(),
      },
    );
  }

  Future<List<RoomModel>> fetchAllRooms(String token) async {
    try {
      final data = await _apiService.get(ApiConfig.adminRooms, token: token);
      return _unwrapList(data)
          .whereType<Map<String, dynamic>>()
          .map(RoomModel.fromJson)
          .toList();
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        final results = await Future.wait([
          fetchPendingRooms(token).catchError((_) => <RoomModel>[]),
          _apiService
              .get(
                ApiConfig.publicRooms,
                token: token,
                queryParameters: {'page': '0', 'size': '50'},
              )
              .then(
                (data) => _unwrapList(data)
                    .whereType<Map<String, dynamic>>()
                    .map(RoomModel.fromJson)
                    .toList(),
              )
              .catchError((_) => <RoomModel>[]),
        ]);
        final byId = <int, RoomModel>{};
        for (final r in [...results[0], ...results[1]]) {
          byId[r.roomId] = r;
        }
        return byId.values.toList();
      }
      rethrow;
    }
  }

  Future<List<PaymentModel>> fetchAllPayments(String token) async {
    try {
      final data =
          await _apiService.get(ApiConfig.adminPayments, token: token);
      return _unwrapList(data)
          .whereType<Map<String, dynamic>>()
          .map(PaymentModel.fromJson)
          .toList();
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        return const [];
      }
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> fetchActivityLogs(String token) async {
    return fetchPendingQueue(token, ApiConfig.adminActivityLogs);
  }

  List<dynamic> _unwrapList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['content'] is List) {
      return data['content'] as List;
    }
    return const [];
  }
}
