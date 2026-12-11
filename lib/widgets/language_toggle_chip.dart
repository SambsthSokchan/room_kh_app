import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config/theme_config.dart';
import '../providers/language_provider.dart';
import '../utils/constants.dart';

/// Compact `EN | KH` pill toggle for switching English and Khmer anywhere.
class LanguageToggleChip extends StatelessWidget {
  const LanguageToggleChip({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    return Container(
      decoration: BoxDecoration(
        color: ThemeConfig.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ThemeConfig.border),
      ),
      padding: const EdgeInsets.all(2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SegmentItem(
            label: 'EN',
            selected: !lang.isKhmer,
            onTap: () => lang.setLanguage(AppConstants.englishCode),
          ),
          _SegmentItem(
            label: 'KH',
            selected: lang.isKhmer,
            onTap: () => lang.setLanguage(AppConstants.khmerCode),
          ),
        ],
      ),
    );
  }
}

class _SegmentItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SegmentItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? ThemeConfig.primaryEmerald : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : ThemeConfig.textMuted,
          ),
        ),
      ),
    );
  }
}
