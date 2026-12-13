import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/hint_reward_dialog.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/hint_quota_provider.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/match_menu_sheet.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/post_game_summary_sheet.dart';

class MatchBottomToolbar extends ConsumerWidget {
  const MatchBottomToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final state = ref.watch(chessGameProvider);
    final notifier = ref.read(chessGameProvider.notifier);
    final canUndo = notifier.canUndo;
    final isGameOver = state.status == GameStatus.checkmate ||
        state.status == GameStatus.draw ||
        state.status == GameStatus.timeout;

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        border: Border(
          top: BorderSide(color: colors.borderHairline, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
          child: Row(
            children: [
              _ToolbarAction(
                icon: Icons.menu_rounded,
                label: 'menu'.tr(),
                onTap: () => MatchMenuSheet.show(context),
              ),
              if (isGameOver)
                _ToolbarAction(
                  icon: Icons.analytics_outlined,
                  label: 'summary'.tr(),
                  highlight: true,
                  onTap: () => PostGameSummarySheet.show(context, state),
                )
              else ...[
                if (state.gameMode == GameMode.pva)
                  _ToolbarAction(
                    icon: Icons.lightbulb_outline_rounded,
                    label: '${'hint'.tr()} (${ref.watch(hintQuotaProvider)})',
                    onTap: () async {
                      if (await HintRewardDialog.consumeOrPromptReward(
                          context, ref)) {
                        notifier.requestHint();
                      }
                    },
                  ),
                _ToolbarAction(
                  icon: Icons.undo_rounded,
                  label: 'undo'.tr(),
                  enabled: canUndo,
                  onTap: canUndo ? notifier.undoMove : null,
                ),
              ],
              _ToolbarAction(
                icon: Icons.swap_vert_rounded,
                label: 'flip'.tr(),
                onTap: notifier.toggleFlipBoard,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool enabled;
  final bool highlight;

  const _ToolbarAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = highlight
        ? colors.primaryCta
        : (enabled
            ? colors.textPrimary
            : colors.textSecondary.withValues(alpha: 0.4));

    return Expanded(
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10.r),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22.sp, color: tint),
              SizedBox(height: 3.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: tint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
