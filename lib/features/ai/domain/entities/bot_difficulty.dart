import 'package:flutter/foundation.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

enum BotTierGroup { beginner, club, master, apex }

@immutable
class BotDifficulty {
  final Difficulty difficulty;
  final int level;
  final int elo;
  final String nameKey;
  final String descKey;
  final BotTierGroup group;
  final int searchDepth;
  final double suboptimalChance;
  final int? maxThinkMs;

  const BotDifficulty({
    required this.difficulty,
    required this.level,
    required this.elo,
    required this.nameKey,
    required this.descKey,
    required this.group,
    required this.searchDepth,
    this.suboptimalChance = 0.0,
    this.maxThinkMs,
  });

  bool get useIsolate => level >= 8;

  static const List<BotDifficulty> all = [
    BotDifficulty(
      difficulty: Difficulty.rookie,
      level: 1,
      elo: 200,
      nameKey: 'bot_lv1_name',
      descKey: 'bot_lv1_desc',
      group: BotTierGroup.beginner,
      searchDepth: 1,
      suboptimalChance: 0.80,
    ),
    BotDifficulty(
      difficulty: Difficulty.starter,
      level: 2,
      elo: 300,
      nameKey: 'bot_lv2_name',
      descKey: 'bot_lv2_desc',
      group: BotTierGroup.beginner,
      searchDepth: 1,
      suboptimalChance: 0.65,
    ),
    BotDifficulty(
      difficulty: Difficulty.novice,
      level: 3,
      elo: 400,
      nameKey: 'bot_lv3_name',
      descKey: 'bot_lv3_desc',
      group: BotTierGroup.beginner,
      searchDepth: 1,
      suboptimalChance: 0.55,
    ),
    BotDifficulty(
      difficulty: Difficulty.beginner,
      level: 4,
      elo: 600,
      nameKey: 'bot_lv4_name',
      descKey: 'bot_lv4_desc',
      group: BotTierGroup.beginner,
      searchDepth: 1,
      suboptimalChance: 0.35,
    ),
    BotDifficulty(
      difficulty: Difficulty.casual,
      level: 5,
      elo: 800,
      nameKey: 'bot_lv5_name',
      descKey: 'bot_lv5_desc',
      group: BotTierGroup.club,
      searchDepth: 2,
      suboptimalChance: 0.20,
    ),
    BotDifficulty(
      difficulty: Difficulty.club,
      level: 6,
      elo: 1000,
      nameKey: 'bot_lv6_name',
      descKey: 'bot_lv6_desc',
      group: BotTierGroup.club,
      searchDepth: 2,
      suboptimalChance: 0.10,
    ),
    BotDifficulty(
      difficulty: Difficulty.intermediate,
      level: 7,
      elo: 1200,
      nameKey: 'bot_lv7_name',
      descKey: 'bot_lv7_desc',
      group: BotTierGroup.club,
      searchDepth: 3,
      suboptimalChance: 0.04,
    ),
    BotDifficulty(
      difficulty: Difficulty.advanced,
      level: 8,
      elo: 1500,
      nameKey: 'bot_lv8_name',
      descKey: 'bot_lv8_desc',
      group: BotTierGroup.master,
      searchDepth: 3,
    ),
    BotDifficulty(
      difficulty: Difficulty.expert,
      level: 9,
      elo: 1800,
      nameKey: 'bot_lv9_name',
      descKey: 'bot_lv9_desc',
      group: BotTierGroup.master,
      searchDepth: 4,
      maxThinkMs: 350,
    ),
    BotDifficulty(
      difficulty: Difficulty.grandmaster,
      level: 10,
      elo: 2200,
      nameKey: 'bot_lv10_name',
      descKey: 'bot_lv10_desc',
      group: BotTierGroup.master,
      searchDepth: 5,
      maxThinkMs: 450,
    ),
    BotDifficulty(
      difficulty: Difficulty.superGm,
      level: 11,
      elo: 2500,
      nameKey: 'bot_lv11_name',
      descKey: 'bot_lv11_desc',
      group: BotTierGroup.apex,
      searchDepth: 6,
      maxThinkMs: 650,
    ),
    BotDifficulty(
      difficulty: Difficulty.engineMax,
      level: 12,
      elo: 2800,
      nameKey: 'bot_lv12_name',
      descKey: 'bot_lv12_desc',
      group: BotTierGroup.apex,
      searchDepth: 8,
      maxThinkMs: 900,
    ),
  ];

  static BotDifficulty of(Difficulty difficulty) {
    return all.firstWhere(
      (b) => b.difficulty == difficulty,
      orElse: () => all[6],
    );
  }
}
