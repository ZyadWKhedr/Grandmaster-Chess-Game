import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/core/services/rewarded_ad_service.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/hint_quota_provider.dart';

class HintRewardDialog {
  const HintRewardDialog._();

  static Future<bool> consumeOrPromptReward(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final quota = ref.read(hintQuotaProvider.notifier);
    if (quota.tryConsumeHint()) return true;

    final colors = context.appColors;
    final watch = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surfaceElevated,
        icon: Icon(
          Icons.lightbulb_outline_rounded,
          color: colors.accentGold,
          size: 32,
        ),
        title: Text(
          'out_of_hints_title'.tr(),
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'out_of_hints_body'.tr(),
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryCta,
              foregroundColor: colors.textOnPrimary,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
            label: Text('watch_ad_plus_2'.tr()),
          ),
        ],
      ),
    );

    if (watch != true || !context.mounted) return false;

    final earned = await ref.read(rewardedAdServiceProvider).showRewardedAd();
    if (!context.mounted) return false;

    if (earned) {
      await quota.grantRewardedHints(count: HintQuotaNotifier.rewardedHintBonus);
      return quota.tryConsumeHint();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('ad_not_ready'.tr())),
    );
    return false;
  }
}
