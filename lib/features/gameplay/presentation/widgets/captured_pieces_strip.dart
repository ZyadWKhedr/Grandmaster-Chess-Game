import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/extensions/piece_symbol.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';

class CapturedPiecesStrip extends ConsumerWidget {
  final List<Piece> captured;
  final int materialAdvantage;

  const CapturedPiecesStrip({
    super.key,
    required this.captured,
    this.materialAdvantage = 0,
  });

  static int pieceValue(PieceType type) {
    return switch (type) {
      PieceType.pawn => 1,
      PieceType.knight => 3,
      PieceType.bishop => 3,
      PieceType.rook => 5,
      PieceType.queen => 9,
      PieceType.king => 0,
    };
  }

  static int totalValue(List<Piece> pieces) =>
      pieces.fold<int>(0, (sum, p) => sum + pieceValue(p.type));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final pieceSetId = ref.watch(
      boardAppearanceProvider.select((s) => s.selectedPieceSetId),
    );
    final sorted = [...captured]
      ..sort((a, b) => pieceValue(a.type).compareTo(pieceValue(b.type)));

    // Group by piece type to overlap duplicates tightly
    final grouped = <PieceType, List<Piece>>{};
    for (final p in sorted) {
      grouped.putIfAbsent(p.type, () => []).add(p);
    }

    return SizedBox(
      height: 22.h,
      child: Row(
        children: [
          if (sorted.isEmpty && materialAdvantage <= 0)
            Text(
              'no_captures'.tr(),
              style: TextStyle(
                fontSize: 11.sp,
                color: colors.textSecondary.withValues(alpha: 0.5),
              ),
            )
          else if (sorted.isNotEmpty)
            Flexible(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: grouped.values.map((group) {
                    return Padding(
                      padding: EdgeInsets.only(right: 4.w),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(group.length, (i) {
                          return Align(
                            widthFactor: i == group.length - 1 ? 1.0 : 0.65,
                            child: group[i].render(
                              fontSize: 16.sp,
                              pieceSetId: pieceSetId,
                            ),
                          );
                        }),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          if (materialAdvantage > 0) ...[
            if (sorted.isNotEmpty) SizedBox(width: 4.w),
            Text(
              '+$materialAdvantage',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
