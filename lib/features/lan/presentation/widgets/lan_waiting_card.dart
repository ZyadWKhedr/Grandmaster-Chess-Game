import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:qr_flutter/qr_flutter.dart';

class LanWaitingCard extends StatelessWidget {
  final String joinCode;
  final VoidCallback onCancel;

  const LanWaitingCard({
    super.key,
    required this.joinCode,
    required this.onCancel,
  });

  String _qrPayload() {
    final idx = joinCode.lastIndexOf(':');
    if (idx > 0 && idx < joinCode.length - 1) {
      final ip = joinCode.substring(0, idx).trim();
      final port = int.tryParse(joinCode.substring(idx + 1).trim());
      if (ip.isNotEmpty && port != null) {
        return jsonEncode({'ip': ip, 'port': port});
      }
    }
    return joinCode;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Container(
        padding: EdgeInsets.all(18.w),
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: colors.borderHairline, width: 1),
        ),
        child: Column(
          children: [
            SizedBox(
              width: 44.w,
              height: 44.w,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: colors.primaryCta,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              'Waiting for Opponent...',
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'Both devices must be on the same Wi-Fi or personal hotspot.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.sp, color: colors.textSecondary),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: QrImageView(
                data: _qrPayload(),
                version: QrVersions.auto,
                size: 180,
                backgroundColor: Colors.white,
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: colors.surfaceHighlight,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: colors.borderHairline, width: 1),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Join Code (Fallback IP)',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: colors.textSecondary,
                          ),
                        ),
                        Text(
                          joinCode,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.copy_rounded,
                      color: colors.primaryCta,
                      size: 20.sp,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: joinCode));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Join code copied')),
                      );
                    },
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            TextButton(
              onPressed: onCancel,
              child: Text(
                'Cancel Room',
                style: TextStyle(
                  color: colors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
