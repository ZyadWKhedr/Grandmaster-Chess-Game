import 'dart:async';
import 'dart:io';
import 'package:bonsoir/bonsoir.dart';
import 'package:grandmaster_chess/features/lan/domain/entities/lan_match_message.dart';
import 'package:network_info_plus/network_info_plus.dart';

class LocalChessHostServer {
  HttpServer? _server;
  WebSocket? _clientSocket;
  BonsoirBroadcast? _broadcast;
  final _messageController = StreamController<LanMatchMessage>.broadcast();
  final _connectedController = StreamController<void>.broadcast();
  final _disconnectedController = StreamController<void>.broadcast();

  Stream<LanMatchMessage> get messages => _messageController.stream;
  Stream<void> get onClientConnected => _connectedController.stream;
  Stream<void> get onClientDisconnected => _disconnectedController.stream;
  bool get hasClient => _clientSocket != null;

  Future<(String ip, int port)> start({
    required String hostName,
    required String hostColor,
    required String timeLabel,
    required int timeMinutes,
  }) async {
    await stop();

    _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
    final port = _server!.port;

    _server!.listen((HttpRequest request) async {
      if (request.uri.path == '/ws' &&
          WebSocketTransformer.isUpgradeRequest(request)) {
        final ws = await WebSocketTransformer.upgrade(request);
        await _clientSocket?.close();
        _clientSocket = ws;
        _connectedController.add(null);
        ws.listen(
          (data) {
            final msg = LanMatchMessage.tryDecode(data);
            if (msg != null) _messageController.add(msg);
          },
          onDone: () {
            _clientSocket = null;
            _disconnectedController.add(null);
          },
          onError: (_) {
            _clientSocket = null;
            _disconnectedController.add(null);
          },
        );
      } else {
        request.response
          ..statusCode = HttpStatus.notFound
          ..close();
      }
    });

    final service = BonsoirService(
      name: '$hostName • $timeLabel',
      type: '_gmchess._tcp',
      port: port,
      attributes: {
        'color': hostColor,
        'time': '$timeMinutes',
        'label': timeLabel,
      },
    );

    try {
      _broadcast = BonsoirBroadcast(service: service);
      await _broadcast!.initialize();
      await _broadcast!.start();
    } catch (_) {
      // Fallback IP:Port still works if mDNS broadcast fails on hotspot
    }

    final ip = await _resolveLocalIpv4();
    return (ip, port);
  }

  Future<String> _resolveLocalIpv4() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLinkLocal: false,
      );
      for (final iface in interfaces) {
        for (final addr in iface.addresses) {
          if (_isPrivateLan(addr.address)) return addr.address;
        }
      }
    } catch (_) {}

    try {
      final wifiIp = await NetworkInfo().getWifiIP();
      if (wifiIp != null && wifiIp.isNotEmpty) return wifiIp;
    } catch (_) {}

    return '192.168.43.1';
  }

  bool _isPrivateLan(String ip) {
    if (ip.startsWith('192.168.') || ip.startsWith('10.')) return true;
    if (ip.startsWith('172.')) {
      final parts = ip.split('.');
      if (parts.length >= 2) {
        final second = int.tryParse(parts[1]) ?? 0;
        return second >= 16 && second <= 31;
      }
    }
    return false;
  }

  void send(LanMatchMessage message) {
    _clientSocket?.add(message.encode());
  }

  Future<void> stop() async {
    try {
      await _broadcast?.stop();
    } catch (_) {}
    _broadcast = null;
    try {
      await _clientSocket?.close();
    } catch (_) {}
    _clientSocket = null;
    try {
      await _server?.close(force: true);
    } catch (_) {}
    _server = null;
  }
}
