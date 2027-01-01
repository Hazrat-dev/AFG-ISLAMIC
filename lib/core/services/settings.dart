import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../localization/strings.dart';

final prefsProvider =
    Provider<SharedPreferences>((ref) => throw UnimplementedError());

class Settings {
  const Settings(this.language, this.themeMode);
  final String language;
  final ThemeMode themeMode;
}

class SettingsNotifier extends Notifier<Settings> {
  @override
  Settings build() {
    final p = ref.read(prefsProvider);
    final lang = p.getString('language');
    return Settings(
      strings.containsKey(lang) ? lang! : 'fa',
      ThemeMode.values.asNameMap()[p.getString('theme')] ?? ThemeMode.system,
    );
  }

  void setLanguage(String code) {
    ref.read(prefsProvider).setString('language', code);
    state = Settings(code, state.themeMode);
  }

  void setTheme(ThemeMode mode) {
    ref.read(prefsProvider).setString('theme', mode.name);
    state = Settings(state.language, mode);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);
