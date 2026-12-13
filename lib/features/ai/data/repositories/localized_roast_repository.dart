import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/ai/domain/services/roast_selector_service.dart';

enum RoastTrigger {
  playerBlunder,
  botCapture,
  botCheck,
  gameOverWin,
  botExcuse,
  playerUndo,
  playerHint,
}

class LocalizedRoastRepository {
  final Random _random = Random();
  final Map<String, Map<String, List<String>>> _cache = {};
  final Map<String, List<String>> _decks = {};
  final Map<String, String> _lastPopped = {};
  final Map<String, String> _poolSignatures = {};

  Future<void> preload(String languageCode) async {
    await _loadForLanguage(languageCode);
  }

  void invalidateDecks() {
    _decks.clear();
    _poolSignatures.clear();
  }

  Future<Map<String, List<String>>> _loadForLanguage(
    String languageCode,
  ) async {
    if (_cache.containsKey(languageCode)) return _cache[languageCode]!;

    try {
      final raw = await rootBundle.loadString(
        'assets/l10n/roasts_$languageCode.json',
      );
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = map.map(
        (k, v) => MapEntry(k, List<String>.from(v as List)),
      );
      _cache[languageCode] = parsed;
      return parsed;
    } catch (_) {
      if (languageCode != 'en') {
        return _loadForLanguage('en');
      }
      return const {};
    }
  }

  Future<List<String>> getPool({
    required String languageCode,
    required RoastMood mood,
    List<String> customRoasts = const [],
  }) async {
    final bank = await _loadForLanguage(languageCode);
    if (mood == RoastMood.botDefeatedExcuse) {
      return bank[RoastTrigger.botExcuse.name] ?? const <String>[];
    }
    if (mood == RoastMood.playerUndo) {
      return bank[RoastTrigger.playerUndo.name] ?? const <String>[];
    }
    if (mood == RoastMood.playerHint) {
      return bank[RoastTrigger.playerHint.name] ?? const <String>[];
    }
    return <String>[
      ...(bank[RoastTrigger.playerBlunder.name] ?? const <String>[]),
      ...(bank[RoastTrigger.botCapture.name] ?? const <String>[]),
      ...(bank[RoastTrigger.botCheck.name] ?? const <String>[]),
      ...(bank[RoastTrigger.gameOverWin.name] ?? const <String>[]),
      ...customRoasts,
    ];
  }

  Future<String?> getRoast({
    required String languageCode,
    required RoastTrigger trigger,
    List<String> customRoasts = const [],
  }) async {
    final bank = await _loadForLanguage(languageCode);
    final builtIn = bank[trigger.name] ?? const <String>[];
    final allCandidates = <String>[...builtIn, ...customRoasts];
    if (allCandidates.isEmpty) return null;

    final deckKey = '${languageCode}_${trigger.name}';
    return selectFromPool(deckKey, allCandidates);
  }

  /// Selects one roast from a unified equal-weight shuffle deck for [deckKey].
  String selectFromPool(String deckKey, List<String> allCandidates) {
    final signature = allCandidates.join('\u0000');
    var deck = _decks[deckKey];

    if (deck == null ||
        deck.isEmpty ||
        _poolSignatures[deckKey] != signature) {
      deck = List<String>.from(allCandidates)..shuffle(_random);
      final last = _lastPopped[deckKey];
      // Pop uses removeLast(), so deck.last is the first item popped.
      if (deck.length > 1 && last != null && deck.last == last) {
        final swapIdx = _random.nextInt(deck.length - 1);
        final tmp = deck.last;
        deck[deck.length - 1] = deck[swapIdx];
        deck[swapIdx] = tmp;
      }
      _decks[deckKey] = deck;
      _poolSignatures[deckKey] = signature;
    }

    final picked = deck.removeLast();
    _lastPopped[deckKey] = picked;
    return picked;
  }
}

final localizedRoastRepositoryProvider = Provider<LocalizedRoastRepository>(
  (ref) => LocalizedRoastRepository(),
);
