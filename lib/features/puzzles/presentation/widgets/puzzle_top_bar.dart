import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/providers/puzzle_state.dart';

class PuzzleTopBar extends StatelessWidget implements PreferredSizeWidget {
  final PuzzleState state;
  final VoidCallback? onShare;
  final VoidCallback? onOpenHub;

  const PuzzleTopBar({
    super.key,
    required this.state,
    this.onShare,
    this.onOpenHub,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final title = state.mode == PuzzleMode.offlinePractice
        ? 'practice'.tr()
        : 'daily_puzzle'.tr();
    final rating = state.puzzle?.rating;

    return AppBar(
      backgroundColor: colors.backgroundPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20.sp),
        color: colors.textPrimary,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 17.sp,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              color: colors.textPrimary,
            ),
          ),
          if (rating != null) ...[
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
              decoration: BoxDecoration(
                color: colors.surfaceHighlight,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: colors.borderHairline, width: 1),
              ),
              child: Text(
                '$rating',
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: colors.accentGold,
                ),
              ),
            ),
          ],
        ],
      ),
      centerTitle: true,
      actions: [
        if (onOpenHub != null)
          IconButton(
            icon: Icon(Icons.library_books_outlined, size: 21.sp),
            color: colors.textPrimary,
            tooltip: 'All Puzzles',
            onPressed: onOpenHub,
          ),
        IconButton(
          icon: Icon(Icons.share_outlined, size: 22.sp),
          color: colors.textPrimary,
          tooltip: 'Share Puzzle',
          onPressed: onShare,
        ),
      ],
    );
  }
}
