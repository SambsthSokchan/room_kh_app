import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../config/theme_config.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/money_utils.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/language_toggle_chip.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/status_badge.dart';

/// Platform-wide rooms directory with graceful 404 fallback.
class AdminAllRoomsScreen extends StatefulWidget {
  const AdminAllRoomsScreen({super.key});

  @override
  State<AdminAllRoomsScreen> createState() => _AdminAllRoomsScreenState();
}

class _AdminAllRoomsScreenState extends State<AdminAllRoomsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final token = context.read<AuthProvider>().token;
    if (token == null || token.isEmpty) return;
    await context.read<AdminProvider>().loadOversight(token);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final provider = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(lang.t('all_rooms_directory')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: provider.isLoading && provider.allRooms.isEmpty
          ? LoadingWidget(message: lang.t('loading'))
          : provider.allRooms.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.apartment_outlined,
                  title: lang.t('all_rooms_directory'),
                  message: lang.t('oversight_404_note'),
                )
              : RefreshIndicator(
                  color: ThemeConfig.primaryEmerald,
                  onRefresh: _refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.allRooms.length,
                    itemBuilder: (context, index) {
                      final r = provider.allRooms[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            title: Text(
                              r.title,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(
                              '${r.district} • ${MoneyUtils.formatUsdCompact(r.monthlyRent)}${lang.t('per_mo_short')}',
                            ),
                            trailing: StatusBadge(status: r.moderationStatus),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
