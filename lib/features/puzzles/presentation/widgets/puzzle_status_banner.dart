import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_state.dart';

class PuzzleStatusBanner extends StatelessWidget {
  final PuzzleState state;
  final VoidCallback onTryAgain;

  const PuzzleStatusBanner({
    super.key,
    required this.state,
    required this.onTryAgain,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final side = state.playerColor == PieceColor.white ? 'white'.tr() : 'black'.tr();

    final (icon, text, accent) = switch (state.status) {
      PuzzlePlayStatus.loading => (
          Icons.hourglass_top_rounded,
          'Loading puzzle...',
          colors.textSecondary,
        ),
      PuzzlePlayStatus.animatingSetup => (
          Icons.play_circle_outline_rounded,
          'Watch the opponent move...',
          colors.textSecondary,
        ),
      PuzzlePlayStatus.playerTurn => (
          Icons.lightbulb_outline_rounded,
          'your_turn_puzzle'.tr(namedArgs: {'side': side}),
          colors.primaryCta,
        ),
      PuzzlePlayStatus.opponentReplying => (
          Icons.sync_rounded,
          'Best move! Opponent replying...',
          colors.primaryCta,
        ),
      PuzzlePlayStatus.wrongMove => (
          Icons.close_rounded,
          'Not quite! Try another move.',
          colors.danger,
        ),
      PuzzlePlayStatus.solved => (
          Icons.check_circle_rounded,
          'puzzle_solved_msg'.tr(),
          colors.primaryCta,
        ),
    };

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: state.status == PuzzlePlayStatus.wrongMove
              ? colors.danger
              : colors.borderHairline,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: accent, size: 20.sp),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ),
          if (state.status == PuzzlePlayStatus.wrongMove)
            TextButton(
              onPressed: onTryAgain,
              style: TextButton.styleFrom(
                foregroundColor: colors.danger,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'Try Again',
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
