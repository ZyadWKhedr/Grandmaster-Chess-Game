import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/analysis/domain/entities/opening_stats.dart';

class OpeningExplorerCard extends StatelessWidget {
  final OpeningExplorerResult? result;
  final bool isLoading;
  final ValueChanged<String> onPlayUci;

  const OpeningExplorerCard({
    super.key,
    required this.result,
    required this.isLoading,
    required this.onPlayUci,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final eco = result?.eco ?? '—';
    final name = result?.name ?? 'Loading Opening Book...';
    final moves = result?.moves ?? const <OpeningMoveStat>[];

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12.w),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colors.borderHairline, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: colors.accentGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  eco,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w800,
                    color: colors.accentGold,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (isLoading)
                SizedBox(
                  width: 14.w,
                  height: 14.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primaryCta,
                  ),
                ),
            ],
          ),
          SizedBox(height: 8.h),
          if (moves.isEmpty)
            Text(
              'No master games in book for this position.',
              style: TextStyle(fontSize: 11.sp, color: colors.textSecondary),
            )
          else
            ...moves.take(4).map((m) => _MoveStatRow(stat: m, onTap: onPlayUci)),
        ],
      ),
    );
  }
}

class _MoveStatRow extends StatelessWidget {
  final OpeningMoveStat stat;
  final ValueChanged<String> onTap;

  const _MoveStatRow({required this.stat, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return InkWell(
      onTap: () => onTap(stat.uci),
      borderRadius: BorderRadius.circular(8.r),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 4.w),
        child: Row(
          children: [
            SizedBox(
              width: 44.w,
              child: Text(
                stat.san,
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
            ),
            SizedBox(
              width: 52.w,
              child: Text(
                '${stat.totalGames}',
                style: TextStyle(fontSize: 11.sp, color: colors.textSecondary),
              ),
            ),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4.r),
                child: SizedBox(
                  height: 10.h,
                  child: Row(
                    children: [
                      Expanded(
                        flex: (stat.whitePct * 100).round().clamp(1, 100),
                        child: Container(color: const Color(0xFFF5F7FA)),
                      ),
                      Expanded(
                        flex: (stat.drawPct * 100).round().clamp(1, 100),
                        child: Container(color: const Color(0xFF8E96A4)),
                      ),
                      Expanded(
                        flex: (stat.blackPct * 100).round().clamp(1, 100),
                        child: Container(color: const Color(0xFF21242C)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
