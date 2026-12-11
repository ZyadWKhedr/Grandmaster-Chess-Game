import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/coordinate_trainer_provider.dart';

class CoordinateStatsRow extends StatelessWidget {
  final CoordinateTrainerState state;
  const CoordinateStatsRow({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderHairline),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(label: 'coord_time'.tr(), value: '${state.remainingSeconds}s'),
          _StatItem(label: 'coord_score'.tr(), value: '${state.score}'),
          _StatItem(
            label: 'accuracy'.tr(),
            value: '${state.accuracyPercent.toStringAsFixed(0)}%',
          ),
          _StatItem(label: 'coord_best'.tr(), value: '${state.bestScore}', isGold: true),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isGold;
  const _StatItem({
    required this.label,
    required this.value,
    this.isGold = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: c.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: isGold ? c.accentGold : c.textPrimary,
          ),
        ),
      ],
    );
  }
}

class CoordinatePromptBanner extends StatelessWidget {
  final CoordinateTrainerState state;
  const CoordinatePromptBanner({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: c.surfaceHighlight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderHairline),
      ),
      child: Column(
        children: [
          Text(
            state.isRunning
                ? 'coord_tap_square'.tr()
                : (state.isFinished ? 'coord_time_up'.tr() : 'coord_ready'.tr()),
            style: TextStyle(fontSize: 12, color: c.textSecondary),
          ),
          const SizedBox(height: 2),
          Text(
            state.isFinished
                ? 'coord_final_score'.tr(args: ['${state.score}'])
                : state.targetSquare,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: state.isRunning ? c.primaryCta : c.textPrimary,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }
}
