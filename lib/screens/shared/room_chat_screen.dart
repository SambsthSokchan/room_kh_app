import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/message_provider.dart';
import '../../utils/date_utils.dart';
import '../../utils/money_utils.dart';
import '../../widgets/language_toggle_chip.dart';
import 'messages_inbox_screen.dart';

/// Direct chat thread between Renter and Landlord with pinned room context card.
class RoomChatScreen extends StatefulWidget {
  final RoomChatArgs args;

  const RoomChatScreen({super.key, required this.args});

  @override
  State<RoomChatScreen> createState() => _RoomChatScreenState();
}

class _RoomChatScreenState extends State<RoomChatScreen> {
  final _composerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      final token = auth.token;
      if (token != null && token.isNotEmpty) {
        context.read<MessageProvider>().loadRoomMessages(
              token: token,
              roomId: widget.args.roomId,
              currentUserId: auth.user?.userId,
            );
      }
    });
  }

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _composerController.text.trim();
    if (text.isEmpty) return;

    final auth = context.read<AuthProvider>();
    final token = auth.token;
    final user = auth.user;
    if (token == null || user == null) return;

    _composerController.clear();
    await context.read<MessageProvider>().sendMessage(
          token: token,
          roomId: widget.args.roomId,
          roomTitle: widget.args.roomTitle,
          peerName: widget.args.peerName,
          content: text,
          currentUserId: user.userId,
          currentUserName: user.fullName,
        );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<MessageProvider>();
    final messages = provider.messagesForRoom(widget.args.roomId);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.args.peerName),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: Column(
        children: [
          if (provider.isFallback)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              color: ThemeConfig.warningContainer,
              child: Text(
                lang.t('messaging_404_note'),
                style: const TextStyle(
                  fontSize: 12,
                  color: ThemeConfig.warningAmber,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          // Pinned compact room context card
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            child: Card(
              child: ListTile(
                dense: true,
                leading: const Icon(
                  Icons.bedroom_parent_outlined,
                  color: ThemeConfig.primaryEmerald,
                ),
                title: Text(
                  widget.args.roomTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                trailing: widget.args.monthlyRent != null
                    ? Text(
                        '${MoneyUtils.formatUsdCompact(widget.args.monthlyRent!)}${lang.t('per_mo_short')}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ThemeConfig.primaryEmerald,
                        ),
                      )
                    : null,
              ),
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Text(
                      lang.t('type_message_hint'),
                      style: const TextStyle(color: ThemeConfig.textMuted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (_, index) {
                      final m = messages[index];
                      return Align(
                        alignment: m.isMine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 280),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: m.isMine
                                ? ThemeConfig.primaryEmerald
                                : ThemeConfig.surfaceCard,
                            borderRadius: BorderRadius.circular(14),
                            border: m.isMine
                                ? null
                                : Border.all(color: ThemeConfig.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.content,
                                style: TextStyle(
                                  color: m.isMine
                                      ? Colors.white
                                      : ThemeConfig.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppDateUtils.formatDateTime(m.createdAt),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: m.isMine
                                      ? Colors.white70
                                      : ThemeConfig.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              decoration: const BoxDecoration(
                color: ThemeConfig.surfaceCard,
                border: Border(top: BorderSide(color: ThemeConfig.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _composerController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: lang.t('type_message_hint'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    style: IconButton.styleFrom(
                      backgroundColor: ThemeConfig.primaryEmerald,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
