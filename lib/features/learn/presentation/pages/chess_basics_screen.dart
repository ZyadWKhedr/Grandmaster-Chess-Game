import 'package:chess/chess.dart' as ch;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../settings/presentation/providers/board_appearance_provider.dart';
import '../../domain/entities/basic_drill.dart';
import '../widgets/static_chess_board_grid.dart';

class ChessBasicsScreen extends ConsumerStatefulWidget {
  const ChessBasicsScreen({super.key});

  @override
  ConsumerState<ChessBasicsScreen> createState() => _ChessBasicsScreenState();
}

class _ChessBasicsScreenState extends ConsumerState<ChessBasicsScreen> {
  int _index = 0;
  String? _selected;
  bool _solved = false;
  bool _wrong = false;

  void _onSquareTap(String sq, ch.Chess game) {
    if (_solved) return;
    final drill = basicChessDrills[_index];
    if (_selected == null) {
      final p = game.get(sq);
      if (p != null && p.color == game.turn) {
        setState(() {
          _selected = sq;
          _wrong = false;
        });
      }
      return;
    }
    if (_selected == sq) {
      setState(() => _selected = null);
      return;
    }
    if ('$_selected$sq' == drill.expectedUci) {
      HapticFeedback.mediumImpact();
      setState(() {
        _solved = true;
        _wrong = false;
        _selected = null;
      });
    } else {
      HapticFeedback.lightImpact();
      setState(() {
        _wrong = true;
        _selected = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final drill = basicChessDrills[_index];
    final game = ch.Chess.fromFEN(drill.fen);
    if (_solved) {
      game.move({
        'from': drill.expectedUci.substring(0, 2),
        'to': drill.expectedUci.substring(2, 4),
      });
    }
    final appearance = ref.watch(boardAppearanceProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: c.backgroundPrimary,
          elevation: 0,
          foregroundColor: c.textPrimary,
          title: Text(
            'chess_basics'.tr(),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _solved
                          ? c.primaryCta
                          : (_wrong ? c.danger : c.borderHairline),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'drill_${_index + 1}_title'.tr(),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _solved ? c.primaryCta : c.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _solved
                            ? 'drill_correct_msg'.tr()
                            : (_wrong
                                  ? 'drill_wrong_msg'.tr()
                                  : 'drill_${_index + 1}_inst'.tr()),
                        style: TextStyle(
                          fontSize: 13,
                          color: _wrong ? c.danger : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Center(
                    child: StaticChessBoardGrid(
                      game: game,
                      appearance: appearance,
                      selectedSquare: _selected,
                      onSquareTap: (sq) => _onSquareTap(sq, game),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (_index > 0) ...[
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() {
                            _index--;
                            _solved = false;
                            _wrong = false;
                            _selected = null;
                          }),
                          child: Text('previous'.tr()),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: c.primaryCta,
                          foregroundColor: c.textOnPrimary,
                        ),
                        onPressed: () {
                          if (_index < basicChessDrills.length - 1) {
                            setState(() {
                              _index++;
                              _solved = false;
                              _wrong = false;
                              _selected = null;
                            });
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                        child: Text(
                          _index < basicChessDrills.length - 1
                              ? 'next_drill'.tr()
                              : 'finish'.tr(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
