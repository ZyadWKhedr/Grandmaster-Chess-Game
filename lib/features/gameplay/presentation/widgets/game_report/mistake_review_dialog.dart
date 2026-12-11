import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_evaluation.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';

class MistakeReviewDialog extends StatefulWidget {
  final List<MoveEvaluation> mistakes;

  const MistakeReviewDialog({super.key, required this.mistakes});

  static void show(BuildContext context, List<MoveEvaluation> mistakes) {
    showDialog<void>(
      context: context,
      builder: (_) => MistakeReviewDialog(mistakes: mistakes),
    );
  }

  @override
  State<MistakeReviewDialog> createState() => _MistakeReviewDialogState();
}

class _MistakeReviewDialogState extends State<MistakeReviewDialog> {
  int _index = 0;

  String _sq(int row, int col) =>
      '${String.fromCharCode(97 + col)}${8 - row}';

  String _moveText(Move m) =>
      '${_sq(m.fromRow, m.fromCol)} → ${_sq(m.toRow, m.toCol)}';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final item = widget.mistakes[_index];
    final playedFrom = _sq(item.move.fromRow, item.move.fromCol);
    final playedTo = _sq(item.move.toRow, item.move.toCol);
    final best = item.bestMove;
    final bestFrom = best != null ? _sq(best.fromRow, best.fromCol) : null;
    final bestTo = best != null ? _sq(best.toRow, best.toCol) : null;

    return Dialog(
      backgroundColor: colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
        side: BorderSide(color: colors.borderHairline, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Mistake Review (${_index + 1}/${widget.mistakes.length})',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            SizedBox(
              width: 210.w,
              height: 210.w,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.r),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: 64,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                  ),
                  itemBuilder: (_, idx) {
                    final r = idx ~/ 8;
                    final c = idx % 8;
                    final sq = _sq(r, c);
                    final isDark = (r + c) % 2 == 1;
                    final isPlayed = sq == playedFrom || sq == playedTo;
                    final isBest = sq == bestFrom || sq == bestTo;
                    final bg = isPlayed
                        ? colors.danger.withValues(alpha: 0.72)
                        : isBest
                            ? colors.primaryCta.withValues(alpha: 0.72)
                            : (isDark ? colors.boardDark : colors.boardLight);
                    return Container(color: bg);
                  },
                ),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Move #${item.moveNumber} • ${item.quality == MoveQuality.blunder ? "Blunder" : item.quality == MoveQuality.mistake ? "Mistake" : "Inaccuracy"}',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: colors.danger,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Played: ${_moveText(item.move)}${best != null ? "   •   Best: ${_moveText(best)}" : ""}',
              style: TextStyle(fontSize: 12.sp, color: colors.textSecondary),
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed:
                        _index > 0 ? () => setState(() => _index--) : null,
                    child: const Text('Previous'),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primaryCta,
                      foregroundColor: colors.textOnPrimary,
                    ),
                    onPressed: _index < widget.mistakes.length - 1
                        ? () => setState(() => _index++)
                        : () => Navigator.pop(context),
                    child: Text(
                      _index < widget.mistakes.length - 1 ? 'Next' : 'Done',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
