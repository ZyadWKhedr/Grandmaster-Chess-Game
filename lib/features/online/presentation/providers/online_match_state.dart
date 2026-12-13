import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';

enum OnlineLobbyStatus { idle, searching, waitingRoom, playing, error }

class OnlineMatchState {
  final OnlineLobbyStatus lobbyStatus;
  final OnlineTimeControl selectedTimeControl;
  final OnlineMatch? match;
  final String? localUid;
  final PieceColor? localColor;
  final int? opponentDisconnectSeconds;
  final String? errorMessage;
  final bool isSimulatedOpponent;
  final String? activeReactionId;
  final String? activeReactionSenderUid;

  const OnlineMatchState({
    this.lobbyStatus = OnlineLobbyStatus.idle,
    this.selectedTimeControl = OnlineTimeControl.blitz5,
    this.match,
    this.localUid,
    this.localColor,
    this.opponentDisconnectSeconds,
    this.errorMessage,
    this.isSimulatedOpponent = false,
    this.activeReactionId,
    this.activeReactionSenderUid,
  });

  bool get isWaiting =>
      lobbyStatus == OnlineLobbyStatus.searching ||
      lobbyStatus == OnlineLobbyStatus.waitingRoom;

  String get opponentName {
    if (match == null || localColor == null) return 'Opponent';
    return localColor == PieceColor.white
        ? (match!.blackName ?? 'Opponent')
        : match!.whiteName;
  }

  int get opponentRating {
    if (match == null || localColor == null) return 1200;
    return localColor == PieceColor.white
        ? match!.blackRating
        : match!.whiteRating;
  }

  String? get opponentUid {
    if (match == null || localColor == null) return null;
    return localColor == PieceColor.white ? match!.blackUid : match!.whiteUid;
  }

  bool get hasIncomingDrawOffer =>
      match?.drawOfferBy != null && match!.drawOfferBy != localUid;

  bool get hasOutgoingDrawOffer =>
      match?.drawOfferBy != null && match!.drawOfferBy == localUid;

  bool get hasIncomingRematchOffer =>
      match?.rematchOfferBy != null && match!.rematchOfferBy != localUid;

  bool get hasOutgoingRematchOffer =>
      match?.rematchOfferBy != null && match!.rematchOfferBy == localUid;

  OnlineMatchState copyWith({
    OnlineLobbyStatus? lobbyStatus,
    OnlineTimeControl? selectedTimeControl,
    OnlineMatch? Function()? match,
    String? Function()? localUid,
    PieceColor? Function()? localColor,
    int? Function()? opponentDisconnectSeconds,
    String? Function()? errorMessage,
    bool? isSimulatedOpponent,
    String? Function()? activeReactionId,
    String? Function()? activeReactionSenderUid,
  }) {
    return OnlineMatchState(
      lobbyStatus: lobbyStatus ?? this.lobbyStatus,
      selectedTimeControl: selectedTimeControl ?? this.selectedTimeControl,
      match: match != null ? match() : this.match,
      localUid: localUid != null ? localUid() : this.localUid,
      localColor: localColor != null ? localColor() : this.localColor,
      opponentDisconnectSeconds: opponentDisconnectSeconds != null
          ? opponentDisconnectSeconds()
          : this.opponentDisconnectSeconds,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      isSimulatedOpponent: isSimulatedOpponent ?? this.isSimulatedOpponent,
      activeReactionId: activeReactionId != null
          ? activeReactionId()
          : this.activeReactionId,
      activeReactionSenderUid: activeReactionSenderUid != null
          ? activeReactionSenderUid()
          : this.activeReactionSenderUid,
    );
  }
}
