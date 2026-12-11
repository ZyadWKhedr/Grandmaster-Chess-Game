import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/core/providers/ad_provider.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/time_control_config.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/pages/chess_game_page.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/timer_selection_dialog.dart';

final homeActionsProvider = Provider<HomeActionsService>((ref) {
  ref.read(interstitialAdProvider);
  return HomeActionsService(ref);
});

class HomeActionsService {
  final Ref ref;

  HomeActionsService(this.ref);

  void startAiGame(BuildContext context, BotSelectionState selection) {
    final color = switch (selection.side) {
      SidePreference.white => PieceColor.white,
      SidePreference.black => PieceColor.black,
      SidePreference.random =>
        Random().nextBool() ? PieceColor.white : PieceColor.black,
    };

    ref.read(chessGameProvider.notifier).initGame(
          GameMode.pva,
          playerColor: color,
          difficulty: selection.difficulty,
        );

    _navigateToGame(context);
  }

  Future<void> startLocalGame(BuildContext context) async {
    final result = await showDialog<TimeControlConfig?>(
      context: context,
      builder: (_) => const TimerSelectionDialog(),
    );

    if (result == null || !context.mounted) return;

    ref.read(chessGameProvider.notifier).initGame(
          GameMode.pvp,
          maxTime: result.initialTime,
          timeIncrement: result.increment,
        );

    _navigateToGame(context);
  }

  void resumeGame(BuildContext context) {
    _navigateToGame(context);
  }

  void _navigateToGame(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ChessGamePage()),
    );
  }
}
