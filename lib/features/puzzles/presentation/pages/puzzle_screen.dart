import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/hint_reward_dialog.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/hint_quota_provider.dart';
import 'package:grandmaster_chess/features/puzzles/domain/entities/chess_puzzle.dart';
import 'package:grandmaster_chess/features/puzzles/domain/services/puzzle_share_service.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/pages/puzzles_hub_screen.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_notifier.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/puzzle_board_view.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/puzzle_bottom_bar.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/puzzle_status_banner.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/widgets/puzzle_top_bar.dart';

class PuzzleScreen extends ConsumerStatefulWidget {
  final String? initialPuzzleId;
  final ChessPuzzle? initialPuzzle;
  final bool startPractice;

  const PuzzleScreen({
    super.key,
    this.initialPuzzleId,
    this.initialPuzzle,
    this.startPractice = false,
  });

  @override
  ConsumerState<PuzzleScreen> createState() => _PuzzleScreenState();
}

class _PuzzleScreenState extends ConsumerState<PuzzleScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notifier = ref.read(puzzleProvider.notifier);
      if (widget.initialPuzzle != null) {
        notifier.loadSpecificPuzzle(widget.initialPuzzle!);
      } else if (widget.initialPuzzleId != null) {
        notifier.loadPuzzleById(widget.initialPuzzleId!);
      } else if (widget.startPractice) {
        notifier.loadNextOfflinePractice();
      } else {
        notifier.loadDailyPuzzle();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(puzzleProvider);
    final notifier = ref.read(puzzleProvider.notifier);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final puzzle = state.puzzle;

    void share() {
      if (puzzle != null) {
        ref.read(puzzleShareProvider).sharePuzzle(puzzle);
      }
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: PuzzleTopBar(
          state: state,
          onShare: puzzle != null ? share : null,
          onOpenHub: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const PuzzlesHubScreen()),
          ),
        ),
        body: Column(
          children: [
            PuzzleStatusBanner(
              state: state,
              onTryAgain: notifier.retryWrongMove,
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: state.status == PuzzlePlayStatus.loading
                      ? CircularProgressIndicator(color: colors.primaryCta)
                      : const PuzzleBoardView(),
                ),
              ),
            ),
            PuzzleBottomBar(
              isSolved: state.status == PuzzlePlayStatus.solved,
              hintLabel: '${'hint'.tr()} (${ref.watch(hintQuotaProvider)})',
              onHint: () async {
                if (await HintRewardDialog.consumeOrPromptReward(
                    context, ref)) {
                  notifier.requestHint();
                }
              },
              onRetry: notifier.resetPuzzle,
              onNextPractice: notifier.loadNextOfflinePractice,
              onShare: puzzle != null ? share : null,
            ),
          ],
        ),
      ),
    );
  }
}
