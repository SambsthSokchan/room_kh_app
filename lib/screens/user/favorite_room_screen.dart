import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/route_config.dart';
import '../../config/theme_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/language_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/room_card.dart';

/// Saved / Favorite Rooms list with instant unfavorite and detail navigation.
class FavoriteRoomScreen extends StatefulWidget {
  const FavoriteRoomScreen({super.key});

  @override
  State<FavoriteRoomScreen> createState() => _FavoriteRoomScreenState();
}

class _FavoriteRoomScreenState extends State<FavoriteRoomScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final token = context.read<AuthProvider>().token;
      context.read<FavoriteProvider>().loadFavorites(token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final auth = context.watch<AuthProvider>();
    final favProvider = context.watch<FavoriteProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('saved_rooms')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: favProvider.isLoading
          ? LoadingWidget(message: lang.t('loading'))
          : favProvider.favoriteRooms.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.favorite_border_rounded,
                  title: lang.t('no_saved_rooms'),
                  message: lang.t('no_saved_rooms_desc'),
                )
              : RefreshIndicator(
                  color: ThemeConfig.primaryEmerald,
                  onRefresh: () => favProvider.loadFavorites(auth.token),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: favProvider.favoriteRooms.length,
                    itemBuilder: (context, index) {
                      final room = favProvider.favoriteRooms[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: RoomCard(
                          room: room,
                          isFavorite: favProvider.isFavorite(room.roomId),
                          onTap: () => Navigator.of(context).pushNamed(
                            RouteConfig.roomDetails,
                            arguments: room,
                          ),
                          onToggleFavorite: () =>
                              favProvider.toggleFavorite(room, auth.token),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
