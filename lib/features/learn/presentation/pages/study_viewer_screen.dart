import 'dart:convert';

import 'package:chess/chess.dart' as ch;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../settings/presentation/providers/board_appearance_provider.dart';
import '../widgets/static_chess_board_grid.dart';
import '../widgets/study_arrow_painter.dart';

class StudyViewerScreen extends ConsumerStatefulWidget {
  const StudyViewerScreen({super.key});

  @override
  ConsumerState<StudyViewerScreen> createState() => _StudyViewerScreenState();
}

class _StudyViewerScreenState extends ConsumerState<StudyViewerScreen> {
  List<dynamic> _studies = const [];
  int _studyIdx = 0;
  int _chapterIdx = 0;
  int _stepIdx = 0;

  @override
  void initState() {
    super.initState();
    _loadStudies();
  }

  Future<void> _loadStudies() async {
    final raw = await rootBundle.loadString(
      'assets/studies/curated_studies.json',
    );
    if (!mounted) return;
    setState(() => _studies = jsonDecode(raw) as List<dynamic>);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (_studies.isEmpty) {
      return Scaffold(
        backgroundColor: c.backgroundPrimary,
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final study = _studies[_studyIdx] as Map<String, dynamic>;
    final chapters = study['chapters'] as List<dynamic>;
    final chapter = chapters[_chapterIdx] as Map<String, dynamic>;
    final steps = chapter['steps'] as List<dynamic>;
    final game = ch.Chess();
    for (int i = 0; i < _stepIdx && i < steps.length; i++) {
      final uci = (steps[i] as Map<String, dynamic>)['uci'] as String;
      game.move({'from': uci.substring(0, 2), 'to': uci.substring(2, 4)});
    }
    final currentStep = _stepIdx > 0
        ? steps[_stepIdx - 1] as Map<String, dynamic>
        : null;
    final nextUci = _stepIdx < steps.length
        ? (steps[_stepIdx] as Map<String, dynamic>)['uci'] as String
        : null;
    final appearance = ref.watch(boardAppearanceProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: c.backgroundPrimary,
          elevation: 0,
          foregroundColor: c.textPrimary,
          title: Text(
            study['title'] as String,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _studies.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ChoiceChip(
                      label: Text((_studies[i] as Map)['title'] as String),
                      selected: i == _studyIdx,
                      selectedColor: c.primaryCta,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: i == _studyIdx ? c.textOnPrimary : c.textPrimary,
                      ),
                      onSelected: (_) => setState(() {
                        _studyIdx = i;
                        _chapterIdx = 0;
                        _stepIdx = 0;
                      }),
                    ),
                  ),
                ),
                if (chapters.length > 1) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: chapters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (_, i) => ActionChip(
                        label: Text(
                          (chapters[i] as Map<String, dynamic>)['title']
                              as String,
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
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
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
                    currentStep != null
                        ? '${currentStep['san']}: ${currentStep['comment']}'
                        : 'Tap Next to walk through ${chapter['title']} with coach commentary.',
                    style: TextStyle(fontSize: 13, color: c.textPrimary),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _stepIdx > 0 ? () => setState(() => _stepIdx--) : null,
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Back'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.primaryCta,
                          foregroundColor: c.textOnPrimary,
                        ),
                        onPressed: _stepIdx < steps.length ? () => setState(() => _stepIdx++) : null,
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Next'),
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
