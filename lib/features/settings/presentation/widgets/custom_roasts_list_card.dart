import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/ai/presentation/providers/bot_roast_provider.dart';

class CustomRoastsListCard extends StatelessWidget {
  final List<CustomRoast> roasts;
  final ValueChanged<int> onDelete;

  const CustomRoastsListCard({
    super.key,
    required this.roasts,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    if (roasts.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 28.h),
        child: Center(
          child: Text(
            'no_custom_roasts'.tr(),
            style: TextStyle(fontSize: 14.sp, color: colors.textSecondary),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderHairline, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: roasts.length,
        separatorBuilder: (_, __) => Divider(
          height: 0.5,
          thickness: 0.5,
          indent: 16.w,
          color: colors.borderHairline,
        ),
        itemBuilder: (_, index) {
          final r = roasts[index];
          final tag = r.showInAllLanguages
              ? 'all_languages_tag'.tr()
              : r.languageCode.toUpperCase();
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '"${r.text}"',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 7.w,
                    vertical: 3.h,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surfaceHighlight,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(color: colors.borderHairline, width: 1),
                  ),
                  child: Text(
                    tag,
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                IconButton(
                  constraints: const BoxConstraints(),
                  padding: EdgeInsets.all(4.w),
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: colors.danger,
                    size: 20.sp,
                  ),
                  onPressed: () {
                    onDelete(index);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('roast_deleted'.tr()),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
