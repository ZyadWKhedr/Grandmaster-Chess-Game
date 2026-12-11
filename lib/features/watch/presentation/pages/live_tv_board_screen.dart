import 'dart:async';

import 'package:chess/chess.dart' as ch;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../learn/presentation/widgets/static_chess_board_grid.dart';
import '../../../settings/presentation/providers/board_appearance_provider.dart';
import '../../data/services/lichess_tv_service.dart';
import '../../domain/entities/tv_channel_models.dart';
import '../widgets/live_tv_player_bar.dart';

class LiveTvBoardScreen extends ConsumerStatefulWidget {
  final TvChannelGame channelGame;
  const LiveTvBoardScreen({super.key, required this.channelGame});

  @override
  ConsumerState<LiveTvBoardScreen> createState() => _LiveTvBoardScreenState();
}

class _LiveTvBoardScreenState extends ConsumerState<LiveTvBoardScreen> {
  StreamSubscription<TvMoveEvent>? _sub;
  String _fen = 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
  String? _lastMove;
  String _whiteName = 'White';
  String _blackName = 'Black';
  int? _whiteRating;
  int? _blackRating;
  int? _whiteSec;
  int? _blackSec;
  String? _error;

  @override
  void initState() {
    super.initState();
    _sub = ref
        .read(lichessTvServiceProvider)
        .streamChannelFeed(widget.channelGame.channelKey)
        .listen(
          (ev) {
            if (!mounted) return;
            setState(() {
              if (ev.fen.isNotEmpty) _fen = ev.fen;
              if (ev.lastMoveUci != null) _lastMove = ev.lastMoveUci;
              if (ev.whiteName != null) _whiteName = ev.whiteName!;
              if (ev.blackName != null) _blackName = ev.blackName!;
              if (ev.whiteRating != null) _whiteRating = ev.whiteRating;
              if (ev.blackRating != null) _blackRating = ev.blackRating;
              if (ev.whiteClockSec != null) _whiteSec = ev.whiteClockSec;
              if (ev.blackClockSec != null) _blackSec = ev.blackClockSec;
              _error = null;
            });
          },
          onError: (_) {
            if (!mounted) return;
            setState(() => _error = 'Unable to connect to Lichess TV stream.');
          },
        );
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  String _fmtClock(int? s) {
    if (s == null) return '--:--';
    final m = s ~/ 60;
    final rem = s % 60;
    return '${m.toString().padLeft(2, '0')}:${rem.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final game = ch.Chess.fromFEN(_fen);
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
            'Lichess TV • ${widget.channelGame.channelLabel}',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _error!,
                      style: TextStyle(color: c.danger, fontSize: 12),
                    ),
                  ),
                LiveTvPlayerBar(
                  name: _blackName,
                  rating: _blackRating,
                  clock: _fmtClock(_blackSec),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Center(
                    child: StaticChessBoardGrid(
                      game: game,
                      appearance: appearance,
                      highlightUci: _lastMove,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                LiveTvPlayerBar(
                  name: _whiteName,
                  rating: _whiteRating,
                  clock: _fmtClock(_whiteSec),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
