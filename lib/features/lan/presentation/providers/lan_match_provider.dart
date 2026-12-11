import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/bot_selection_provider.dart';
import 'package:grandmaster_chess/features/lan/data/repositories/local_network_match_repository.dart';
import 'package:grandmaster_chess/features/lan/domain/entities/discovered_host.dart';
import 'package:grandmaster_chess/features/lan/domain/entities/lan_match_message.dart';
import 'package:grandmaster_chess/features/lan/presentation/providers/lan_match_state.dart';

export 'package:grandmaster_chess/features/lan/presentation/providers/lan_match_state.dart';

class LanMatchNotifier extends Notifier<LanMatchState> {
  StreamSubscription<List<DiscoveredHost>>? _hostsSub;
  StreamSubscription<void>? _connSub;
  StreamSubscription<LanMatchMessage>? _msgSub;
  StreamSubscription<void>? _discSub;

  @override
  LanMatchState build() {
    ref.onDispose(_cancelSubs);
    return const LanMatchState();
  }

  LocalNetworkMatchRepository get _repo =>
      ref.read(localNetworkMatchRepositoryProvider);

  Future<void> createRoom({
    required String hostName,
    required SidePreference side,
    required int timeMinutes,
  }) async {
    _cancelSubs();
    final hostColor = switch (side) {
      SidePreference.white => PieceColor.white,
      SidePreference.black => PieceColor.black,
      SidePreference.random =>
        Random().nextBool() ? PieceColor.white : PieceColor.black,
    };
    final timeLabel = timeMinutes == 0 ? 'No Limit' : '$timeMinutes min';

    try {
      final (ip, port) = await _repo.hostServer.start(
        hostName: hostName,
        hostColor: hostColor.name,
        timeLabel: timeLabel,
        timeMinutes: timeMinutes,
      );

      state = LanMatchState(
        status: LanLobbyStatus.hosting,
        hostIp: ip,
        hostPort: port,
        localColor: hostColor,
      );

      _connSub = _repo.hostServer.onClientConnected.listen((_) {
        _repo.attachAsHost();
        _listenMatchMessages();
        _repo.send(
          LanMatchMessage(
            type: LanMessageType.matchStart,
            payload: {
              'hostColor': hostColor.name,
              'timeMinutes': timeMinutes,
              'hostName': hostName,
            },
          ),
        );
        _startLanGame(hostColor, timeMinutes);
        state = state.copyWith(
          status: LanLobbyStatus.connected,
          isDisconnected: false,
        );
      });
    } catch (e) {
      state = state.copyWith(
        status: LanLobbyStatus.error,
        errorMessage: () => 'Failed to host room: $e',
      );
    }
  }

  Future<void> startDiscovery() async {
    await _hostsSub?.cancel();
    _hostsSub = _repo.discoveredHosts.listen((hosts) {
      state = state.copyWith(discoveredHosts: hosts);
    });
    await _repo.guestClient.startDiscovery();
  }

  Future<void> joinRoom(String host, int port) async {
    _cancelSubs();
    state = state.copyWith(
      status: LanLobbyStatus.connecting,
      errorMessage: () => null,
    );
    try {
      await _repo.guestClient.connect(host, port);
      _repo.attachAsGuest();
      _listenMatchMessages();
      _repo.send(
        const LanMatchMessage(
          type: LanMessageType.handshake,
          payload: {'guestName': 'Guest'},
        ),
      );
    } catch (e) {
      state = state.copyWith(
        status: LanLobbyStatus.error,
        errorMessage: () => 'Could not connect to $host:$port',
      );
    }
  }

  void _listenMatchMessages() {
    _msgSub?.cancel();
    _discSub?.cancel();
    _msgSub = _repo.incomingMessages.listen(_handleMessage);
    _discSub = _repo.onOpponentDisconnected.listen((_) {
      state = state.copyWith(isDisconnected: true);
    });
  }

  void _handleMessage(LanMatchMessage msg) {
    final gameNotifier = ref.read(chessGameProvider.notifier);
    switch (msg.type) {
      case LanMessageType.matchStart:
        final hostColorName = msg.payload['hostColor'] as String? ?? 'white';
        final mins = (msg.payload['timeMinutes'] as num?)?.toInt() ?? 0;
        final hostName = msg.payload['hostName'] as String? ?? 'Host';
        final guestColor = hostColorName == 'white'
            ? PieceColor.black
            : PieceColor.white;
        _startLanGame(guestColor, mins);
        state = state.copyWith(
          status: LanLobbyStatus.connected,
          localColor: guestColor,
          opponentName: hostName,
          isDisconnected: false,
        );
      case LanMessageType.moveMade:
        final p = msg.payload;
        final move = Move(
          fromRow: p['fromRow'] as int,
          fromCol: p['fromCol'] as int,
          toRow: p['toRow'] as int,
          toCol: p['toCol'] as int,
        );
        final promoName = p['promotion'] as String?;
        final promo = promoName != null
            ? PieceType.values.firstWhere((e) => e.name == promoName)
            : null;
        gameNotifier.applyRemoteMove(
          move,
          promotion: promo,
          whiteMs: p['whiteMs'] as int?,
          blackMs: p['blackMs'] as int?,
        );
      case LanMessageType.undoRequest:
        state = state.copyWith(pendingUndoRequest: true);
      case LanMessageType.undoResponse:
        if (msg.payload['accepted'] == true) {
          gameNotifier.applyRemoteUndo();
        }
      case LanMessageType.resign:
        gameNotifier.applyRemoteResign(
          state.localColor == PieceColor.white
              ? PieceColor.black
              : PieceColor.white,
        );
      default:
        break;
    }
  }

  void _startLanGame(PieceColor localColor, int timeMinutes) {
    ref.read(chessGameProvider.notifier).initGame(
          GameMode.lan,
          playerColor: localColor,
          maxTime: timeMinutes > 0 ? Duration(minutes: timeMinutes) : null,
        );
  }

  void sendMove(Move move, {PieceType? promotion, int? whiteMs, int? blackMs}) {
    _repo.send(
      LanMatchMessage(
        type: LanMessageType.moveMade,
        payload: {
          'fromRow': move.fromRow,
          'fromCol': move.fromCol,
          'toRow': move.toRow,
          'toCol': move.toCol,
          if (promotion != null) 'promotion': promotion.name,
          if (whiteMs != null) 'whiteMs': whiteMs,
          if (blackMs != null) 'blackMs': blackMs,
        },
      ),
    );
  }

  void requestUndo() {
    _repo.send(const LanMatchMessage(type: LanMessageType.undoRequest));
  }

  void respondUndo(bool accepted) {
    state = state.copyWith(pendingUndoRequest: false);
    _repo.send(
      LanMatchMessage(
        type: LanMessageType.undoResponse,
        payload: {'accepted': accepted},
      ),
    );
    if (accepted) {
      ref.read(chessGameProvider.notifier).applyRemoteUndo();
    }
  }

  void sendResign() {
    _repo.send(const LanMatchMessage(type: LanMessageType.resign));
  }

  Future<void> leaveSession() async {
    _cancelSubs();
    await _repo.closeAll();
    state = const LanMatchState();
  }

  void _cancelSubs() {
    _hostsSub?.cancel();
    _connSub?.cancel();
    _msgSub?.cancel();
    _discSub?.cancel();
  }
}

final lanMatchProvider = NotifierProvider<LanMatchNotifier, LanMatchState>(
  LanMatchNotifier.new,
);
