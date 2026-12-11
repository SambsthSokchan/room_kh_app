import 'package:material_ui/material_ui.dart';

import '../config/theme_config.dart';

/// Semantic status pill badge matching RoomKH Stitch tokens.
class StatusBadge extends StatelessWidget {
  final String status;
  final String? labelOverride;

  const StatusBadge({
    super.key,
    required this.status,
    this.labelOverride,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toUpperCase();
    final _BadgePalette palette = _paletteFor(normalized);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        labelOverride ?? normalized,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: palette.foreground,
        ),
      ),
    );
  }

  _BadgePalette _paletteFor(String status) {
    if (_emeraldStatuses.contains(status)) {
      return const _BadgePalette(
        background: ThemeConfig.emeraldSoft,
        foreground: ThemeConfig.primaryEmerald,
      );
    }
    if (_amberStatuses.contains(status)) {
      return const _BadgePalette(
        background: ThemeConfig.warningContainer,
        foreground: ThemeConfig.warningAmber,
      );
    }
    if (_redStatuses.contains(status)) {
      return const _BadgePalette(
        background: ThemeConfig.errorContainer,
        foreground: ThemeConfig.errorRed,
      );
    }
    return const _BadgePalette(
      background: ThemeConfig.surfaceContainer,
      foreground: ThemeConfig.textMuted,
    );
  }

  static const Set<String> _emeraldStatuses = {
    'APPROVED',
    'VACANT',
    'ACTIVE',
    'PAID',
    'RESOLVED',
    'VERIFIED',
  };

  static const Set<String> _amberStatuses = {
    'PENDING',
    'UNPAID',
    'EXPIRING',
    'EXPIRING_SOON',
    'PENDING_MODERATION',
    'IN_REVIEW',
  };

  static const Set<String> _redStatuses = {
    'REJECTED',
    'OVERDUE',
    'BLOCKED',
    'SUSPENDED',
    'CANCELLED',
    'ENDED',
  };
}

class _BadgePalette {
  final Color background;
  final Color foreground;

  const _BadgePalette({
    required this.background,
    required this.foreground,
  });
}
