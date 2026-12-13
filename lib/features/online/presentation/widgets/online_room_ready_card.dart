import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:share_plus/share_plus.dart';

class OnlineRoomReadyCard extends StatefulWidget {
  final String roomCode;
  final VoidCallback onCancel;

  const OnlineRoomReadyCard({
    super.key,
    required this.roomCode,
    required this.onCancel,
  });

  @override
  State<OnlineRoomReadyCard> createState() => _OnlineRoomReadyCardState();
}

class _OnlineRoomReadyCardState extends State<OnlineRoomReadyCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  String get _formatted {
    final raw = widget.roomCode.replaceAll('-', '').toUpperCase();
    if (raw.length != 6) return raw;
    return '${raw.substring(0, 3)}-${raw.substring(3)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.primaryCta, width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              FadeTransition(
                opacity: Tween<double>(begin: 0.35, end: 1.0).animate(_pulse),
                child: Container(
                  width: 9.w,
                  height: 9.w,
                  decoration: BoxDecoration(
                    color: colors.primaryCta,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'room_ready'.tr(),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: widget.onCancel,
                child: Text(
                  'cancel'.tr(),
                  style: TextStyle(color: colors.danger, fontSize: 12.5.sp),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              decoration: BoxDecoration(
                color: colors.surfaceHighlight,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: colors.borderHairline),
              ),
              child: Center(
                child: Text(
                  _formatted,
                  style: TextStyle(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.w800,
                    fontFamily: 'monospace',
                    letterSpacing: 3,
                    color: colors.accentGold,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _formatted));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('copied'.tr())),
                    );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: Text('copy'.tr()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.textPrimary,
                    side: BorderSide(color: colors.borderHairline),
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => SharePlus.instance.share(
                    ShareParams(
                      text: 'online_share_room_text'.tr(args: [_formatted]),
                    ),
                  ),
                  icon: const Icon(Icons.share_rounded, size: 17),
                  label: Text('share_invite'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primaryCta,
                    foregroundColor: colors.textOnPrimary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'waiting_for_friend'.tr(),
            style: TextStyle(
              fontSize: 12.sp,
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
