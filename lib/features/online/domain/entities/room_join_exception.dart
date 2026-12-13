enum RoomJoinFailure { notFound, alreadyStarted, connectionError }

class RoomJoinException implements Exception {
  final RoomJoinFailure failure;
  final String? details;

  const RoomJoinException(this.failure, [this.details]);

  String get translationKey => switch (failure) {
        RoomJoinFailure.notFound => 'room_not_found',
        RoomJoinFailure.alreadyStarted => 'room_already_started',
        RoomJoinFailure.connectionError => 'connection_error',
      };

  @override
  String toString() => 'RoomJoinException($failure, $details)';
}

String normalizeRoomCode(String raw) =>
    raw.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
