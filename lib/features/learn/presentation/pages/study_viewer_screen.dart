import 'package:chess/chess.dart' as ch;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/learn/domain/entities/opening_study.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../settings/presentation/providers/board_appearance_provider.dart';
import '../widgets/static_chess_board_grid.dart';
import '../widgets/study_arrow_painter.dart';

class StudyViewerScreen extends ConsumerStatefulWidget {
  final OpeningStudy study;

  const StudyViewerScreen({super.key, required this.study});

  @override
  ConsumerState<StudyViewerScreen> createState() => _StudyViewerScreenState();
}

class _StudyViewerScreenState extends ConsumerState<StudyViewerScreen> {
  int _chapterIdx = 0;
  int _stepIdx = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final study = widget.study;
    final chapter = study.chapters[_chapterIdx];
    final steps = chapter.steps;
    final game = chapter.fen != null
        ? ch.Chess.fromFEN(chapter.fen!)
        : ch.Chess();
    for (int i = 0; i < _stepIdx && i < steps.length; i++) {
      final uci = steps[i].uci;
      game.move({'from': uci.substring(0, 2), 'to': uci.substring(2, 4)});
    }
    final currentStep = _stepIdx > 0 ? steps[_stepIdx - 1] : null;
    final nextUci = _stepIdx < steps.length ? steps[_stepIdx].uci : null;
    final appearance = ref.watch(boardAppearanceProvider);

    final studyTitle = study.titleKey.isNotEmpty
        ? study.titleKey.tr()
        : study.title;
    final chapterTitle = chapter.titleKey.isNotEmpty
        ? chapter.titleKey.tr()
        : chapter.title;
    final commentText = currentStep != null
        ? '${currentStep.san}: ${(currentStep.commentKey.isNotEmpty ? currentStep.commentKey.tr() : currentStep.comment)}'
        : 'study_tap_next_hint'.tr(args: [chapterTitle]);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: c.backgroundPrimary,
          elevation: 0,
          foregroundColor: c.textPrimary,
          title: Text(
            '$studyTitle (${study.eco})',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                if (study.chapters.length > 1)
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: study.chapters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (_, i) {
                        final chItem = study.chapters[i];
                        final chLabel = chItem.titleKey.isNotEmpty
                            ? chItem.titleKey.tr()
                            : chItem.title;
                        return ActionChip(
                          label: Text(
                            chLabel,
                            style: TextStyle(
                              fontSize: 11,
                              color: i == _chapterIdx
                                  ? c.primaryCta
                                  : c.textSecondary,
                            ),
                          ),
                          onPressed: () => setState(() {
                            _chapterIdx = i;
                            _stepIdx = 0;
                          }),
                        );
                      },
                    ),
                  ),
                Expanded(
                  child: Center(
                    child: StaticChessBoardGrid(
                      game: game,
                      appearance: appearance,
                      overlay: CustomPaint(
                        painter: StudyArrowPainter(
                          uci: nextUci,
                          color: c.primaryCta,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.borderHairline),
                  ),
                  child: Text(
                    commentText,
                    style: TextStyle(fontSize: 13, color: c.textPrimary),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _stepIdx > 0
                            ? () => setState(() => _stepIdx--)
                            : null,
                        icon: const Icon(Icons.chevron_left),
                        label: Text('back'.tr()),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.primaryCta,
                          foregroundColor: c.textOnPrimary,
                        ),
                        onPressed: _stepIdx < steps.length
                            ? () => setState(() => _stepIdx++)
                            : null,
                        icon: const Icon(Icons.chevron_right),
                        label: Text('next'.tr()),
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
