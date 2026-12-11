import 'package:material_ui/material_ui.dart';

import '../config/theme_config.dart';

/// Centered emerald loading indicator with optional message.
class LoadingWidget extends StatelessWidget {
  final String? message;

  const LoadingWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            color: ThemeConfig.primaryEmerald,
          ),
          if (message != null && message!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              message!,
              style: const TextStyle(
                fontSize: 13.5,
                color: ThemeConfig.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
