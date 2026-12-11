import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/app/localization/supported_locales.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';

class LocaleNotifier extends Notifier<Locale> {
  static const _key = 'app_locale_code';

  @override
  Locale build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final code = prefs.getString(_key) ?? 'en';
    return AppLocales.byCode(code).locale;
  }

  void setLocale(Locale locale) {
    ref.read(sharedPreferencesProvider).setString(_key, locale.languageCode);
    state = locale;
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);
