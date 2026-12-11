import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_evaluation.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/mistake_review_provider.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/mistake_coach_card.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/mistake_review_board.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';

class MistakeReviewScreen extends ConsumerWidget {
  final List<MoveEvaluation> mistakes;
  final PieceColor playerColor;

  const MistakeReviewScreen({
    super.key,
    required this.mistakes,
    required this.playerColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final args = (mistakes: mistakes, playerColor: playerColor);
    final state = ref.watch(mistakeReviewProvider(args));
    final notifier = ref.read(mistakeReviewProvider(args).notifier);
    final appearance = ref.watch(boardAppearanceProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20.sp),
            color: colors.textPrimary,
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'mistake_review'.tr(),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w800,
                  color: colors.textPrimary,
                ),
              ),
              SizedBox(width: 8.w),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: colors.surfaceHighlight,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Text(
                    '${state.index + 1} / ${mistakes.length}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: Icon(Icons.swap_vert_rounded, color: colors.textPrimary),
              onPressed: notifier.toggleFlip,
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(14.w, 6.h, 14.w, 12.h),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: MistakeReviewBoard(
                      state: state,
                      appearance: appearance,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final entry in [
                      (ReviewBoardViewMode.compareBoth, 'compare_both'.tr()),
                      (ReviewBoardViewMode.showPlayed, 'show_played'.tr()),
                      (ReviewBoardViewMode.showBest, 'show_best'.tr()),
                    ]) ...[
                      ChoiceChip(
                        label: Text(entry.$2, style: TextStyle(fontSize: 11.sp)),
                        selected: state.viewMode == entry.$1,
                        selectedColor: colors.primaryCta.withValues(alpha: 0.2),
                        onSelected: (_) => notifier.setViewMode(entry.$1),
                      ),
                      if (entry.$1 != ReviewBoardViewMode.showBest)
                        SizedBox(width: 6.w),
                    ],
                  ],
                ),
                SizedBox(height: 8.h),
                MistakeCoachCard(item: state.current),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          backgroundColor: colors.surfaceHighlight,
                          foregroundColor: colors.textPrimary,
                          side: BorderSide(color: colors.borderHairline),
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        onPressed: state.hasPrev ? notifier.previous : null,
                        child: Text('previous'.tr()),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors.primaryCta,
                          foregroundColor: colors.textOnPrimary,
                          elevation: 0,
                          padding: EdgeInsets.symmetric(vertical: 12.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        onPressed: state.hasNext
                            ? notifier.next
                            : () => Navigator.of(context).pop(),
                        child: Text(state.hasNext ? 'next'.tr() : 'done'.tr()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
