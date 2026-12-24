import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';
import 'access.dart';

/// Language, appearance and accessibility, kept on the phone between visits.
///
/// The app speaks two languages: English and Arabic.
class AppSettings extends ChangeNotifier with WidgetsBindingObserver {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const languages = ['en', 'ar'];
  static const _languageKey = 'language';
  static const _modeKey = 'appearance';
  static const _textKey = 'text_size';
  static const _voiceKey = 'voice_speed';
  static const _accessKey = 'accessibility';

  String _language = 'en';
  ThemeMode _mode = ThemeMode.light;
  Access _access = const Access();

  String get language => _language;
  bool get isArabic => _language == 'ar';
  ThemeMode get mode => _mode;
  Access get access => _access;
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
      const start = Access();
      _access = Access(
        textSize: (store.getInt(_textKey) ?? start.textSize).clamp(0, 3),
        voiceSpeed: (store.getInt(_voiceKey) ?? start.voiceSpeed).clamp(0, 2),
        on: store.getStringList(_accessKey)?.toSet() ?? start.on,
      );
    } catch (_) {
      // Without storage the app still opens, in English and light.
    }
    _apply();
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

  Future<void> setAccess(Access access) async {
    _access = access;
    _apply();
    notifyListeners();
    try {
      final store = await SharedPreferences.getInstance();
      await store.setInt(_textKey, access.textSize);
      await store.setInt(_voiceKey, access.voiceSpeed);
      await store.setStringList(_accessKey, access.on.toList());
    } catch (_) {
      // The choices still apply until the app closes.
    }
  }

  /// Puts everything back to the start. Used by tests.
  @visibleForTesting
  void reset({
    String language = 'en',
    ThemeMode mode = ThemeMode.light,
    Access access = const Access(),
  }) {
    _language = language;
    _mode = mode;
    _access = access;
    _apply();
  }

  @override
  void didChangePlatformBrightness() {
    if (_mode != ThemeMode.system) return;
    AppColor.dark = isDark;
    notifyListeners();
  }

  void _apply() {
    AppColor.dark = isDark;
    AppColor.strong = _access.has(Access.highContrast);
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
