import 'dart:convert';

enum LanMessageType {
  handshake,
  matchStart,
  moveMade,
  undoRequest,
  undoResponse,
  resign,
  rematchOffer,
  ping,
  pong,
}

class LanMatchMessage {
  final LanMessageType type;
  final Map<String, dynamic> payload;

  const LanMatchMessage({
    required this.type,
    this.payload = const {},
  });

  String encode() => jsonEncode({
        'type': type.name,
        'payload': payload,
      });

  static LanMatchMessage? tryDecode(dynamic raw) {
    try {
      final map = jsonDecode(raw as String) as Map<String, dynamic>;
      final typeName = map['type'] as String?;
      if (typeName == null) return null;
      final type = LanMessageType.values.firstWhere(
        (e) => e.name == typeName,
      );
      final payload = Map<String, dynamic>.from(
        map['payload'] as Map? ?? const {},
      );
      return LanMatchMessage(type: type, payload: payload);
    } catch (_) {
      return null;
    }
  }
}
