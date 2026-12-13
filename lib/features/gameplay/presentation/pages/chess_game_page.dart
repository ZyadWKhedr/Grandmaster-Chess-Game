import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/responsive_scaffold_body.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/pages/layouts/narrow_game_layout.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/pages/layouts/wide_game_layout.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/chess_game_app_bar.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_status_handler.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/promotion_dialog.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/restart_game_dialog.dart';
import 'package:grandmaster_chess/features/lan/presentation/providers/lan_match_provider.dart';

class ChessGamePage extends ConsumerWidget {
  const ChessGamePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(chessGameProvider);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen<GameState?>(chessGameProvider, (previous, next) {
      if (next?.pendingPromotion != null &&
          previous?.pendingPromotion == null) {
        PromotionDialog.show(context, next!.turn);
      }
    });

    ref.listen<GameStatus?>(
      chessGameProvider.select((s) => s.status),
      (previous, next) {
        if (next != previous && previous != null && next != null) {
          final latestState = ref.read(chessGameProvider);
          GameStatusHandler.handleStatusChange(context, ref, latestState, next);
        }
      },
    );

    ref.listen<bool>(
      lanMatchProvider.select((s) => s.pendingUndoRequest),
      (previous, next) {
        if (next && previous != true) {
          showDialog<void>(
            context: context,
            builder: (dialogCtx) => AlertDialog(
              title: Text('undo_request'.tr()),
              content: Text('undo_request_msg'.tr()),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogCtx);
                    ref.read(lanMatchProvider.notifier).respondUndo(false);
                  },
                  child: Text('decline'.tr()),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogCtx);
                    ref.read(lanMatchProvider.notifier).respondUndo(true);
                  },
                  child: Text('accept'.tr()),
                ),
              ],
            ),
          );
        }
      },
    );

    final isLanDisconnected = state.gameMode == GameMode.lan &&
        ref.watch(lanMatchProvider.select((s) => s.isDisconnected));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: ChessGameAppBar(
          state: state,
          onRestartPressed: () => RestartGameDialog.show(context, ref, state),
          onToggleTabletop: () =>
              ref.read(chessGameProvider.notifier).toggleTabletopMode(),
        ),
        body: Column(
          children: [
            if (isLanDisconnected)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
                color: colors.danger,
                child: Text(
                  'Opponent Disconnected',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.textOnPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 800) {
                    return WideGameLayout(state: state);
                  }
                  return ResponsiveScaffoldBody(
                    maxWidth: 760,
                    child: NarrowGameLayout(state: state),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
