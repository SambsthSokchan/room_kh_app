import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../providers/message_provider.dart';
import '../../utils/date_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';

/// Shared Renter / Landlord direct messages inbox screen.
class MessagesInboxScreen extends StatefulWidget {
  const MessagesInboxScreen({super.key});

  @override
  State<MessagesInboxScreen> createState() => _MessagesInboxScreenState();
}

class _MessagesInboxScreenState extends State<MessagesInboxScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<MessageProvider>().loadConversations(token);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<MessageProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('messages_title')),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: ThemeConfig.warningContainer,
              child: Text(
                lang.t('messaging_404_note'),
                style: const TextStyle(
                  fontSize: 12.5,
                  color: ThemeConfig.warningAmber,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Expanded(
            child: provider.isLoading && provider.conversations.isEmpty
                ? LoadingWidget(message: lang.t('loading'))
                : provider.conversations.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: lang.t('no_messages_yet'),
                        message: lang.t('no_messages_desc'),
                      )
                    : RefreshIndicator(
                        color: ThemeConfig.primaryEmerald,
                        onRefresh: _refresh,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: provider.conversations.length,
                          itemBuilder: (context, index) {
                            final conv = provider.conversations[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: ThemeConfig.emeraldSoft,
                                    child: const Icon(
                                      Icons.person_outline,
                                      color: ThemeConfig.primaryEmerald,
                                    ),
                                  ),
                                  title: Text(
                                    conv.peerName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${conv.roomTitle} • ${conv.lastMessage}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  trailing: Text(
                                    AppDateUtils.formatShortDate(
                                      conv.updatedAt,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: ThemeConfig.textMuted,
                                    ),
                                  ),
                                  onTap: () => Navigator.of(context).pushNamed(
                                    RouteConfig.roomChat,
                                    arguments: RoomChatArgs(
                                      roomId: conv.roomId,
                                      roomTitle: conv.roomTitle,
                                      peerName: conv.peerName,
                                      renterId: conv.renterId,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

/// Navigation arguments for [RoomChatScreen].
class RoomChatArgs {
  final int roomId;
  final String roomTitle;
  final String peerName;
  final double? monthlyRent;
  final int? renterId;

  const RoomChatArgs({
    required this.roomId,
    required this.roomTitle,
    required this.peerName,
    this.monthlyRent,
    this.renterId,
  });
}
