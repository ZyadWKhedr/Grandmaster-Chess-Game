import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsVersionFooter extends StatelessWidget {
  const SettingsVersionFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 24.h),
      child: FutureBuilder<PackageInfo>(
        future: PackageInfo.fromPlatform(),
        builder: (context, snapshot) {
          final version = snapshot.data?.version ?? '2.1.0';
          final build = snapshot.data?.buildNumber ?? '4';
          return Column(
            children: [
              Text(
                'app_title'.tr(),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'version_label'.tr(
                  namedArgs: {'version': version, 'build': build},
                ),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: colors.textSecondary.withValues(alpha: 0.75),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
