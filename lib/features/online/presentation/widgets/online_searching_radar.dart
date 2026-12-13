import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';

class OnlineSearchingRadar extends StatefulWidget {
  final OnlineTimeControl timeControl;
  final int elapsedSeconds;
  final VoidCallback onCancel;

  const OnlineSearchingRadar({
    super.key,
    required this.timeControl,
    required this.elapsedSeconds,
    required this.onCancel,
  });

  @override
  State<OnlineSearchingRadar> createState() => _OnlineSearchingRadarState();
}

class _OnlineSearchingRadarState extends State<OnlineSearchingRadar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formatElapsed(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: colors.borderHairline),
      ),
      child: Column(
        children: [
          SizedBox(
            width: 68.w,
            height: 68.w,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _controller,
                  builder: (_, __) {
                    final scale = 0.7 + (_controller.value * 0.6);
                    final alpha = (1.0 - _controller.value) * 0.45;
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 60.w,
                        height: 60.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.primaryCta.withValues(alpha: alpha),
                        ),
                      ),
                    );
                  },
                ),
                CircleAvatar(
                  radius: 22.r,
                  backgroundColor: colors.primaryCta,
                  child: Icon(
                    Icons.radar_rounded,
                    color: colors.textOnPrimary,
                    size: 24.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'searching_opponent'.tr(),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: colors.surfaceHighlight,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '${widget.timeControl.label} ${widget.timeControl.categoryKey.tr()}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  _formatElapsed(widget.elapsedSeconds),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: colors.primaryCta,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 14.h),
          OutlinedButton(
            onPressed: widget.onCancel,
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.danger,
              side: BorderSide(color: colors.danger),
              minimumSize: Size(150.w, 40.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Text('cancel'.tr()),
          ),
        ],
      ),
    );
  }
}
