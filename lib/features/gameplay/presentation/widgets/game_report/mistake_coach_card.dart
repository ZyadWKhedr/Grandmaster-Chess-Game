import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/board.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_evaluation.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';

class MistakeCoachCard extends StatelessWidget {
  final MoveEvaluation item;

  const MistakeCoachCard({super.key, required this.item});

  String _sq(int row, int col) =>
      '${String.fromCharCode(97 + col)}${8 - row}';

  String _piecePrefix(Board? board, Move m) {
    final p = board?.pieceAt(m.fromRow, m.fromCol);
    if (p == null) return '';
    return switch (p.type) {
      PieceType.king => 'K',
      PieceType.queen => 'Q',
      PieceType.rook => 'R',
      PieceType.bishop => 'B',
      PieceType.knight => 'N',
      PieceType.pawn => '',
    };
  }

  String _formatMove(Board? board, Move m) {
    final prefix = _piecePrefix(board, m);
    return '$prefix${_sq(m.fromRow, m.fromCol)} → ${_sq(m.toRow, m.toCol)}';
  }

  String _explanation(MoveEvaluation eval) {
    if (eval.evalAfter <= -950) {
      return 'coach_allows_checkmate'.tr();
    }
    if (eval.quality == MoveQuality.blunder) {
      return 'coach_undefended_material'.tr();
    }
    if (eval.quality == MoveQuality.mistake) {
      return 'coach_missed_tactic'.tr();
    }
    return 'coach_weakens_king'.tr();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isBlunder = item.quality == MoveQuality.blunder;
    final badgeColor = isBlunder ? colors.danger : colors.accentGold;
    final qualityText = switch (item.quality) {
      MoveQuality.blunder => '${'blunder'.tr()} (??)',
      MoveQuality.mistake => '${'mistake'.tr()} (?)',
      MoveQuality.inaccuracy => '${'inaccuracy'.tr()} (?!) ',
      _ => 'mistake_review'.tr(),
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderHairline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  '${'move_number'.tr(args: ['${item.moveNumber}'])} • $qualityText',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'win_loss_label'.tr(args: [item.winLoss.toStringAsFixed(1)]),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: _MovePill(
                  label: 'played_label'.tr(),
                  value: _formatMove(item.boardBefore, item.move),
                  color: colors.danger,
                ),
              ),
              if (item.bestMove != null) ...[
                SizedBox(width: 8.w),
                Expanded(
                  child: _MovePill(
                    label: 'best_label'.tr(),
                    value: _formatMove(item.boardBefore, item.bestMove!),
                    color: colors.primaryCta,
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            _explanation(item),
            style: TextStyle(fontSize: 12.sp, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _MovePill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MovePill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: colors.surfaceHighlight,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: color.withValues(alpha: 0.45), width: 1),
      ),
      child: Row(
        children: [
          Text(
            '$label ',
            style: TextStyle(fontSize: 11.sp, color: colors.textSecondary),
          ),
          Expanded(
            child: Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
