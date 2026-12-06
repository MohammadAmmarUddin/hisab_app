import 'package:material_ui/material_ui.dart';

import '../../data/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController._(this._repository, this._themeMode, this._locale);

  static const _themeKey = 'theme_mode';
  static const _languageKey = 'language';

  final SettingsRepository _repository;
  ThemeMode _themeMode;
  Locale? _locale;

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  static Future<SettingsController> load(SettingsRepository repository) async {
    final values = await repository.readAll();
    final themeMode = switch (values[_themeKey]) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final language = values[_languageKey];
    final locale = switch (language) {
      'en' => const Locale('en'),
      'bn' => const Locale('bn'),
      _ => null,
    };
    return SettingsController._(repository, themeMode, locale);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) return;
    await _repository.write(_themeKey, switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    });
    _themeMode = mode;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale?.languageCode == locale.languageCode) return;
    await _repository.write(_languageKey, locale.languageCode);
    _locale = locale;
    notifyListeners();
  }
}
