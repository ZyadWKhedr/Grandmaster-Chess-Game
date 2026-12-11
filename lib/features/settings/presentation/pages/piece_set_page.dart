import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/extensions/piece_symbol.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/settings/domain/entities/board_theme.dart';
import 'package:grandmaster_chess/features/settings/domain/entities/piece_set_option.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/widgets/board_theme_preview_card.dart';

class PieceSetPage extends ConsumerWidget {
  const PieceSetPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appearance = ref.watch(boardAppearanceProvider);
    final notifier = ref.read(boardAppearanceProvider.notifier);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          title: Text('piece_set'.tr()),
          centerTitle: true,
        ),
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BoardThemePreviewCard(
                  boardTheme: appearance.boardTheme,
                  pieceSetId: appearance.selectedPieceSetId,
                ),
                SizedBox(height: 20.h),
                Expanded(
                  child: GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12.w,
                      mainAxisSpacing: 12.h,
                      childAspectRatio: 1.05,
                    ),
                    itemCount: PieceSets.all.length,
                    itemBuilder: (_, index) {
                      final set = PieceSets.all[index];
                      final isSelected =
                          set.id == appearance.selectedPieceSetId;
                      return _PieceSetGridCard(
                        pieceSet: set,
                        boardTheme: appearance.boardTheme,
                        isSelected: isSelected,
                        onTap: () => notifier.selectPieceSet(set.id),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PieceSetGridCard extends StatelessWidget {
  final PieceSetOption pieceSet;
  final BoardTheme boardTheme;
  final bool isSelected;
  final VoidCallback onTap;

  const _PieceSetGridCard({
    required this.pieceSet,
    required this.boardTheme,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: colors.surfaceElevated,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? colors.primaryCta : colors.borderHairline,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.r),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            color: boardTheme.lightSquare,
                            alignment: Alignment.center,
                            child: const Piece(
                              type: PieceType.knight,
                              color: PieceColor.white,
                            ).render(
                              fontSize: 40.sp,
                              pieceSetId: pieceSet.id,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            color: boardTheme.darkSquare,
                            alignment: Alignment.center,
                            child: const Piece(
                              type: PieceType.king,
                              color: PieceColor.black,
                            ).render(
                              fontSize: 40.sp,
                              pieceSetId: pieceSet.id,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        width: 22.w,
                        height: 22.w,
                        decoration: BoxDecoration(
                          color: colors.primaryCta,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 14.sp,
                          color: colors.textOnPrimary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'piece_set_${pieceSet.id}'.tr(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? colors.textPrimary : colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
