import '../config/api_config.dart';
import '../models/message_model.dart';
import 'api_service.dart';

/// Direct messaging API client with clean 404 fallback support.
class MessageService {
  final ApiService _apiService;

  MessageService({required this._apiService});

  Future<({List<ConversationSummary> items, bool isFallback})>
      fetchConversations(String token) async {
    try {
      final data =
          await _apiService.get(ApiConfig.messageConversations, token: token);
      final list = _unwrapList(data);
      return (
        items: list
            .whereType<Map<String, dynamic>>()
            .map(ConversationSummary.fromJson)
            .toList(),
        isFallback: false,
      );
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        return (items: const <ConversationSummary>[], isFallback: true);
      }
      rethrow;
    }
  }

  Future<({List<MessageModel> items, bool isFallback})> fetchRoomMessages({
    required String token,
    required int roomId,
    int? renterId,
    int? currentUserId,
  }) async {
    try {
      final data = await _apiService.get(
        ApiConfig.roomMessages(roomId),
        token: token,
        queryParameters:
            renterId != null ? {'renterId': '$renterId'} : null,
      );
      final list = _unwrapList(data);
      return (
        items: list
            .whereType<Map<String, dynamic>>()
            .map((m) => MessageModel.fromJson(m, currentUserId: currentUserId))
            .toList(),
        isFallback: false,
      );
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        return (items: const <MessageModel>[], isFallback: true);
      }
      rethrow;
    }
  }

  Future<({MessageModel? message, bool isFallback})> sendMessage({
    required String token,
    required int roomId,
    int? renterId,
    required String content,
    int? currentUserId,
  }) async {
    try {
      final data = await _apiService.post(
        ApiConfig.sendMessage,
        token: token,
        body: {
          'roomId': roomId,
          if (renterId != null) 'renterId': renterId,
          'content': content.trim(),
          'message': content.trim(),
        },
      );
      return (
        message: MessageModel.fromJson(
          (data as Map<String, dynamic>?) ?? const {},
          currentUserId: currentUserId,
        ),
        isFallback: false,
      );
    } on ApiException catch (e) {
      if (e.statusCode == 403 || e.statusCode == 404 || e.statusCode == 405) {
        return (message: null, isFallback: true);
      }
      rethrow;
    }
  }

  List<dynamic> _unwrapList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['content'] is List) {
      return data['content'] as List;
    }
    return const [];
  }
}
