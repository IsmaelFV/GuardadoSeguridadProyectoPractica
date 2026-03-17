import 'package:shared_preferences/shared_preferences.dart';

import './app_theme_mode.dart';

class ThemePreferencesStore {
  static const String themePreferenceKey = 'taskflowia.theme_preference';

  Future<AppThemePreference> load() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    return appThemePreferenceFromStorage(
      preferences.getString(themePreferenceKey),
    );
  }

  Future<void> save(AppThemePreference preference) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(themePreferenceKey, preference.storageValue);
  }
}
