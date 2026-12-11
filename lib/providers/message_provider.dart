import 'package:flutter/foundation.dart';

import '../models/message_model.dart';
import '../services/api_service.dart';
import '../services/message_service.dart';

/// Manages inbox conversations and per-room chat threads with 404 local fallback.
class MessageProvider extends ChangeNotifier {
  final MessageService _messageService;

  MessageProvider({required this._messageService});

  List<ConversationSummary> _conversations = [];
  final Map<int, List<MessageModel>> _roomThreads = {};
  bool _isLoading = false;
  bool _isFallback = false;
  String? _error;

  List<ConversationSummary> get conversations => _conversations;
  bool get isLoading => _isLoading;
  bool get isFallback => _isFallback;
  String? get error => _error;

  List<MessageModel> messagesForRoom(int roomId) =>
      _roomThreads[roomId] ?? const [];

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
    int? currentUserId,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final res = await _messageService.fetchRoomMessages(
        token: token,
        roomId: roomId,
        currentUserId: currentUserId,
      );
      _isFallback = res.isFallback;
      if (!res.isFallback) {
        _roomThreads[roomId] = res.items;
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
      content: trimmed,
      currentUserId: currentUserId,
    );
    _isFallback = res.isFallback;

    final sent = res.message ??
        MessageModel(
          messageId: DateTime.now().millisecondsSinceEpoch,
          roomId: roomId,
          senderId: currentUserId,
          senderName: currentUserName,
          content: trimmed,
          createdAt: DateTime.now(),
          isMine: true,
        );

    final existing = _roomThreads[roomId] ?? const [];
    _roomThreads[roomId] = [...existing, sent];

    final idx = _conversations.indexWhere((c) => c.roomId == roomId);
    final updatedConv = ConversationSummary(
      roomId: roomId,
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
