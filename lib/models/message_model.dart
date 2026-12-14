/// Direct message and conversation summary models for Slice 7.
class MessageModel {
  final int messageId;
  final int roomId;
  final int? renterId;
  final int senderId;
  final String senderName;
  final String content;
  final DateTime createdAt;
  final bool isMine;

  const MessageModel({
    required this.messageId,
    required this.roomId,
    this.renterId,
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
    final rawRenterId = json['renterId'];
    return MessageModel(
      messageId: _asInt(json['messageId'] ?? json['id']),
      roomId: _asInt(json['roomId']),
      renterId: rawRenterId is num
          ? rawRenterId.toInt()
          : int.tryParse('${rawRenterId ?? ''}'),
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
  final int? renterId;
  final String roomTitle;
  final String peerName;
  final String lastMessage;
  final DateTime? updatedAt;
  final int unreadCount;

  const ConversationSummary({
    required this.roomId,
    this.renterId,
    required this.roomTitle,
    required this.peerName,
    required this.lastMessage,
    this.updatedAt,
    this.unreadCount = 0,
  });

  ConversationSummary copyWith({
    String? lastMessage,
    DateTime? updatedAt,
    int? unreadCount,
  }) {
    return ConversationSummary(
      roomId: roomId,
      renterId: renterId,
      roomTitle: roomTitle,
      peerName: peerName,
      lastMessage: lastMessage ?? this.lastMessage,
      updatedAt: updatedAt ?? this.updatedAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }

  factory ConversationSummary.fromJson(Map<String, dynamic> json) {
    final rawRoomId = json['roomId'];
    final rawRenterId = json['renterId'];
    return ConversationSummary(
      roomId: rawRoomId is num ? rawRoomId.toInt() : 0,
      renterId: rawRenterId is num
          ? rawRenterId.toInt()
          : int.tryParse('${rawRenterId ?? ''}'),
      roomTitle: (json['roomTitle'] ?? 'Room Inquiry') as String,
      peerName: (json['peerName'] ?? json['otherUserName'] ?? 'User') as String,
      lastMessage: (json['lastMessage'] ?? '') as String,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
      unreadCount: MessageModel._asInt(json['unreadCount']),
    );
  }
}
