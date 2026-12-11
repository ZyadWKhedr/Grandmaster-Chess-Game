import 'package:flutter/foundation.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/lan/domain/entities/discovered_host.dart';

enum LanLobbyStatus { idle, hosting, connecting, connected, error }

@immutable
class LanMatchState {
  final LanLobbyStatus status;
  final String? hostIp;
  final int? hostPort;
  final List<DiscoveredHost> discoveredHosts;
  final String? errorMessage;
  final bool isDisconnected;
  final bool pendingUndoRequest;
  final PieceColor localColor;
  final String opponentName;

  const LanMatchState({
    this.status = LanLobbyStatus.idle,
    this.hostIp,
    this.hostPort,
    this.discoveredHosts = const [],
    this.errorMessage,
    this.isDisconnected = false,
    this.pendingUndoRequest = false,
    this.localColor = PieceColor.white,
    this.opponentName = 'Nearby Player',
  });

  LanMatchState copyWith({
    LanLobbyStatus? status,
    String? hostIp,
    int? hostPort,
    List<DiscoveredHost>? discoveredHosts,
    String? Function()? errorMessage,
    bool? isDisconnected,
    bool? pendingUndoRequest,
    PieceColor? localColor,
    String? opponentName,
  }) {
    return LanMatchState(
      status: status ?? this.status,
      hostIp: hostIp ?? this.hostIp,
      hostPort: hostPort ?? this.hostPort,
      discoveredHosts: discoveredHosts ?? this.discoveredHosts,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      isDisconnected: isDisconnected ?? this.isDisconnected,
      pendingUndoRequest: pendingUndoRequest ?? this.pendingUndoRequest,
      localColor: localColor ?? this.localColor,
      opponentName: opponentName ?? this.opponentName,
    );
  }
}
