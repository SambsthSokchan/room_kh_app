import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../models/notification_model.dart';
import 'api_service.dart';

/// In-app notifications API client (`/api/notifications`).
class NotificationService {
  final ApiService _apiService;

  NotificationService({required this._apiService});

  Future<List<NotificationModel>> fetchMyNotifications(String token) async {
    final data =
        await _apiService.get(ApiConfig.myNotifications, token: token);
    final list = data is List
        ? data
        : (data is Map<String, dynamic> && data['content'] is List
            ? data['content'] as List
            : const []);
    final items = list
        .whereType<Map<String, dynamic>>()
        .toList();
    if (kDebugMode && items.isNotEmpty) {
      debugPrint('Notification sample JSON: ${items.first}');
    }
    return items.map(NotificationModel.fromJson).toList();
  }

  Future<int> fetchUnreadCount(String token) async {
    final data = await _apiService.get(
      ApiConfig.unreadNotificationCount,
      token: token,
    );
    if (data is num) return data.toInt();
    if (data is Map<String, dynamic>) {
      final raw = data['unreadCount'] ?? data['count'] ?? 0;
      if (raw is num) return raw.toInt();
    }
    return 0;
  }

  Future<void> markAsRead(String token, int notificationId) async {
    await _apiService.patch(
      ApiConfig.markNotificationRead(notificationId),
      token: token,
    );
  }
}
