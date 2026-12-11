import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/accuracy_gauge.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/eval_sparkline_painter.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/move_quality_stat_row.dart';

class PlayerReportSection extends StatelessWidget {
  final List<MoveRecord> records;
  final double accuracy;
  final int countBrilliant;
  final int countGood;
  final int countInaccuracy;
  final int countMistake;
  final int countBlunder;

  const PlayerReportSection({
    super.key,
    required this.records,
    required this.accuracy,
    required this.countBrilliant,
    required this.countGood,
    required this.countInaccuracy,
    required this.countMistake,
    required this.countBlunder,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: colors.surfaceHighlight,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: colors.borderHairline, width: 1),
            ),
            child: Row(
              children: [
                AccuracyGauge(accuracy: accuracy),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'evaluation_swing'.tr(),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: colors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      SizedBox(
                        height: 48.h,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: EvalSparklinePainter(
                            records: records,
                            lineColor: colors.primaryCta,
                            blunderColor: colors.danger,
                            midLineColor: colors.borderHairline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          MoveQualityStatRow(
            badge: '!!',
            label: 'brilliant'.tr(),
            count: countBrilliant,
            color: const Color(0xFF00BCD4),
          ),
          Divider(height: 0.5, thickness: 0.5, color: colors.borderHairline),
          MoveQualityStatRow(
            badge: '✓',
            label: 'good'.tr(),
            count: countGood,
            color: colors.primaryCta,
          ),
          Divider(height: 0.5, thickness: 0.5, color: colors.borderHairline),
          MoveQualityStatRow(
            badge: '?!',
            label: 'inaccuracies'.tr(),
            count: countInaccuracy,
            color: colors.accentGold,
          ),
          Divider(height: 0.5, thickness: 0.5, color: colors.borderHairline),
          MoveQualityStatRow(
            badge: '?',
            label: 'mistakes'.tr(),
            count: countMistake,
            color: Colors.deepOrange,
          ),
          Divider(height: 0.5, thickness: 0.5, color: colors.borderHairline),
          MoveQualityStatRow(
            badge: '??',
            label: 'blunders'.tr(),
            count: countBlunder,
            color: colors.danger,
          ),
        ],
      ),
    );
  }
}
