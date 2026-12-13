import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/providers/ad_provider.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/responsive_scaffold_body.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/captured_pieces_strip.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/chess_board_view.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/post_game_summary_sheet.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/promotion_dialog.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/resign_confirm_dialog.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/match_history_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_profile_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_game_bars.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_player_strip.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_reaction_bar.dart';

class OnlineGameScreen extends ConsumerWidget {
  const OnlineGameScreen({super.key});

  bool _isGameOver(GameStatus s) =>
      s == GameStatus.checkmate ||
      s == GameStatus.draw ||
      s == GameStatus.timeout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gameState = ref.watch(chessGameProvider);
    final gameNotifier = ref.read(chessGameProvider.notifier);
    final onlineState = ref.watch(onlineMatchProvider);
    final onlineNotifier = ref.read(onlineMatchProvider.notifier);
    final profile = ref.watch(onlineProfileProvider).asData?.value;

    ref.listen<GameState>(chessGameProvider, (prev, next) {
      if (next.pendingPromotion != null && prev?.pendingPromotion == null) {
        PromotionDialog.show(context, next.turn);
      }
      if (prev != null && !_isGameOver(prev.status) && _isGameOver(next.status)) {
        if (next.status == GameStatus.timeout) {
          onlineNotifier.sendTimeout(next.turn);
        }
        ref.read(matchHistoryProvider.notifier).recordMatch(
              gameState: next,
              customOpponentName: onlineState.opponentName,
            );
        ref.read(interstitialAdProvider).showAd(
          onAdDismissed: () {
            Future.delayed(const Duration(milliseconds: 400), () {
              if (context.mounted) PostGameSummarySheet.show(context, next);
            });
          },
        );
      }
    });

    final myColor = onlineState.localColor ?? gameState.playerColor;
    final oppColor =
        myColor == PieceColor.white ? PieceColor.black : PieceColor.white;
    final myCaptured = myColor == PieceColor.white
        ? gameState.whiteCaptured
        : gameState.blackCaptured;
    final oppCaptured = oppColor == PieceColor.white
        ? gameState.whiteCaptured
        : gameState.blackCaptured;
    final myMat = CapturedPiecesStrip.totalValue(myCaptured) -
        CapturedPiecesStrip.totalValue(oppCaptured);
    final isFinished = _isGameOver(gameState.status);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text(
            'play_online'.tr(),
            style: TextStyle(
                color: colors.textPrimary, fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.swap_vert_rounded, color: colors.textPrimary),
              onPressed: gameNotifier.toggleFlipBoard,
            ),
            if (isFinished)
              IconButton(
                icon: Icon(Icons.close_rounded, color: colors.textPrimary),
                onPressed: () async {
                  await onlineNotifier.leaveMatch();
                  if (context.mounted) Navigator.of(context).pop();
                },
              ),
          ],
        ),
        body: SafeArea(
          child: ResponsiveScaffoldBody(
            maxWidth: 760,
            child: PopScope(
              canPop: isFinished,
              child: Column(
            children: [
              if (onlineState.opponentDisconnectSeconds != null)
                OnlineBannerBar(
                  color: colors.danger,
                  text: 'online_opponent_disconnected'.tr(
                    args: ['${onlineState.opponentDisconnectSeconds}'],
                  ),
                ),
              if (onlineState.hasIncomingDrawOffer)
                OnlineBannerBar(
                  color: colors.accentGold,
                  text: 'online_draw_offered'.tr(),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () => onlineNotifier.respondDraw(true),
                        child: Text('accept'.tr()),
                      ),
                      TextButton(
                        onPressed: () => onlineNotifier.respondDraw(false),
                        child: Text('decline'.tr()),
                      ),
                    ],
                  ),
                ),
              if (onlineState.hasIncomingRematchOffer)
                OnlineBannerBar(
                  color: colors.primaryCta,
                  text: 'online_rematch_offered'.tr(),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: onlineNotifier.offerOrAcceptRematch,
                        child: Text('accept'.tr()),
                      ),
                      TextButton(
                        onPressed: onlineNotifier.declineRematch,
                        child: Text('decline'.tr()),
                      ),
                    ],
                  ),
                ),
              OnlinePlayerStrip(
                name: onlineState.opponentName,
                rating: onlineState.opponentRating,
                isTurn: !isFinished && gameState.turn == oppColor,
                isOnline: onlineState.opponentDisconnectSeconds == null,
                remainingTime: oppColor == PieceColor.white
                    ? gameState.whiteTime
                    : gameState.blackTime,
                captured: oppCaptured,
                materialAdvantage: -myMat,
                reactionId:
                    onlineState.activeReactionSenderUid != onlineState.localUid
                        ? onlineState.activeReactionId
                        : null,
              ),
              const Expanded(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: ChessBoardView(),
                  ),
                ),
              ),
              OnlinePlayerStrip(
                name: profile?.nickname ?? 'you'.tr(),
                rating: profile?.rating ?? 1200,
                isTurn: !isFinished && gameState.turn == myColor,
                isOnline: true,
                remainingTime: myColor == PieceColor.white
                    ? gameState.whiteTime
                    : gameState.blackTime,
                captured: myCaptured,
                materialAdvantage: myMat,
              ),
              OnlineReactionBar(
                onSendReaction: onlineNotifier.sendReaction,
              ),
              SizedBox(height: 6.h),
              OnlineBottomBar(
                isFinished: isFinished,
                hasOutgoingDraw: onlineState.hasOutgoingDrawOffer,
                hasOutgoingRematch: onlineState.hasOutgoingRematchOffer,
                onResign: () async {
                  if (await ResignConfirmDialog.show(context)) {
                    gameNotifier.resign();
                  }
                },
                onOfferDraw: onlineNotifier.offerDraw,
                onRematch: onlineNotifier.offerOrAcceptRematch,
                onSummary: () => PostGameSummarySheet.show(context, gameState),
              ),
            ],
          ),
        ),
        ),
      ),
    ),
    );
  }
}
