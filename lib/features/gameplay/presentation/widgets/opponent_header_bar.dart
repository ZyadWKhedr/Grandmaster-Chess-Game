import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/ai/presentation/providers/bot_roast_provider.dart';
import 'package:grandmaster_chess/features/ai/presentation/widgets/bot_roast_speech_bubble.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/captured_pieces_strip.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_timer_widget.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';

class OpponentHeaderBar extends ConsumerWidget {
  final GameState state;
  final PieceColor topColor;
  final List<Piece> captured;
  final int materialAdvantage;

  const OpponentHeaderBar({
    super.key,
    required this.state,
    required this.topColor,
    required this.captured,
    required this.materialAdvantage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isRoastingEnabled = ref.watch(
      botRoastProvider.select((s) => s.isEnabled),
    );
    final isBot = state.gameMode == GameMode.pva;
    final meta = BotSelectionState(difficulty: state.aiDifficulty);
    final name = isBot
        ? 'Stockfish Lv.${meta.levelNumber} (${meta.rating})'
        : (topColor == PieceColor.white ? 'White' : 'Black');
    final time = topColor == PieceColor.white
        ? state.whiteTime
        : state.blackTime;
    final isActive = state.turn == topColor;
    final roastMessage = isBot && isRoastingEnabled ? state.aiMessage : null;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36.w,
                height: 36.w,
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: isActive ? colors.primaryCta : colors.borderHairline,
                    width: isActive ? 1.5 : 1,
                  ),
                ),
                child: Icon(
                  isBot ? Icons.smart_toy_rounded : Icons.person_rounded,
                  color: isBot ? colors.accentGold : colors.textPrimary,
                  size: 19.sp,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    CapturedPiecesStrip(
                      captured: captured,
                      materialAdvantage: materialAdvantage,
                    ),
                  ],
                ),
              ),
              if (time != null) ...[
                SizedBox(width: 8.w),
                GameTimerWidget(
                  time: time,
                  isActive: isActive,
                  color: topColor,
                ),
              ],
            ],
          ),
          if (isBot && isRoastingEnabled)
            SizedBox(
              height: 54.h,
              child: Align(
                alignment: Alignment.topCenter,
                child: BotRoastSpeechBubble(message: roastMessage),
              ),
            ),
        ],
      ),
    );
  }
}
