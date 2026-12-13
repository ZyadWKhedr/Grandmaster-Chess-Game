import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/game_analyzer_service.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/match_outcome_resolver.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/pages/mistake_review_screen.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_provider.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/player_report_section.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/report_action_buttons.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/report_dialog_header.dart';

class PostGameSummarySheet extends ConsumerStatefulWidget {
  final GameState state;

  const PostGameSummarySheet({super.key, required this.state});

  static void show(BuildContext context, GameState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PostGameSummarySheet(state: state),
    );
  }

  @override
  ConsumerState<PostGameSummarySheet> createState() =>
      _PostGameSummarySheetState();
}

class _PostGameSummarySheetState extends ConsumerState<PostGameSummarySheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    final isSingleReport =
        widget.state.gameMode == GameMode.pva ||
        widget.state.gameMode == GameMode.online;
    _tabController = TabController(length: isSingleReport ? 1 : 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<MoveRecord> _recordsFor(PieceColor color) =>
      widget.state.moveRecords.where((r) => r.player == color).toList();

  int _count(List<MoveRecord> records, MoveQuality q) =>
      records.where((r) => r.quality == q).length;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final state = widget.state;
    final isVsAi = state.gameMode == GameMode.pva;
    final isOnline = state.gameMode == GameMode.online;
    final isSingleReport = isVsAi || isOnline;
    final resolved = MatchOutcomeResolver.resolve(state);

    final tabs = isSingleReport
        ? [Tab(text: 'your_report'.tr())]
        : [Tab(text: 'white_report'.tr()), Tab(text: 'black_report'.tr())];
    final colorsList = isSingleReport
        ? [state.playerColor]
        : [PieceColor.white, PieceColor.black];

    final reviewRecords = isSingleReport
        ? _recordsFor(state.playerColor)
        : state.moveRecords;
    final mistakes = GameAnalyzerService.extractMistakes(reviewRecords);

    void playAgain() {
      Navigator.pop(context);
      if (isOnline) {
        ref.read(onlineMatchProvider.notifier).offerOrAcceptRematch();
        return;
      }
      ref.read(chessGameProvider.notifier).initGame(
            state.gameMode,
            playerColor: state.playerColor,
            difficulty: state.aiDifficulty,
            maxTime: state.maxTime,
          );
    }

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border(top: BorderSide(color: colors.borderHairline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ReportDialogHeader(
              outcome: resolved.outcome,
              title: switch (resolved.outcome) {
                MatchOutcome.win => isSingleReport
                    ? 'victory_title'.tr()
                    : 'side_wins_title'.tr(
                        namedArgs: {
                          'side': resolved.winnerColor == PieceColor.white
                              ? 'white'.tr()
                              : 'black'.tr(),
                        },
                      ),
                MatchOutcome.loss => 'defeat_title'.tr(),
                MatchOutcome.draw => 'draw_title'.tr(),
              },
              subtitle: resolved.subtitle,
              showTabs: !isSingleReport,
              tabController: _tabController,
              tabs: tabs,
            ),
            Flexible(
              child: TabBarView(
                controller: _tabController,
                children: colorsList.map((c) {
                  final records = _recordsFor(c);
                  return PlayerReportSection(
                    records: records,
                    accuracy: GameAnalyzerService.computeGameAccuracy(records),
                    countBrilliant: _count(records, MoveQuality.brilliant),
                    countGood: _count(records, MoveQuality.good),
                    countInaccuracy: _count(records, MoveQuality.inaccuracy),
                    countMistake: _count(records, MoveQuality.mistake),
                    countBlunder: _count(records, MoveQuality.blunder),
                  );
                }).toList(),
              ),
            ),
            ReportActionButtons(
              hasMistakes: mistakes.isNotEmpty,
              rematchLabel: isOnline &&
                      ref.watch(onlineMatchProvider).hasOutgoingRematchOffer
                  ? 'rematch_sent'.tr()
                  : null,
              onPrimaryTap: () {
                if (mistakes.isNotEmpty) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => MistakeReviewScreen(
                        mistakes: mistakes,
                        playerColor: state.playerColor,
                      ),
                    ),
                  );
                } else {
                  playAgain();
                }
              },
              onRematch: isOnline &&
                      ref.watch(onlineMatchProvider).hasOutgoingRematchOffer
                  ? null
                  : playAgain,
              onHome: () {
                if (isOnline) {
                  ref.read(onlineMatchProvider.notifier).leaveMatch();
                }
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}
