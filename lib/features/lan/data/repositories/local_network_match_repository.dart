import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/lan/data/services/local_chess_guest_client.dart';
import 'package:grandmaster_chess/features/lan/data/services/local_chess_host_server.dart';
import 'package:grandmaster_chess/features/lan/domain/entities/discovered_host.dart';
import 'package:grandmaster_chess/features/lan/domain/entities/lan_match_message.dart';

class LocalNetworkMatchRepository {
  final LocalChessHostServer hostServer = LocalChessHostServer();
  final LocalChessGuestClient guestClient = LocalChessGuestClient();

  Timer? _pingTimer;
  Timer? _timeoutTimer;
  bool _isHost = false;

  final _incomingController = StreamController<LanMatchMessage>.broadcast();
  final _disconnectController = StreamController<void>.broadcast();
  StreamSubscription<LanMatchMessage>? _msgSub;
  StreamSubscription<void>? _discSub;

  Stream<LanMatchMessage> get incomingMessages => _incomingController.stream;
  Stream<void> get onOpponentDisconnected => _disconnectController.stream;
  Stream<List<DiscoveredHost>> get discoveredHosts => guestClient.hostsStream;

  void attachAsHost() {
    _isHost = true;
    _attachStreams(hostServer.messages, hostServer.onClientDisconnected);
    _startHeartbeat();
  }

  void attachAsGuest() {
    _isHost = false;
    _attachStreams(guestClient.messages, guestClient.onDisconnected);
    _startHeartbeat();
  }

  void _attachStreams(
    Stream<LanMatchMessage> messages,
    Stream<void> disconnects,
  ) {
    _msgSub?.cancel();
    _discSub?.cancel();
    _msgSub = messages.listen((msg) {
      _resetTimeout();
      if (msg.type == LanMessageType.ping) {
        send(const LanMatchMessage(type: LanMessageType.pong));
        return;
      }
      if (msg.type == LanMessageType.pong) return;
      _incomingController.add(msg);
    });
    _discSub = disconnects.listen((_) => _handleDisconnect());
  }

  void _startHeartbeat() {
    _pingTimer?.cancel();
    _resetTimeout();
    _pingTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      send(const LanMatchMessage(type: LanMessageType.ping));
    });
  }

  void _resetTimeout() {
    _timeoutTimer?.cancel();
    _timeoutTimer = Timer(const Duration(seconds: 8), _handleDisconnect);
  }

  void _handleDisconnect() {
    _pingTimer?.cancel();
    _timeoutTimer?.cancel();
    _disconnectController.add(null);
  }

  void send(LanMatchMessage message) {
    if (_isHost) {
      hostServer.send(message);
    } else {
      guestClient.send(message);
    }
  }

  Future<void> closeAll() async {
    _pingTimer?.cancel();
    _timeoutTimer?.cancel();
    await _msgSub?.cancel();
    await _discSub?.cancel();
    await hostServer.stop();
    await guestClient.stopDiscovery();
    await guestClient.disconnect();
  }
}

final localNetworkMatchRepositoryProvider =
    Provider<LocalNetworkMatchRepository>(
  (ref) {
    final repo = LocalNetworkMatchRepository();
    ref.onDispose(repo.closeAll);
    return repo;
  },
);
