import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/home_actions_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/bot_config_sheet.dart';
import 'package:grandmaster_chess/features/lan/presentation/pages/hotspot_lobby_screen.dart';
import 'package:grandmaster_chess/features/online/presentation/pages/online_lobby_screen.dart';

class HomeActionsSection extends ConsumerWidget {
  const HomeActionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(botSelectionProvider);
    final actions = ref.read(homeActionsProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PrimaryComputerButton(
            selection: selection,
            onPlayTap: () => actions.startAiGame(context, selection),
            onConfigTap: () => BotConfigSheet.show(context),
          ),
          SizedBox(height: 12.h),
          _SecondaryActionButton(
            icon: Icons.public_rounded,
            label: 'play_online'.tr(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OnlineLobbyScreen()),
            ),
          ),
          SizedBox(height: 10.h),
          _SecondaryActionButton(
            icon: Icons.people_alt_rounded,
            label: 'pass_and_play_two'.tr(),
            onTap: () => actions.startLocalGame(context),
          ),
          SizedBox(height: 10.h),
          _SecondaryActionButton(
            icon: Icons.wifi_tethering_rounded,
            label: 'hotspot_wifi_two'.tr(),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HotspotLobbyScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryComputerButton extends StatelessWidget {
  final BotSelectionState selection;
  final VoidCallback onPlayTap;
  final VoidCallback onConfigTap;

  const _PrimaryComputerButton({
    required this.selection,
    required this.onPlayTap,
    required this.onConfigTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.primaryCta,
        borderRadius: BorderRadius.circular(16.r),
        border: Border(
          bottom: BorderSide(color: colors.primaryCtaShadow, width: 3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          onTap: onPlayTap,
          borderRadius: BorderRadius.circular(16.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 16.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'play_vs_computer'.tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17.sp,
                          fontWeight: FontWeight.w800,
                          color: colors.textOnPrimary,
                        ),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        selection.subtitleText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: colors.textOnPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 10.w),
                Material(
                  color: Colors.black.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20.r),
                  child: InkWell(
                    onTap: onConfigTap,
                    borderRadius: BorderRadius.circular(20.r),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 6.h,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            selection.sideLabel,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: colors.textOnPrimary,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 16.sp,
                            color: colors.textOnPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SecondaryActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Material(
      color: colors.surfaceElevated,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 14.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: colors.borderHairline, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20.sp, color: colors.textPrimary),
              SizedBox(width: 10.w),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
