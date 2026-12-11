import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../settings/presentation/providers/board_appearance_provider.dart';
import '../providers/coordinate_trainer_provider.dart';
import '../widgets/coordinate_trainer_widgets.dart';

class CoordinateTrainerScreen extends ConsumerWidget {
  const CoordinateTrainerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final state = ref.watch(coordinateTrainerProvider);
    final notifier = ref.read(coordinateTrainerProvider.notifier);
    final boardTheme = ref.watch(boardAppearanceProvider).boardTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: c.backgroundPrimary,
          elevation: 0,
          foregroundColor: c.textPrimary,
          title: Text(
            'coordinate_training'.tr(),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          actions: [
            IconButton(
              tooltip: state.isBlackPerspective ? 'black'.tr() : 'white'.tr(),
              icon: Icon(
                Icons.swap_vert_rounded,
                color: state.isBlackPerspective ? c.primaryCta : c.textPrimary,
              ),
              onPressed: notifier.togglePerspective,
            ),
            IconButton(
              tooltip: state.hideCoordinates
                  ? 'coord_show_coords'.tr()
                  : 'coord_hide_coords'.tr(),
              icon: Icon(
                state.hideCoordinates
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: state.hideCoordinates ? c.accentGold : c.textPrimary,
              ),
              onPressed: notifier.toggleHideCoordinates,
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                CoordinateStatsRow(state: state),
                const SizedBox(height: 12),
                CoordinatePromptBanner(state: state),
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: c.borderHairline),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 8,
                              ),
                          itemCount: 64,
                          itemBuilder: (context, index) {
                            final row = index ~/ 8;
                            final col = index % 8;
                            final fileIdx = state.isBlackPerspective
                                ? 7 - col
                                : col;
                            final rankIdx = state.isBlackPerspective
                                ? row + 1
                                : 8 - row;
                            final fileChar = String.fromCharCode(97 + fileIdx);
                            final sq = '$fileChar$rankIdx';
                            final isLight = (fileIdx + rankIdx) % 2 != 0;
                            final baseColor = isLight
                                ? boardTheme.lightSquare
                                : boardTheme.darkSquare;
                            final isFeedback = state.lastTappedSquare == sq;
                            final overlay = isFeedback
                                ? (state.lastTapCorrect == true
                                      ? c.primaryCta.withValues(alpha: 0.65)
                                      : c.danger.withValues(alpha: 0.65))
                                : Colors.transparent;
                            final labelColor = isLight
                                ? boardTheme.darkSquare
                                : boardTheme.lightSquare;

                            return GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                notifier.tapSquare(sq);
                              },
                              child: Container(
                                color: baseColor,
                                child: Container(
                                  color: overlay,
                                  padding: const EdgeInsets.all(2),
                                  child: Stack(
                                    children: [
                                      if (!state.hideCoordinates && row == 7)
                                        Align(
                                          alignment: Alignment.bottomRight,
                                          child: Text(
                                            fileChar,
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: labelColor,
                                            ),
                                          ),
                                        ),
                                      if (!state.hideCoordinates && col == 0)
                                        Align(
                                          alignment: Alignment.topLeft,
                                          child: Text(
                                            '$rankIdx',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w700,
                                              color: labelColor,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: c.primaryCta,
                      foregroundColor: c.textOnPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: notifier.startDrill,
                    child: Text(
                      state.isRunning
                          ? 'coord_restart_drill'.tr()
                          : (state.isFinished
                              ? 'play_again'.tr()
                              : 'coord_start_drill'.tr()),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
