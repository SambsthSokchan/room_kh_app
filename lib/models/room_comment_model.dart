/// Comment / Q&A entry from `/api/room-comments`.
class RoomCommentModel {
  final int commentId;
  final int roomId;
  final int userId;
  final String userName;
  final String userRole;
  final String content;
  final int? parentCommentId;
  final DateTime? createdAt;

  const RoomCommentModel({
    required this.commentId,
    required this.roomId,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.content,
    this.parentCommentId,
    this.createdAt,
  });

  factory RoomCommentModel.fromJson(Map<String, dynamic> json) {
    return RoomCommentModel(
      commentId: _parseInt(json['commentId'] ?? json['id']),
      roomId: _parseInt(json['roomId']),
      userId: _parseInt(json['userId']),
      userName: (json['userName'] ?? json['authorName'] ?? 'User') as String,
      userRole: (json['userRole'] ?? 'RENTER') as String,
      content: (json['content'] ?? json['comment'] ?? '') as String,
      parentCommentId: json['parentCommentId'] != null
          ? _parseInt(json['parentCommentId'])
          : null,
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
