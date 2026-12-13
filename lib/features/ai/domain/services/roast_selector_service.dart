import 'dart:math';

enum RoastMood { botTrashTalk, botDefeatedExcuse, playerUndo, playerHint }

class RoastSelectorService {
  final Random _random = Random();
  final Map<RoastMood, List<String>> _remainingDecks = {};
  final Map<RoastMood, String> _lastShownRoast = {};
  final Map<RoastMood, String> _poolSignatures = {};

  void invalidate() {
    _remainingDecks.clear();
    _poolSignatures.clear();
  }

  void invalidateMood(RoastMood mood) {
    _remainingDecks.remove(mood);
    _poolSignatures.remove(mood);
  }

  String? pickNext(RoastMood mood, List<String> pool) {
    if (pool.isEmpty) return null;

    final signature = pool.join('\u0000');
    var deck = _remainingDecks[mood];
    if (deck == null || deck.isEmpty || _poolSignatures[mood] != signature) {
      deck = List<String>.from(pool)..shuffle(_random);
      final last = _lastShownRoast[mood];
      if (deck.length > 1 && last != null && deck.first == last) {
        final swap = deck.first;
        deck[0] = deck[deck.length - 1];
        deck[deck.length - 1] = swap;
      }
      _remainingDecks[mood] = deck;
      _poolSignatures[mood] = signature;
    }

    final picked = deck.removeAt(0);
    _lastShownRoast[mood] = picked;
    return picked;
  }
}
