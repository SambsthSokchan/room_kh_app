import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_translations.dart';
import '../utils/constants.dart';

/// Persists and broadcasts instant `EN | KH` language switching.
class LanguageProvider extends ChangeNotifier {
  String _languageCode = AppConstants.englishCode;

  String get languageCode => _languageCode;
  bool get isKhmer => _languageCode == AppConstants.khmerCode;
  String get apiLanguage => isKhmer ? 'KHMER' : 'ENGLISH';

  /// Loads saved language preference from `SharedPreferences`.
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(AppConstants.languageStorageKey);
    if (saved == AppConstants.khmerCode || saved == AppConstants.englishCode) {
      _languageCode = saved!;
      notifyListeners();
    }
  }

  /// Switches between `en` and `km` and persists the choice.
  Future<void> setLanguage(String code) async {
    if (code != AppConstants.englishCode && code != AppConstants.khmerCode) {
      return;
    }
    if (_languageCode == code) return;

    _languageCode = code;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.languageStorageKey, code);
  }

  Future<void> toggleLanguage() => setLanguage(
        isKhmer ? AppConstants.englishCode : AppConstants.khmerCode,
      );

  /// Translates a key into the active language.
  String t(String key) => AppTranslations.of(_languageCode, key);
}
