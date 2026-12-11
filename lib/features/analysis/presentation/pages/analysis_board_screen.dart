import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/analysis/presentation/providers/analysis_notifier.dart';
import 'package:grandmaster_chess/features/analysis/presentation/widgets/analysis_board_view.dart';
import 'package:grandmaster_chess/features/analysis/presentation/widgets/analysis_move_strip.dart';
import 'package:grandmaster_chess/features/analysis/presentation/widgets/opening_explorer_card.dart';

class AnalysisBoardScreen extends ConsumerWidget {
  const AnalysisBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analysisProvider);
    final notifier = ref.read(analysisProvider.notifier);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final whitePct = ((state.evalCp.clamp(-800, 800) + 800) / 1600.0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          elevation: 0,
          title: Text(
            'analysis_board'.tr(),
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: notifier.resetBoard,
            ),
          ],
        ),
        body: Column(
          children: [
            AnalysisMoveStrip(
              sans: state.sans,
              currentPly: state.currentPly,
              onSelectPly: notifier.jumpToPly,
            ),
            SizedBox(height: 10.h),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6.r),
                      child: SizedBox(
                        width: 14.w,
                        child: Column(
                          children: [
                            Expanded(
                              flex: ((1 - whitePct) * 100).round().clamp(5, 95),
                              child: Container(color: const Color(0xFF21242C)),
                            ),
                            Expanded(
                              flex: (whitePct * 100).round().clamp(5, 95),
                              child: Container(color: colors.primaryCta),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    const Expanded(
                      child: Center(child: AnalysisBoardView()),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8.h),
            OpeningExplorerCard(
              result: state.openingResult,
              isLoading: state.isLoadingExplorer,
              onPlayUci: notifier.playUciMove,
            ),
            SizedBox(height: 8.h),
            Container(
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                border: Border(
                  top: BorderSide(color: colors.borderHairline, width: 1),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: state.currentPly > 0 ? notifier.stepBack : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: state.currentPly < state.fens.length - 1
                          ? notifier.stepForward
                          : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.swap_vert_rounded),
                      onPressed: notifier.flipBoard,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
