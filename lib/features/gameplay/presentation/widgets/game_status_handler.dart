import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/core/providers/ad_provider.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/match_outcome_resolver.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/post_game_summary_sheet.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/home_stats_provider.dart';

class GameStatusHandler {
  const GameStatusHandler._();

  static int _pvpGamesPlayed = 0;

  static void handleStatusChange(
    BuildContext context,
    WidgetRef ref,
    GameState state,
    GameStatus status,
  ) {
    if (status != GameStatus.checkmate &&
        status != GameStatus.timeout &&
        status != GameStatus.draw) {
      return;
    }

    final resolved = MatchOutcomeResolver.resolve(state);
    final stats = ref.read(homeStatsProvider.notifier);

    if (status == GameStatus.draw) {
      stats.recordDraw();
    } else if (state.gameMode == GameMode.pva) {
      if (resolved.isPlayerVictory == true) {
        stats.recordWin();
      } else {
        stats.recordLoss();
      }
    } else {
      stats.recordWin();
    }

    _handleGameOver(context, ref, state);
  }

  static void _handleGameOver(
    BuildContext context,
    WidgetRef ref,
    GameState state,
  ) {
    final mode = state.gameMode;
    if (mode == GameMode.pva) {
      ref.read(interstitialAdProvider).showAd(
            onAdDismissed: () => _presentSummary(context, state),
          );
      return;
    }

    if (mode == GameMode.pvp) {
      _pvpGamesPlayed++;
      if (_pvpGamesPlayed % 3 == 0) {
        ref.read(interstitialAdProvider).showAd(
              onAdDismissed: () => _presentSummary(context, state),
            );
        return;
      }
    }

    _presentSummary(context, state);
  }

  static void _presentSummary(BuildContext context, GameState state) {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (context.mounted) {
        PostGameSummarySheet.show(context, state);
      }
    });
  }
}
