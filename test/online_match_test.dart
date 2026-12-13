import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/move.dart';
import 'package:grandmaster_chess/features/gameplay/domain/entities/piece.dart';
import 'package:grandmaster_chess/features/online/data/services/uci_move_codec.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/room_join_exception.dart';

void main() {
  group('UciMoveCodec', () {
    test('encodes standard move and promotion to UCI', () {
      const e2e4 = Move(fromRow: 6, fromCol: 4, toRow: 4, toCol: 4);
      expect(UciMoveCodec.encode(e2e4), 'e2e4');

      const promo = Move(fromRow: 1, fromCol: 0, toRow: 0, toCol: 0);
      expect(
        UciMoveCodec.encode(promo, promotion: PieceType.queen),
        'a7a8q',
      );
    });

    test('validates legal UCI move and rejects illegal move', () {
      final legal = UciMoveCodec.validateAndDecode('e2e4', const []);
      expect(legal, isNotNull);
      expect(legal!.move, const Move(fromRow: 6, fromCol: 4, toRow: 4, toCol: 4));

      final illegal = UciMoveCodec.validateAndDecode('e2e5', const []);
      expect(illegal, isNull);
    });
  });

  group('OnlineMatch.fromMap', () {
    test('parses RTDB map with moves list and status', () {
      final match = OnlineMatch.fromMap('match-1', {
        'whiteUid': 'u1',
        'blackUid': 'u2',
        'whiteName': 'Player #1001',
        'blackName': 'Player #2002',
        'timeControlMs': 300000,
        'whiteRemainingMs': 295000,
        'blackRemainingMs': 300000,
        'moves': ['e2e4', 'c7c5'],
        'status': 'playing',
      });

      expect(match.matchId, 'match-1');
      expect(match.status, OnlineMatchStatus.playing);
      expect(match.moves, ['e2e4', 'c7c5']);
      expect(match.isWhiteTurn, isTrue);
    });
  });

  group('normalizeRoomCode & RoomJoinException', () {
    test('normalizes spaces, hyphens, and lowercase identically', () {
      expect(normalizeRoomCode(' k7m-92p '), 'K7M92P');
      expect(normalizeRoomCode('a1b 2c3'), 'A1B2C3');
    });

    test('maps failures to distinct localization keys', () {
      expect(
        const RoomJoinException(RoomJoinFailure.notFound).translationKey,
        'room_not_found',
      );
      expect(
        const RoomJoinException(RoomJoinFailure.alreadyStarted).translationKey,
        'room_already_started',
      );
      expect(
        const RoomJoinException(RoomJoinFailure.connectionError).translationKey,
        'connection_error',
      );
    });
  });
}
