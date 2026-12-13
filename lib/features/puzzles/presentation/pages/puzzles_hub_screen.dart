import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_ad_dock.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/pages/puzzle_screen.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_streak_provider.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/daily_puzzle_highlight_card.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/offline_library_list.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/puzzle_filter_chips.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/puzzle_stats_banner.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/solved_history_list.dart';

class PuzzlesHubScreen extends ConsumerStatefulWidget {
  const PuzzlesHubScreen({super.key});

  @override
  ConsumerState<PuzzlesHubScreen> createState() => _PuzzlesHubScreenState();
}

class _PuzzlesHubScreenState extends ConsumerState<PuzzlesHubScreen> {
  PuzzleFilter _filter = PuzzleFilter.all;

  void _openPuzzle(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final streak = ref.watch(puzzleStreakProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: colors.backgroundPrimary,
          appBar: AppBar(
            backgroundColor: colors.backgroundPrimary,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Text(
              'puzzles_title'.tr(),
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: Icon(Icons.shuffle_rounded, size: 22.sp),
                color: colors.primaryCta,
                tooltip: 'Random Practice',
                onPressed: () =>
                    _openPuzzle(const PuzzleScreen(startPractice: true)),
              ),
            ],
          ),
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 6.h),
                  PuzzleStatsBanner(streak: streak),
                  SizedBox(height: 12.h),
                  DailyPuzzleHighlightCard(
                    isTodaySolved: streak.isTodaySolved,
                    onPlayDaily: () => _openPuzzle(const PuzzleScreen()),
                  ),
                  SizedBox(height: 14.h),
                  TabBar(
                    labelColor: colors.primaryCta,
                    unselectedLabelColor: colors.textSecondary,
                    indicatorColor: colors.primaryCta,
                    dividerColor: colors.borderHairline,
                    labelStyle: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: [
                      Tab(text: 'offline_library'.tr()),
                      Tab(text: 'solved_history'.tr()),
                    ],
                  ),
                  SizedBox(height: 10.h),
                  PuzzleFilterChips(
                    selected: _filter,
                    onSelected: (f) => setState(() => _filter = f),
                  ),
                  SizedBox(height: 10.h),
                  Expanded(
                    child: TabBarView(
                      children: [
                        OfflineLibraryList(
                          filter: _filter,
                          onPuzzleTap: (p) =>
                              _openPuzzle(PuzzleScreen(initialPuzzle: p)),
                        ),
                        SolvedHistoryList(
                          history: streak.solvedHistory,
                          onReplay: (item) => _openPuzzle(
                            PuzzleScreen(initialPuzzleId: item.puzzleId),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const HomeAdDock(),
        ),
      ),
    );
  }
}
