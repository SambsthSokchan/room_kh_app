/// Direct message and conversation summary models for Slice 7.
class MessageModel {
  final int messageId;
  final int roomId;
  final int senderId;
  final String senderName;
  final String content;
  final DateTime createdAt;
  final bool isMine;

  const MessageModel({
    required this.messageId,
    required this.roomId,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.createdAt,
    this.isMine = false,
  });

  factory MessageModel.fromJson(
    Map<String, dynamic> json, {
    int? currentUserId,
  }) {
    final senderId = _asInt(json['senderId']);
    return MessageModel(
      messageId: _asInt(json['messageId'] ?? json['id']),
      roomId: _asInt(json['roomId']),
      senderId: senderId,
      senderName: (json['senderName'] ?? 'User') as String,
      content: (json['content'] ?? json['message'] ?? '') as String,
      createdAt: json['createdAt'] != null
          ? (DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now())
          : DateTime.now(),
      isMine: currentUserId != null && senderId == currentUserId,
    );
  }

  static int _asInt(dynamic v, [int fallback = 0]) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? fallback;
    return fallback;
  }
}

/// Conversation thread summary for `MessagesInboxScreen`.
class ConversationSummary {
  final int roomId;
  final String roomTitle;
  final String peerName;
  final String lastMessage;
  final DateTime? updatedAt;

  const ConversationSummary({
    required this.roomId,
    required this.roomTitle,
    required this.peerName,
    required this.lastMessage,
    this.updatedAt,
  });

  factory ConversationSummary.fromJson(Map<String, dynamic> json) {
    final rawRoomId = json['roomId'];
    return ConversationSummary(
      roomId: rawRoomId is num ? rawRoomId.toInt() : 0,
      roomTitle: (json['roomTitle'] ?? 'Room Inquiry') as String,
      peerName: (json['peerName'] ?? json['otherUserName'] ?? 'User') as String,
      lastMessage: (json['lastMessage'] ?? '') as String,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }
}
