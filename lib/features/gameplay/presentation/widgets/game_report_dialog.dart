import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move_record.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/domain/services/game_analyzer_service.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/mistake_review_dialog.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/player_report_section.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/report_action_buttons.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/game_report/report_dialog_header.dart';

class GameReportDialog extends StatefulWidget {
  final List<MoveRecord> moveRecords;
  final bool isVsAi;
  final PieceColor playerColor;
  final MatchOutcome outcome;
  final String title;
  final String subtitle;
  final VoidCallback? onRematch;
  final VoidCallback? onHome;

  const GameReportDialog({
    super.key,
    required this.moveRecords,
    required this.isVsAi,
    required this.playerColor,
    this.outcome = MatchOutcome.draw,
    this.title = 'Match Report',
    this.subtitle = 'Game Review',
    this.onRematch,
    this.onHome,
  });

  static void show(
    BuildContext context, {
    required List<MoveRecord> moveRecords,
    required bool isVsAi,
    required PieceColor playerColor,
    MatchOutcome outcome = MatchOutcome.draw,
    String title = 'Match Report',
    String subtitle = 'Game Review',
    VoidCallback? onRematch,
    VoidCallback? onHome,
  }) {
    showDialog<void>(
      context: context,
      builder: (_) => GameReportDialog(
        moveRecords: moveRecords,
        isVsAi: isVsAi,
        playerColor: playerColor,
        outcome: outcome,
        title: title,
        subtitle: subtitle,
        onRematch: onRematch,
        onHome: onHome,
      ),
    );
  }

  @override
  State<GameReportDialog> createState() => _GameReportDialogState();
}

class _GameReportDialogState extends State<GameReportDialog>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.isVsAi ? 1 : 2,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<MoveRecord> _recordsFor(PieceColor color) =>
      widget.moveRecords.where((r) => r.player == color).toList();

  int _count(List<MoveRecord> records, MoveQuality q) =>
      records.where((r) => r.quality == q).length;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tabs = widget.isVsAi
        ? const [Tab(text: 'You')]
        : const [Tab(text: 'White'), Tab(text: 'Black')];
    final colorsList = widget.isVsAi
        ? [widget.playerColor]
        : [PieceColor.white, PieceColor.black];

    final reviewRecords = widget.isVsAi
        ? _recordsFor(widget.playerColor)
        : widget.moveRecords;
    final mistakes = GameAnalyzerService.extractMistakes(reviewRecords);

    return Dialog(
      backgroundColor: colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.r),
        side: BorderSide(color: colors.borderHairline, width: 1),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 420.w, maxHeight: 540.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ReportDialogHeader(
              outcome: widget.outcome,
              title: widget.title,
              subtitle: widget.subtitle,
              showTabs: !widget.isVsAi,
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
              onPrimaryTap: () {
                if (mistakes.isNotEmpty) {
                  MistakeReviewDialog.show(context, mistakes);
                } else {
                  Navigator.pop(context);
                  widget.onRematch?.call();
                }
              },
              onRematch: () {
                Navigator.pop(context);
                widget.onRematch?.call();
              },
              onHome: () {
                Navigator.pop(context);
                widget.onHome?.call();
              },
            ),
          ],
        ),
      ),
    );
  }
}
