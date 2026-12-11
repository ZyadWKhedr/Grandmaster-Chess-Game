import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';
import 'package:grandmaster_chess/features/lan/presentation/providers/lan_match_provider.dart';
import 'package:grandmaster_chess/features/lan/presentation/widgets/lan_waiting_card.dart';

class LanHostTab extends ConsumerStatefulWidget {
  const LanHostTab({super.key});

  @override
  ConsumerState<LanHostTab> createState() => _LanHostTabState();
}

class _LanHostTabState extends ConsumerState<LanHostTab> {
  int _timeMinutes = 10;
  SidePreference _side = SidePreference.white;

  static const _timeOptions = [0, 5, 10, 15, 30];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lanState = ref.watch(lanMatchProvider);
    final notifier = ref.read(lanMatchProvider.notifier);
    final isHosting = lanState.status == LanLobbyStatus.hosting;

    if (isHosting) {
      final joinCode = '${lanState.hostIp ?? '...'}:${lanState.hostPort ?? 0}';
      return LanWaitingCard(
        joinCode: joinCode,
        onCancel: notifier.leaveSession,
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Time Control',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: _timeOptions.map((mins) {
              final selected = mins == _timeMinutes;
              return _ChipButton(
                label: mins == 0 ? 'No Limit' : '$mins min',
                selected: selected,
                onTap: () => setState(() => _timeMinutes = mins),
              );
            }).toList(),
          ),
          SizedBox(height: 18.h),
          Text(
            'Play As',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            children: SidePreference.values.map((s) {
              final label = switch (s) {
                SidePreference.white => 'White',
                SidePreference.black => 'Black',
                SidePreference.random => 'Random',
              };
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: s == SidePreference.random ? 0 : 8.w,
                  ),
                  child: _ChipButton(
                    label: label,
                    selected: _side == s,
                    onTap: () => setState(() => _side = s),
                  ),
                ),
              );
            }).toList(),
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryCta,
              foregroundColor: colors.textOnPrimary,
              elevation: 0,
              padding: EdgeInsets.symmetric(vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
            onPressed: () => notifier.createRoom(
              hostName: 'Grandmaster Host',
              side: _side,
              timeMinutes: _timeMinutes,
            ),
            child: Text(
              'Create Room',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChipButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.primaryCta : colors.surfaceElevated,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: selected ? colors.primaryCta : colors.borderHairline,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w700,
            color: selected ? colors.textOnPrimary : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
