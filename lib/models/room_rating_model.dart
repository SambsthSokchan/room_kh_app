/// Star rating & review entry from `/api/room-ratings`.
class RoomRatingModel {
  final int ratingId;
  final int roomId;
  final int userId;
  final String userName;
  final int score;
  final String review;
  final DateTime? createdAt;

  const RoomRatingModel({
    required this.ratingId,
    required this.roomId,
    required this.userId,
    required this.userName,
    required this.score,
    required this.review,
    this.createdAt,
  });

  factory RoomRatingModel.fromJson(Map<String, dynamic> json) {
    final rawScore =
        json['ratingValue'] ?? json['score'] ?? json['rating'] ?? json['stars'] ?? 0;
    return RoomRatingModel(
      ratingId: _parseInt(json['ratingId'] ?? json['id']),
      roomId: _parseInt(json['roomId']),
      userId: _parseInt(json['userId']),
      userName:
          (json['userName'] ?? json['reviewerName'] ?? 'Renter') as String,
      score: _parseInt(rawScore),
      review: (json['review'] ?? json['comment'] ?? '') as String,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
