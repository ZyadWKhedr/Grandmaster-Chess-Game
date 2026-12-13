class OnlineReaction {
  final String id;
  final String emoji;
  final String translationKey;

  const OnlineReaction({
    required this.id,
    required this.emoji,
    required this.translationKey,
  });

  static const List<OnlineReaction> presets = [
    OnlineReaction(id: 'gl', emoji: '🤝', translationKey: 'reaction_good_luck'),
    OnlineReaction(
      id: 'wp',
      emoji: '👏',
      translationKey: 'reaction_well_played',
    ),
    OnlineReaction(id: 'gg', emoji: '🏆', translationKey: 'reaction_gg'),
    OnlineReaction(id: 'oops', emoji: '😅', translationKey: 'reaction_oops'),
  ];

  static OnlineReaction? byId(String id) {
    for (final r in presets) {
      if (r.id == id) return r;
    }
    return null;
  }
}
