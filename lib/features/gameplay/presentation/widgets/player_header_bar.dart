import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/captured_pieces_strip.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_timer_widget.dart';

class PlayerHeaderBar extends StatelessWidget {
  final GameState state;
  final PieceColor bottomColor;
  final List<Piece> captured;
  final int materialAdvantage;

  const PlayerHeaderBar({
    super.key,
    required this.state,
    required this.bottomColor,
    required this.captured,
    required this.materialAdvantage,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final label = state.gameMode == GameMode.pva
        ? 'You'
        : (bottomColor == PieceColor.white ? 'White' : 'Black');
    final time = bottomColor == PieceColor.white
        ? state.whiteTime
        : state.blackTime;
    final isActive = state.turn == bottomColor;

    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      child: Row(
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: isActive ? colors.primaryCta : colors.borderHairline,
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Icon(
              Icons.person_rounded,
              color: colors.textPrimary,
              size: 18.sp,
            ),
          ),
          SizedBox(width: 10.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: CapturedPiecesStrip(
              captured: captured,
              materialAdvantage: materialAdvantage,
            ),
          ),
          if (time != null) ...[
            SizedBox(width: 8.w),
            GameTimerWidget(time: time, isActive: isActive, color: bottomColor),
          ],
        ],
      ),
    );
  }
}
