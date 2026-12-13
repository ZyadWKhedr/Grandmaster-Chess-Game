import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/resign_confirm_dialog.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/restart_game_dialog.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/move_history_widget.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/settings_page.dart';

class MatchMenuSheet extends ConsumerWidget {
  const MatchMenuSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const MatchMenuSheet(),
    );
  }

  static void showMoveHistory(BuildContext context, GameState state) {
    final colors = context.appColors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => SizedBox(
        height: 360.h,
        child: Column(
          children: [
            SizedBox(height: 12.h),
            Text(
              'Move History',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Expanded(
              child: MoveHistoryWidget(
                moveRecords: state.moveRecords,
                lastMove: state.lastMove,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final state = ref.watch(chessGameProvider);
    final notifier = ref.read(chessGameProvider.notifier);

    return Material(
      color: colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        side: BorderSide(color: colors.borderHairline, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
        child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colors.borderHairline,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 12.h),
            _MenuTile(
              icon: Icons.refresh_rounded,
              label: 'new_game'.tr(),
              onTap: () {
                Navigator.pop(context);
                RestartGameDialog.show(context, ref, state);
              },
            ),
            _MenuTile(
              icon: Icons.flag_outlined,
              label: 'resign'.tr(),
              color: colors.danger,
              onTap: () async {
                final navigator = Navigator.of(context);
                final parentCtx = navigator.context;
                navigator.pop();
                if (await ResignConfirmDialog.show(parentCtx)) {
                  notifier.resign();
                }
              },
            ),
            _MenuTile(
              icon: Icons.handshake_outlined,
              label: 'offer_draw'.tr(),
              onTap: () {
                Navigator.pop(context);
                notifier.offerDraw();
              },
            ),
            _MenuTile(
              icon: Icons.format_list_numbered_rounded,
              label: 'move_history'.tr(),
              onTap: () {
                Navigator.pop(context);
                showMoveHistory(context, state);
              },
            ),
            _MenuTile(
              icon: Icons.settings_rounded,
              label: 'settings'.tr(),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SettingsPage()),
                );
              },
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _MenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = color ?? colors.textPrimary;

    return ListTile(
      leading: Icon(icon, color: tint, size: 22.sp),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15.sp,
          fontWeight: FontWeight.w600,
          color: tint,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      onTap: onTap,
    );
  }
}
