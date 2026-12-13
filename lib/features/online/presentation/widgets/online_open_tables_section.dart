import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_provider.dart';

class OnlineOpenTablesSection extends ConsumerWidget {
  final ValueChanged<String> onJoinTable;

  const OnlineOpenTablesSection({super.key, required this.onJoinTable});

  String _timeLabel(OnlineMatch m) => '${m.timeControlMs ~/ 60000}+0';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final tablesAsync = ref.watch(openTablesProvider);
    final tables = tablesAsync.when(
      data: (list) => list,
      loading: () => const <OnlineMatch>[],
      error: (_, __) => const <OnlineMatch>[],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'open_tables'.tr(),
          style: TextStyle(
            fontSize: 12.5.sp,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        SizedBox(height: 8.h),
        if (tables.isEmpty)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: colors.borderHairline),
            ),
            child: Row(
              children: [
                Icon(Icons.bolt_rounded, color: colors.accentGold, size: 22.sp),
                SizedBox(width: 10.w),
                Expanded(
                  child: Text(
                    'fast_matchmaking_info'.tr(),
                    style: TextStyle(
                      fontSize: 12.5.sp,
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: colors.borderHairline),
            ),
            child: Column(
              children: [
                for (var i = 0; i < tables.length; i++) ...[
                  if (i > 0)
                    Divider(height: 1, color: colors.borderHairline),
                  Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            tables[i].whiteName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5.sp,
                              fontWeight: FontWeight.w600,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        Directionality(
                          textDirection: ui.TextDirection.ltr,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 7.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: colors.accentGold.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Text(
                                  '${tables[i].whiteRating}',
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.bold,
                                    color: colors.accentGold,
                                  ),
                                ),
                              ),
                              SizedBox(width: 6.w),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 7.w, vertical: 3.h),
                                decoration: BoxDecoration(
                                  color: colors.surfaceHighlight,
                                  borderRadius: BorderRadius.circular(6.r),
                                ),
                                child: Text(
                                  _timeLabel(tables[i]),
                                  style: TextStyle(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        SizedBox(
                          height: 30.h,
                          child: ElevatedButton(
                            onPressed: () => onJoinTable(tables[i].matchId),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.primaryCta,
                              foregroundColor: colors.textOnPrimary,
                              padding: EdgeInsets.symmetric(horizontal: 12.w),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                            child: Text(
                              'join'.tr(),
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
