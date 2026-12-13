import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/responsive_scaffold_body.dart';
import '../../../home/presentation/widgets/home_ad_dock.dart';
import '../../../puzzles/data/repositories/puzzle_repository_impl.dart';
import '../../../puzzles/domain/entities/chess_puzzle.dart';
import '../../../puzzles/presentation/pages/puzzle_screen.dart';
import '../widgets/learn_hub_widgets.dart';
import 'chess_basics_screen.dart';
import 'coordinate_trainer_screen.dart';
import 'opening_studies_catalog_screen.dart';

class LearnHubScreen extends ConsumerWidget {
  const LearnHubScreen({super.key});

  void _openThemePractice(
    BuildContext context,
    List<ChessPuzzle> puzzles,
    String themeFilter,
  ) {
    final matching = puzzles
        .where(
          (p) => p.themes.any(
            (t) => t.toLowerCase().contains(themeFilter.toLowerCase()),
          ),
        )
        .toList();
    final chosen = matching.isNotEmpty
        ? matching.first
        : (puzzles.isNotEmpty ? puzzles.first : null);
    if (chosen == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            PuzzleScreen(initialPuzzle: chosen, startPractice: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final offlineAsync = ref.watch(offlinePuzzlesProvider);
    final puzzles = offlineAsync.value ?? const <ChessPuzzle>[];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: c.backgroundPrimary,
          elevation: 0,
          foregroundColor: c.textPrimary,
          title: Text(
            'explore_learn'.tr(),
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ),
        body: ResponsiveScaffoldBody(
          child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            LearnSectionLabel('fundamentals_and_vision'.tr()),
            LearnMenuCard(
              children: [
                LearnMenuRow(
                  icon: Icons.school_outlined,
                  iconBg: c.primaryCta,
                  title: 'chess_basics'.tr(),
                  subtitle: 'chess_basics_sub'.tr(),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ChessBasicsScreen(),
                    ),
                  ),
                ),
                Divider(height: 0.5, indent: 56, color: c.borderHairline),
                LearnMenuRow(
                  icon: Icons.grid_on_rounded,
                  iconBg: c.accentGold,
                  title: 'coordinate_training'.tr(),
                  subtitle: 'coordinate_training_sub'.tr(),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CoordinateTrainerScreen(),
                    ),
                  ),
                ),
                Divider(height: 0.5, indent: 56, color: c.borderHairline),
                LearnMenuRow(
                  icon: Icons.menu_book_outlined,
                  iconBg: Colors.indigo,
                  title: 'opening_studies'.tr(),
                  subtitle: 'opening_studies_sub'.tr(),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const OpeningStudiesCatalogScreen(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LearnSectionLabel('tactical_practice'.tr()),
            LearnMenuCard(
              children: [
                for (final item in const [
                  ('tactic_pins', 'pin', Icons.push_pin_outlined),
                  ('tactic_forks', 'fork', Icons.call_split_rounded),
                  ('tactic_skewers', 'skewer', Icons.trending_flat_rounded),
                  ('tactic_back_rank_mates', 'backRank', Icons.looks_one_outlined),
                  ('tactic_endgames', 'endgame', Icons.hourglass_bottom_rounded),
                ]) ...[
                  if (item.$1 != 'tactic_pins')
                    Divider(height: 0.5, indent: 56, color: c.borderHairline),
                  LearnMenuRow(
                    icon: item.$3,
                    iconBg: c.primaryCta,
                    title: item.$1.tr(),
                    subtitle: 'interactive_tactical_drills'.tr(),
                    onTap: () => _openThemePractice(context, puzzles, item.$2),
                  ),
                ],
              ],
            ),
          ],
        ),
        ),
        bottomNavigationBar: const HomeAdDock(),
      ),
    );
  }
}
