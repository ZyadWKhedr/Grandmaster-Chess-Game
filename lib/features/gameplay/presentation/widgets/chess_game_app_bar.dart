import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

class ChessGameAppBar extends StatelessWidget implements PreferredSizeWidget {
  final GameState state;
  final VoidCallback onRestartPressed;
  final VoidCallback? onToggleTabletop;

  const ChessGameAppBar({
    super.key,
    required this.state,
    required this.onRestartPressed,
    this.onToggleTabletop,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    final (statusText, dotColor) = switch (state.status) {
      GameStatus.check => ('check_status'.tr(), colors.danger),
      GameStatus.checkmate => ('checkmate_reason'.tr(), colors.danger),
      GameStatus.draw => ('draw_title'.tr(), colors.accentGold),
      GameStatus.timeout => ('timeout_reason'.tr(), colors.danger),
      GameStatus.ongoing => state.isThinking
          ? ('thinking_status'.tr(), colors.accentGold)
          : (
              state.turn == PieceColor.white
                  ? 'white_turn'.tr()
                  : 'black_turn'.tr(),
              colors.primaryCta,
            ),
    };

    return AppBar(
      backgroundColor: colors.backgroundPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20.sp),
        color: colors.textPrimary,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            switch (state.gameMode) {
              GameMode.pvp => 'local_multiplayer'.tr(),
              GameMode.pva => 'solo_vs_ai'.tr(),
              GameMode.lan => 'hotspot_wifi_two'.tr(),
              GameMode.online => 'play_online'.tr(),
            },
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              fontSize: 15.sp,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7.w,
                height: 7.w,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 5.w),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
      centerTitle: true,
      actions: [
        if (state.gameMode == GameMode.pvp && onToggleTabletop != null)
          IconButton(
            icon: Icon(
              Icons.screen_rotation_alt_rounded,
              size: 21.sp,
              color: state.isTabletopMode
                  ? colors.primaryCta
                  : colors.textSecondary,
            ),
            tooltip: state.isTabletopMode
                ? 'Tabletop Mode (180°)'
                : 'Pass-Phone Auto-Flip',
            onPressed: onToggleTabletop,
          ),
        Padding(
          padding: EdgeInsets.only(right: 6.w),
          child: IconButton(
            icon: Icon(Icons.refresh_rounded, size: 24.sp),
            color: colors.textPrimary,
            tooltip: 'restart_game'.tr(),
            onPressed: onRestartPressed,
          ),
        ),
      ],
    );
  }
}
