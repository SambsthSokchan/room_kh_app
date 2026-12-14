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
    final rawRead = json['isRead'] ?? json['read'];
    final readStatus =
        (json['readStatus'] ?? json['status'] ?? '').toString().toUpperCase();
    final isRead = rawRead is bool
        ? rawRead
        : rawRead != null
            ? rawRead.toString().toLowerCase() == 'true' || rawRead == 1
            : (readStatus == 'READ' || json['readAt'] != null);
    final type = (json['type'] ??
            json['notificationType'] ??
            json['category'] ??
            json['eventType'] ??
            'SYSTEM')
        .toString();
    final rawTitle = json['title'] ??
        json['notificationTitle'] ??
        json['subject'] ??
        json['header'];
    final rawMessage = json['message'] ??
        json['notificationMessage'] ??
        json['content'] ??
        json['notificationContent'] ??
        json['body'] ??
        json['notificationBody'] ??
        json['description'] ??
        json['text'] ??
        json['notificationText'] ??
        json['detail'] ??
        json['details'] ??
        json['messageText'] ??
        '';
    return NotificationModel(
      notificationId: rawId is num ? rawId.toInt() : 0,
      title: rawTitle != null && rawTitle.toString().trim().isNotEmpty
          ? rawTitle.toString()
          : 'Notification',
      message: rawMessage.toString(),
      type: type,
      isRead: isRead,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
