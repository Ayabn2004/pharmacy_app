import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  final bool isDarkMode;
  final String languageCode;

  const AppSettings({
    this.isDarkMode = false,
    this.languageCode = 'en',
  });

  AppSettings copyWith({
    bool? isDarkMode,
    String? languageCode,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  late SharedPreferencesAsync preferences;

  @override
  Future<AppSettings> build() async {
    preferences = SharedPreferencesAsync();

    final isDark =
        await preferences.getBool('dark_mode') ?? false;

    final language =
        await preferences.getString('language') ?? 'en';

    return AppSettings(
      isDarkMode: isDark,
      languageCode: language,
    );
  }

  // Change dark mode
  Future<void> setDarkMode(bool value) async {
    await preferences.setBool('dark_mode', value);

    state = AsyncData(
      state.requireValue.copyWith(isDarkMode: value),
    );
  }

  // Change application language
  Future<void> setLanguage(String value) async {
    await preferences.setString('language', value);

    state = AsyncData(
      state.requireValue.copyWith(languageCode: value),
    );
  }
}

final settingsProvider =
AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);