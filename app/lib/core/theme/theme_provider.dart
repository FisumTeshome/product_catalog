import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferencesState {
  final ThemeMode themeMode;
  final Locale locale;

  const AppPreferencesState({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('en'),
  });

  AppPreferencesState copyWith({ThemeMode? themeMode, Locale? locale}) {
    return AppPreferencesState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }
}

class AppPreferencesNotifier extends Notifier<AppPreferencesState> {
  static const _themeKey = 'bazaar_theme_mode';
  static const _localeKey = 'bazaar_locale';

  @override
  AppPreferencesState build() {
    _hydrate();
    return const AppPreferencesState();
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    final themeStr = prefs.getString(_themeKey);
    final localeStr = prefs.getString(_localeKey);
    final mode = switch (themeStr) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    final locale = localeStr == 'ar' ? const Locale('ar') : const Locale('en');
    state = AppPreferencesState(themeMode: mode, locale: locale);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<void> setLocale(Locale locale) async {
    state = state.copyWith(locale: locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }
}

final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferencesState>(
      AppPreferencesNotifier.new,
    );
