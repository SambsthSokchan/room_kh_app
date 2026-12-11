import '../config/api_config.dart';
import '../models/room_comment_model.dart';
import '../models/room_rating_model.dart';
import 'api_service.dart';

/// Room star ratings and comments API client.
class ReviewService {
  final ApiService _apiService;

  ReviewService({required this._apiService});

  Future<List<RoomRatingModel>> fetchRatings(int roomId, {String? token}) async {
    final data = await _apiService.get(
      ApiConfig.roomRatings(roomId),
      token: token,
    );
    final list = _unwrapList(data);
    return list
        .whereType<Map<String, dynamic>>()
        .map(RoomRatingModel.fromJson)
        .toList();
  }

  Future<void> submitRating({
    required String token,
    required int roomId,
    required int score,
    required String review,
  }) async {
    await _apiService.post(
      ApiConfig.roomRatingsBase,
      token: token,
      body: {
        'roomId': roomId,
        'ratingValue': score,
        'score': score,
        'rating': score,
        'review': review.trim(),
      },
    );
  }

  Future<void> deleteRating({
    required String token,
    required int ratingId,
  }) async {
    await _apiService.delete(
      ApiConfig.deleteRoomRating(ratingId),
      token: token,
    );
  }

  Future<List<RoomCommentModel>> fetchComments(
    int roomId, {
    String? token,
  }) async {
    final data = await _apiService.get(
      ApiConfig.roomComments(roomId),
      token: token,
    );
    final list = _unwrapList(data);
    return list
        .whereType<Map<String, dynamic>>()
        .map(RoomCommentModel.fromJson)
        .toList();
  }

  Future<void> submitComment({
    required String token,
    required int roomId,
    required String content,
    int? parentCommentId,
  }) async {
    final body = <String, dynamic>{
      'roomId': roomId,
      'content': content.trim(),
      'comment': content.trim(),
    };
    if (parentCommentId != null) {
      body['parentCommentId'] = parentCommentId;
    }
    await _apiService.post(
      ApiConfig.roomCommentsBase,
      token: token,
      body: body,
    );
  }

  Future<void> deleteComment({
    required String token,
    required int commentId,
  }) async {
    await _apiService.delete(
      ApiConfig.deleteRoomComment(commentId),
      token: token,
    );
  }

  List<dynamic> _unwrapList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['content'] is List) {
      return data['content'] as List;
    }
    return const [];
  }
}
