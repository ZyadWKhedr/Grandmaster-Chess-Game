import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/home/presentation/pages/match_history_page.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/home_actions_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/home_stats_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/daily_puzzle_preview.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/flat_home_card.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/pages/puzzle_screen.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/pages/puzzles_hub_screen.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_streak_provider.dart';

class HomeEngagementGrid extends ConsumerWidget {
  const HomeEngagementGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(chessGameProvider);
    final stats = ref.watch(homeStatsProvider);
    final streak = ref.watch(puzzleStreakProvider);
    final actions = ref.read(homeActionsProvider);

    final hasActiveGame = gameState.moveRecords.isNotEmpty &&
        (gameState.status == GameStatus.ongoing ||
            gameState.status == GameStatus.check);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: _DailyPuzzleCard(
              streak: streak,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => streak.isTodaySolved
                      ? const PuzzlesHubScreen()
                      : const PuzzleScreen(),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: _HistoryOrResumeCard(
              hasActiveGame: hasActiveGame,
              moveCount: gameState.moveRecords.length,
              stats: stats,
              onResumeTap: () => actions.resumeGame(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyPuzzleCard extends StatelessWidget {
  final PuzzleStreakState streak;
  final VoidCallback onTap;

  const _DailyPuzzleCard({required this.streak, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final streakText = streak.currentStreak > 0
        ? '🔥 ${'day_streak_count'.tr(namedArgs: {'count': '${streak.currentStreak}'})}'
        : 'start_streak'.tr();

    return FlatHomeCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              MiniPuzzleBoard(size: 38.w),
              SizedBox(width: 6.w),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: streak.isTodaySolved
                        ? Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryCta.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 11.sp,
                                  color: colors.primaryCta,
                                ),
                                SizedBox(width: 3.w),
                                Text(
                                  'solved'.tr(),
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w700,
                                    color: colors.primaryCta,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 7.w,
                              vertical: 3.h,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accentGold.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                            child: Text(
                              streakText,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                color: colors.accentGold,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            'daily_puzzle'.tr(),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            streak.currentStreak > 0 ? streakText : 'tactical_practice'.tr(),
            style: TextStyle(
              fontSize: 11.sp,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryOrResumeCard extends StatelessWidget {
  final bool hasActiveGame;
  final int moveCount;
  final HomeStats stats;
  final VoidCallback onResumeTap;

  const _HistoryOrResumeCard({
    required this.hasActiveGame,
    required this.moveCount,
    required this.stats,
    required this.onResumeTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return FlatHomeCard(
      onTap: hasActiveGame
          ? onResumeTap
          : () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MatchHistoryPage()),
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38.w,
            height: 38.w,
            decoration: BoxDecoration(
              color: colors.surfaceHighlight,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              hasActiveGame
                  ? Icons.play_arrow_rounded
                  : Icons.bar_chart_rounded,
              color: hasActiveGame ? colors.primaryCta : colors.accentGold,
              size: 22.sp,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            hasActiveGame ? 'resume_game'.tr() : 'match_history'.tr(),
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            hasActiveGame
                ? 'puzzles_count'.tr(namedArgs: {'count': '$moveCount'})
                : 'wdl_summary'.tr(namedArgs: {
                    'wins': '${stats.wins}',
                    'draws': '${stats.draws}',
                    'losses': '${stats.losses}',
                  }),
            style: TextStyle(
              fontSize: 11.sp,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
