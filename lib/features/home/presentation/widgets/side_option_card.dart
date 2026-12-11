import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';

class SideOptionCard extends StatelessWidget {
  final PieceColor color;
  final String label;
  final VoidCallback onTap;
  final Color backgroundColor;
  final Color textColor;

  const SideOptionCard({
    super.key,
    required this.color,
    required this.label,
    required this.onTap,
    required this.backgroundColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(16.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 24.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: Colors.grey.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildPieceIcon(context),
              SizedBox(height: 16.h),
              Text(
                label,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPieceIcon(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (color == PieceColor.white) {
      return Text(
        '♔',
        style: TextStyle(
          fontSize: 60.sp,
          color: isDark ? Colors.white : Colors.black,
        ),
      );
    }
    return Text(
      '♚',
      style: TextStyle(
        fontSize: 60.sp,
        color: Colors.black,
      ),
    );
  }
}
