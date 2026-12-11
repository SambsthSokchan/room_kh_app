/// In-app notification model matching `/api/notifications/me`.
class NotificationModel {
  final int notificationId;
  final String title;
  final String message;
  final String type;
  final bool isRead;
  final DateTime? createdAt;

  const NotificationModel({
    required this.notificationId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    this.createdAt,
  });

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      notificationId: notificationId,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['notificationId'] ?? json['id'];
    return NotificationModel(
      notificationId: rawId is num ? rawId.toInt() : 0,
      title: (json['title'] ?? 'Notification') as String,
      message: (json['message'] ?? json['body'] ?? '') as String,
      type: (json['type'] ?? 'SYSTEM') as String,
      isRead: (json['isRead'] ?? json['read'] ?? false) as bool,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
