import 'dart:async';
import 'dart:ui' as ui;
import 'package:chess/chess.dart' as ch;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/responsive_scaffold_body.dart';
import 'package:grandmaster_chess/features/home/domain/entities/match_history_entry.dart';
import 'package:grandmaster_chess/features/learn/presentation/widgets/static_chess_board_grid.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';

class _ReplayPly {
  final String fen;
  final String? uci;
  final String san;

  const _ReplayPly({required this.fen, this.uci, required this.san});
}

class MatchReplayPage extends ConsumerStatefulWidget {
  final MatchHistoryEntry entry;
  const MatchReplayPage({super.key, required this.entry});

  @override
  ConsumerState<MatchReplayPage> createState() => _MatchReplayPageState();
}

class _MatchReplayPageState extends ConsumerState<MatchReplayPage> {
  late final List<_ReplayPly> _plies = _buildPlies(widget.entry.movesUci);
  int _plyIndex = 0;
  bool _isFlipped = false;
  Timer? _autoPlayTimer;

  @override
  void initState() {
    super.initState();
    _plyIndex = _plies.length - 1;
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    super.dispose();
  }

  List<_ReplayPly> _buildPlies(List<String> movesUci) {
    final game = ch.Chess();
    final list = <_ReplayPly>[_ReplayPly(fen: game.fen, san: 'Start')];
    for (final uci in movesUci) {
      if (uci.length < 4) continue;
      final ok = game.move({
        'from': uci.substring(0, 2),
        'to': uci.substring(2, 4),
        if (uci.length >= 5) 'promotion': uci[4],
      });
      if (!ok) break;
      final san = game.history.isNotEmpty
          ? (game.san_moves().last ?? uci)
          : uci;
      list.add(_ReplayPly(fen: game.fen, uci: uci, san: san));
    }
    return list;
  }

  void _toggleAutoPlay() {
    if (_autoPlayTimer != null) {
      _autoPlayTimer?.cancel();
      setState(() => _autoPlayTimer = null);
      return;
    }
    if (_plyIndex >= _plies.length - 1) {
      setState(() => _plyIndex = 0);
    }
    _autoPlayTimer = Timer.periodic(const Duration(milliseconds: 700), (t) {
      if (_plyIndex >= _plies.length - 1) {
        t.cancel();
        setState(() => _autoPlayTimer = null);
      } else {
        setState(() => _plyIndex++);
      }
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appearance = ref.watch(boardAppearanceProvider);
    final current = _plies[_plyIndex];
    final boardGame = ch.Chess.fromFEN(current.fen);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          elevation: 0,
          foregroundColor: colors.textPrimary,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.entry.opponentName,
                style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
              ),
              Text(
                widget.entry.reason,
                style: TextStyle(fontSize: 11.5.sp, color: colors.textSecondary),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.swap_vert_rounded),
              onPressed: () => setState(() => _isFlipped = !_isFlipped),
            ),
          ],
        ),
        body: SafeArea(
          child: ResponsiveScaffoldBody(
            maxWidth: 700,
            child: Column(
              children: [
                if (_plies.length > 1)
                  SizedBox(
                    height: 44.h,
                    child: Directionality(
                      textDirection: ui.TextDirection.ltr,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 14.w),
                        itemCount: _plies.length - 1,
                        itemBuilder: (_, idx) {
                          final ply = idx + 1;
                          final active = ply == _plyIndex;
                          final moveNum = idx.isEven ? '${(idx ~/ 2) + 1}. ' : '';
                          return Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 3.w, vertical: 6.h),
                            child: ChoiceChip(
                              label: Text('$moveNum${_plies[ply].san}'),
                              selected: active,
                              onSelected: (_) => setState(() => _plyIndex = ply),
                              selectedColor: colors.primaryCta,
                              backgroundColor: colors.surfaceElevated,
                              labelStyle: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: active
                                    ? colors.textOnPrimary
                                    : colors.textPrimary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    child: Text(
                      'no_moves_recorded'.tr(),
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14.w),
                      child: StaticChessBoardGrid(
                        game: boardGame,
                        appearance: appearance,
                        isFlipped: _isFlipped,
                        highlightUci: current.uci,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    border:
                        Border(top: BorderSide(color: colors.borderHairline)),
                  ),
                  child: Directionality(
                    textDirection: ui.TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.first_page_rounded),
                          onPressed: _plyIndex > 0
                              ? () => setState(() => _plyIndex = 0)
                              : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: _plyIndex > 0
                              ? () => setState(() => _plyIndex--)
                              : null,
                        ),
                        IconButton(
                          icon: Icon(
                            _autoPlayTimer != null
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_filled_rounded,
                            color: colors.primaryCta,
                            size: 32.sp,
                          ),
                          onPressed: _plies.length > 1 ? _toggleAutoPlay : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: _plyIndex < _plies.length - 1
                              ? () => setState(() => _plyIndex++)
                              : null,
                        ),
                        IconButton(
                          icon: const Icon(Icons.last_page_rounded),
                          onPressed: _plyIndex < _plies.length - 1
                              ? () => setState(
                                    () => _plyIndex = _plies.length - 1,
                                  )
                              : null,
                        ),
                      ],
                    ),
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
