import 'dart:async';
import 'dart:io';
import 'package:bonsoir/bonsoir.dart';
import 'package:grandmaster_chess/features/lan/domain/entities/discovered_host.dart';
import 'package:grandmaster_chess/features/lan/domain/entities/lan_match_message.dart';

class LocalChessGuestClient {
  BonsoirDiscovery? _discovery;
  StreamSubscription<BonsoirDiscoveryEvent>? _discoverySub;
  WebSocket? _socket;

  final Map<String, DiscoveredHost> _hosts = {};
  final _hostsController = StreamController<List<DiscoveredHost>>.broadcast();
  final _messageController = StreamController<LanMatchMessage>.broadcast();
  final _disconnectedController = StreamController<void>.broadcast();

  Stream<List<DiscoveredHost>> get hostsStream => _hostsController.stream;
  Stream<LanMatchMessage> get messages => _messageController.stream;
  Stream<void> get onDisconnected => _disconnectedController.stream;
  bool get isConnected => _socket != null;

  Future<void> startDiscovery() async {
    await stopDiscovery();
    _hosts.clear();
    _hostsController.add(const []);

    try {
      _discovery = BonsoirDiscovery(type: '_gmchess._tcp');
      await _discovery!.initialize();
      _discoverySub = _discovery!.eventStream?.listen((event) {
        if (event is BonsoirDiscoveryServiceFoundEvent) {
          event.service.resolve(_discovery!.serviceResolver);
        } else if (event is BonsoirDiscoveryServiceResolvedEvent) {
          _onResolved(event.service);
        } else if (event is BonsoirDiscoveryServiceLostEvent) {
          _hosts.remove(event.service.name);
          _hostsController.add(_hosts.values.toList());
        }
      });
      await _discovery!.start();
    } catch (_) {
      // Manual IP:Port remains available if mDNS is unavailable
    }
  }

  void _onResolved(BonsoirService service) {
    final host = _pickAddress(service.hostAddresses);
    if (host == null || service.port <= 0) return;

    final attrs = service.attributes;
    final mins = int.tryParse(attrs['time'] ?? '0') ?? 0;
    final label = attrs['label'] ?? (mins == 0 ? 'No Limit' : '$mins min');
    final color = attrs['color'] ?? 'white';

    _hosts[service.name] = DiscoveredHost(
      name: service.name,
      host: host,
      port: service.port,
      hostColor: color,
      timeLabel: label,
      timeMinutes: mins,
    );
    _hostsController.add(_hosts.values.toList());
  }

  String? _pickAddress(List<String> addresses) {
    if (addresses.isEmpty) return null;
    for (final a in addresses) {
      if (!a.contains(':')) return a; // Prefer IPv4
    }
    return addresses.first;
  }

  Future<void> connect(String host, int port) async {
    await disconnect();
    final formattedHost = host.contains(':') ? '[$host]' : host;
    final ws = await WebSocket.connect(
      'ws://$formattedHost:$port/ws',
    ).timeout(const Duration(seconds: 6));
    _socket = ws;
    ws.listen(
      (data) {
        final msg = LanMatchMessage.tryDecode(data);
        if (msg != null) _messageController.add(msg);
      },
      onDone: () {
        _socket = null;
        _disconnectedController.add(null);
      },
      onError: (_) {
        _socket = null;
        _disconnectedController.add(null);
      },
    );
  }

  void send(LanMatchMessage message) {
    _socket?.add(message.encode());
  }

  Future<void> stopDiscovery() async {
    await _discoverySub?.cancel();
    _discoverySub = null;
    try {
      await _discovery?.stop();
    } catch (_) {}
    _discovery = null;
  }

  Future<void> disconnect() async {
    try {
      await _socket?.close();
    } catch (_) {}
    _socket = null;
  }
}
