import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/ai/data/repositories/localized_roast_repository.dart';
import 'package:grandmaster_chess/features/ai/domain/services/roast_selector_service.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/locale_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';

@immutable
class CustomRoast {
  final String text;
  final String languageCode;
  final bool showInAllLanguages;

  const CustomRoast({
    required this.text,
    required this.languageCode,
    this.showInAllLanguages = false,
  });

  Map<String, dynamic> toJson() => {
        'text': text,
        'languageCode': languageCode,
        'showInAllLanguages': showInAllLanguages,
      };

  factory CustomRoast.fromJson(Map<String, dynamic> json) {
    return CustomRoast(
      text: json['text'] as String,
      languageCode: (json['languageCode'] as String?) ?? 'en',
      showInAllLanguages: json['showInAllLanguages'] as bool? ?? false,
    );
  }
}

@immutable
class BotRoastState {
  final bool isEnabled;
  final String languageCode;
  final List<CustomRoast> customRoasts;

  const BotRoastState({
    this.isEnabled = true,
    this.languageCode = 'en',
    this.customRoasts = const [],
  });

  List<String> get activeCustomRoasts => customRoasts
      .where((r) => r.showInAllLanguages || r.languageCode == languageCode)
      .map((r) => r.text)
      .toList();

  BotRoastState copyWith({
    bool? isEnabled,
    String? languageCode,
    List<CustomRoast>? customRoasts,
  }) {
    return BotRoastState(
      isEnabled: isEnabled ?? this.isEnabled,
      languageCode: languageCode ?? this.languageCode,
      customRoasts: customRoasts ?? this.customRoasts,
    );
  }
}

class BotRoastNotifier extends Notifier<BotRoastState> {
  static const _enabledKey = 'bot_roast_enabled';
  static const _customJsonKey = 'bot_custom_roasts_v2';
  final RoastSelectorService _selector = RoastSelectorService();
  String? _activeLang;

  @override
  BotRoastState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final locale = ref.watch(localeProvider);
    final repo = ref.read(localizedRoastRepositoryProvider);
    if (_activeLang != locale.languageCode) {
      _activeLang = locale.languageCode;
      _selector.invalidate();
      repo.invalidateDecks();
    }
    repo.preload(locale.languageCode);

    final raw = prefs.getString(_customJsonKey);
    List<CustomRoast> list = const [];
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        list = decoded
            .map((e) => CustomRoast.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }

    return BotRoastState(
      isEnabled: prefs.getBool(_enabledKey) ?? true,
      languageCode: locale.languageCode,
      customRoasts: list,
    );
  }

  void setEnabled(bool enabled) {
    ref.read(sharedPreferencesProvider).setBool(_enabledKey, enabled);
    state = state.copyWith(isEnabled: enabled);
  }

  void addCustomRoast(String raw, {bool showInAllLanguages = false}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed.length > 80) return;

    final item = CustomRoast(
      text: trimmed,
      languageCode: state.languageCode,
      showInAllLanguages: showInAllLanguages,
    );
    final updated = [...state.customRoasts, item];
    _saveList(updated);
  }

  void removeCustomRoast(int index) {
    if (index < 0 || index >= state.customRoasts.length) return;
    final updated = [...state.customRoasts]..removeAt(index);
    _saveList(updated);
  }

  Future<String?> nextRoast({required RoastMood mood}) async {
    if (!state.isEnabled) return null;
    final repo = ref.read(localizedRoastRepositoryProvider);
    final pool = await repo.getPool(
      languageCode: state.languageCode,
      mood: mood,
      customRoasts: mood == RoastMood.botTrashTalk
          ? state.activeCustomRoasts
          : const [],
    );
    return _selector.pickNext(mood, pool);
  }

  void _saveList(List<CustomRoast> updated) {
    ref.read(sharedPreferencesProvider).setString(
          _customJsonKey,
          jsonEncode(updated.map((e) => e.toJson()).toList()),
        );
    _selector.invalidateMood(RoastMood.botTrashTalk);
    ref.read(localizedRoastRepositoryProvider).invalidateDecks();
    state = state.copyWith(customRoasts: updated);
  }
}

final botRoastProvider = NotifierProvider<BotRoastNotifier, BotRoastState>(
  BotRoastNotifier.new,
);
