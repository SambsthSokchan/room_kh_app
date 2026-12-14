import 'package:flutter/foundation.dart';

import '../models/message_model.dart';
import '../services/api_service.dart';
import '../services/message_service.dart';

/// Manages inbox conversations and per-room chat threads with 404 local fallback.
class MessageProvider extends ChangeNotifier {
  final MessageService _messageService;

  MessageProvider({required this._messageService});

  List<ConversationSummary> _conversations = [];
  final Map<String, List<MessageModel>> _roomThreads = {};
  bool _isLoading = false;
  bool _isFallback = false;
  String? _error;

  List<ConversationSummary> get conversations => _conversations;
  int get totalUnreadCount =>
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);
  bool get isLoading => _isLoading;
  bool get isFallback => _isFallback;
  String? get error => _error;

  String _threadKey(int roomId, int? renterId) => '${roomId}_${renterId ?? 0}';

  List<MessageModel> messagesForRoom(int roomId, {int? renterId}) =>
      _roomThreads[_threadKey(roomId, renterId)] ?? const [];

  Future<void> loadConversations(String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _messageService.fetchConversations(token);
      _isFallback = res.isFallback;
      if (!res.isFallback) {
        _conversations = res.items;
      }
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Unexpected error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRoomMessages({
    required String token,
    required int roomId,
    int? renterId,
    int? currentUserId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _messageService.fetchRoomMessages(
        token: token,
        roomId: roomId,
        renterId: renterId,
        currentUserId: currentUserId,
      );
      _isFallback = res.isFallback;
      if (!res.isFallback) {
        _roomThreads[_threadKey(roomId, renterId)] = res.items;
        _conversations = _conversations.map((c) {
          if (c.roomId == roomId &&
              (renterId == null || c.renterId == renterId) &&
              c.unreadCount > 0) {
            return c.copyWith(unreadCount: 0);
          }
          return c;
        }).toList();
      }
      _isLoading = false;
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Unexpected error: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> sendMessage({
    required String token,
    required int roomId,
    int? renterId,
    required String roomTitle,
    required String peerName,
    required String content,
    required int currentUserId,
    required String currentUserName,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;

    final res = await _messageService.sendMessage(
      token: token,
      roomId: roomId,
      renterId: renterId,
      content: trimmed,
      currentUserId: currentUserId,
    );
    _isFallback = res.isFallback;

    final sent = res.message ??
        MessageModel(
          messageId: DateTime.now().millisecondsSinceEpoch,
          roomId: roomId,
          renterId: renterId,
          senderId: currentUserId,
          senderName: currentUserName,
          content: trimmed,
          createdAt: DateTime.now(),
          isMine: true,
        );

    final key = _threadKey(roomId, renterId);
    final existing = _roomThreads[key] ?? const [];
    _roomThreads[key] = [...existing, sent];

    final idx = _conversations.indexWhere(
      (c) => c.roomId == roomId && c.renterId == renterId,
    );
    final updatedConv = ConversationSummary(
      roomId: roomId,
      renterId: renterId,
      roomTitle: roomTitle,
      peerName: peerName,
      lastMessage: trimmed,
      updatedAt: DateTime.now(),
    );
    if (idx >= 0) {
      _conversations = List.of(_conversations)..[idx] = updatedConv;
    } else {
      _conversations = [updatedConv, ..._conversations];
    }
    notifyListeners();
  }
}
