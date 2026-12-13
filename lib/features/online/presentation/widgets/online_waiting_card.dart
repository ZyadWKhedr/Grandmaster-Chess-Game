import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:share_plus/share_plus.dart';

class OnlineWaitingCard extends StatelessWidget {
  final String? roomCode;
  final VoidCallback onCancel;

  const OnlineWaitingCard({
    super.key,
    this.roomCode,
    required this.onCancel,
  });

  String get _formattedCode {
    if (roomCode == null || roomCode!.length != 6) return roomCode ?? '';
    return '${roomCode!.substring(0, 3)}-${roomCode!.substring(3)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasCode = roomCode != null && roomCode!.isNotEmpty;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: colors.surfaceElevated,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: colors.borderHairline),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: colors.primaryCta),
              SizedBox(height: 18.h),
              Text(
                hasCode
                    ? 'waiting_for_friend'.tr()
                    : 'searching_opponent'.tr(),
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: colors.textPrimary,
                ),
              ),
              if (hasCode) ...[
                SizedBox(height: 14.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: colors.surfaceHighlight,
                    borderRadius: BorderRadius.circular(10.r),
                    border: Border.all(color: colors.borderHairline),
                  ),
                  child: Text(
                    _formattedCode,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      color: colors.accentGold,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _formattedCode));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('copied'.tr())),
                        );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: Text('copy'.tr()),
                    ),
                    SizedBox(width: 8.w),
                    TextButton.icon(
                      onPressed: () => SharePlus.instance.share(
                        ShareParams(
                          text: 'online_share_room_text'
                              .tr(args: [_formattedCode]),
                        ),
                      ),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: Text('share'.tr()),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 16.h),
              OutlinedButton(
                onPressed: onCancel,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.danger,
                  side: BorderSide(color: colors.danger),
                  minimumSize: Size(160.w, 42.h),
                ),
                child: Text('cancel'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
