import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/widgets/captured_pieces_strip.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_reaction.dart';

class OnlinePlayerStrip extends StatelessWidget {
  final String name;
  final int rating;
  final bool isTurn;
  final bool isOnline;
  final Duration? remainingTime;
  final List<Piece> captured;
  final int materialAdvantage;
  final String? reactionId;

  const OnlinePlayerStrip({
    super.key,
    required this.name,
    required this.rating,
    required this.isTurn,
    required this.isOnline,
    required this.remainingTime,
    required this.captured,
    required this.materialAdvantage,
    this.reactionId,
  });

  String _formatDuration(Duration? d) {
    if (d == null) return '--:--';
    final totalSec = d.inSeconds.clamp(0, 99999);
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isLowTime =
        remainingTime != null && remainingTime!.inSeconds <= 20 && isTurn;
    final reaction =
        reactionId != null ? OnlineReaction.byId(reactionId!) : null;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(10.r),
              border: Border.all(
                color: isTurn ? colors.primaryCta : colors.borderHairline,
                width: isTurn ? 1.5 : 1,
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.person_rounded,
                    color: colors.textSecondary, size: 20.sp),
                Positioned(
                  right: 3,
                  bottom: 3,
                  child: Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: isOnline ? colors.primaryCta : colors.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.bold,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      '($rating)',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                SizedBox(
                  height: 20.h,
                  child: CapturedPiecesStrip(
                    captured: captured,
                    materialAdvantage: materialAdvantage,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: isLowTime
                  ? colors.danger.withValues(alpha: 0.16)
                  : isTurn
                      ? colors.primaryCta.withValues(alpha: 0.16)
                      : colors.surfaceElevated,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: isLowTime
                    ? colors.danger
                    : isTurn
                        ? colors.primaryCta
                        : colors.borderHairline,
              ),
            ),
            child: Text(
              _formatDuration(remainingTime),
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: isLowTime
                    ? colors.danger
                    : isTurn
                        ? colors.primaryCta
                        : colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
          if (reaction != null)
            Padding(
              padding: EdgeInsets.only(top: 6.h, left: 44.w),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: colors.accentGold, width: 1.2),
                ),
                child: Text(
                  '${reaction.emoji} ${reaction.translationKey.tr()}',
                  style: TextStyle(
                    fontSize: 12.5.sp,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
