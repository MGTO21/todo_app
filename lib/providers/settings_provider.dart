import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsKeys {
  static const themeMode = 'themeMode';
  static const locale = 'locale';
  static const onboardingSeen = 'onboarding_seen';
}

final settingsBoxProvider = Provider<Box>((ref) => Hive.box('prefs'));

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  () => ThemeModeNotifier(),
);
final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  () => LocaleNotifier(),
);

final onboardingProvider = NotifierProvider<OnboardingNotifier, bool>(
  () => OnboardingNotifier(),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final box = ref.watch(settingsBoxProvider);
    final raw = box.get(SettingsKeys.themeMode) as String?;
    switch (raw) {
      case 'dark':
        return ThemeMode.dark;
      case 'light':
        return ThemeMode.light;
      default:
        return ThemeMode.system;
    }
  }

  void set(ThemeMode mode) {
    ref.read(settingsBoxProvider).put(SettingsKeys.themeMode, mode.name);
    state = mode;
  }

  void toggle() {
    if (state == ThemeMode.light) {
      set(ThemeMode.dark);
    } else {
      set(ThemeMode.light);
    }
  }
}

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    final box = ref.watch(settingsBoxProvider);
    return (box.get(SettingsKeys.onboardingSeen) as bool?) ?? false;
  }

  void complete() {
    ref.read(settingsBoxProvider).put(SettingsKeys.onboardingSeen, true);
    state = true;
  }
}

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    final box = ref.watch(settingsBoxProvider);
    final raw = box.get(SettingsKeys.locale) as String?;
    switch (raw) {
      case 'en':
        return const Locale('en');
      case 'ar':
        return const Locale('ar');
      default:
        return const Locale('ar');
    }
  }

  void set(Locale locale) {
    ref.read(settingsBoxProvider).put(SettingsKeys.locale, locale.languageCode);
    state = locale;
  }

  void toggle() {
    set(state.languageCode == 'ar' ? const Locale('en') : const Locale('ar'));
  }
}
