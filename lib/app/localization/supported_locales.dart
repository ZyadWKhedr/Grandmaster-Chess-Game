import 'package:flutter/material.dart';

class AppLocaleOption {
  final String code;
  final String nativeName;
  final String flag;
  final bool isRtl;

  const AppLocaleOption({
    required this.code,
    required this.nativeName,
    required this.flag,
    this.isRtl = false,
  });

  Locale get locale => Locale(code);
}

class AppLocales {
  const AppLocales._();

  static const List<AppLocaleOption> all = [
    AppLocaleOption(code: 'en', nativeName: 'English', flag: '🇺🇸'),
    AppLocaleOption(
      code: 'ar',
      nativeName: 'العربية',
      flag: '🇪🇬',
      isRtl: true,
    ),
    AppLocaleOption(code: 'es', nativeName: 'Español', flag: '🇪🇸'),
    AppLocaleOption(code: 'hi', nativeName: 'हिन्दी', flag: '🇮🇳'),
    AppLocaleOption(code: 'ru', nativeName: 'Русский', flag: '🇷🇺'),
    AppLocaleOption(code: 'id', nativeName: 'Bahasa Indonesia', flag: '🇮🇩'),
    AppLocaleOption(code: 'tr', nativeName: 'Türkçe', flag: '🇹🇷'),
    AppLocaleOption(code: 'fr', nativeName: 'Français', flag: '🇫🇷'),
    AppLocaleOption(code: 'de', nativeName: 'Deutsch', flag: '🇩🇪'),
    AppLocaleOption(code: 'pt', nativeName: 'Português', flag: '🇵🇹'),
    AppLocaleOption(code: 'it', nativeName: 'Italiano', flag: '🇮🇹'),
    AppLocaleOption(code: 'ja', nativeName: '日本語', flag: '🇯🇵'),
    AppLocaleOption(code: 'zh', nativeName: '中文', flag: '🇨🇳'),
    AppLocaleOption(code: 'ko', nativeName: '한국어', flag: '🇰🇷'),
  ];

  static AppLocaleOption byCode(String code) {
    return all.firstWhere(
      (l) => l.code == code,
      orElse: () => all.first,
    );
  }
}

final List<Locale> supportedLocales =
    AppLocales.all.map((e) => e.locale).toList();
