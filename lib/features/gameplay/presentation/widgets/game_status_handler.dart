import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/core/providers/ad_provider.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/post_game_summary_sheet.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/match_history_provider.dart';

class GameStatusHandler {
  const GameStatusHandler._();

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

    ref.read(matchHistoryProvider.notifier).recordMatch(gameState: state);

    _handleGameOver(context, ref, state);
  }

  static void _handleGameOver(
    BuildContext context,
    WidgetRef ref,
    GameState state,
  ) {
    ref.read(interstitialAdProvider).showAd(
          onAdDismissed: () => _presentSummary(context, state),
        );
  }

  static void _presentSummary(BuildContext context, GameState state) {
    Future.delayed(const Duration(milliseconds: 400), () {
      if (context.mounted) {
        PostGameSummarySheet.show(context, state);
      }
    });
  }
}
