import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';

/// Language and appearance, kept on the phone between visits.
///
/// The app speaks two languages: English and Arabic.
class AppSettings extends ChangeNotifier with WidgetsBindingObserver {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const languages = ['en', 'ar'];
  static const _languageKey = 'language';
  static const _modeKey = 'appearance';

  String _language = 'en';
  ThemeMode _mode = ThemeMode.light;

  String get language => _language;
  bool get isArabic => _language == 'ar';
  ThemeMode get mode => _mode;
  Locale get locale => Locale(_language);

  bool get isDark => switch (_mode) {
        ThemeMode.dark => true,
        ThemeMode.light => false,
        ThemeMode.system =>
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark,
      };

  /// Reads the saved choices. Call it once, before the app starts.
  Future<void> load() async {
    WidgetsBinding.instance.addObserver(this);
    try {
      final store = await SharedPreferences.getInstance();
      final language = store.getString(_languageKey);
      if (languages.contains(language)) _language = language!;
      final mode = store.getString(_modeKey);
      for (final option in ThemeMode.values) {
        if (option.name == mode) _mode = option;
      }
    } catch (_) {
      // Without storage the app still opens, in English and light.
    }
    AppColor.dark = isDark;
  }

  void setLanguage(String language) {
    if (language == _language || !languages.contains(language)) return;
    _language = language;
    _changed(_languageKey, language);
  }

  void setMode(ThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    _changed(_modeKey, mode.name);
  }

  /// Puts everything back to the start. Used by tests.
  @visibleForTesting
  void reset({String language = 'en', ThemeMode mode = ThemeMode.light}) {
    _language = language;
    _mode = mode;
    AppColor.dark = isDark;
  }

  @override
  void didChangePlatformBrightness() {
    if (_mode != ThemeMode.system) return;
    AppColor.dark = isDark;
    notifyListeners();
  }

  void _changed(String key, String value) {
    AppColor.dark = isDark;
    notifyListeners();
    _save(key, value);
  }

  Future<void> _save(String key, String value) async {
    try {
      final store = await SharedPreferences.getInstance();
      await store.setString(key, value);
    } catch (_) {
      // The choice still applies until the app closes.
    }
  }
}
