import 'package:flutter/foundation.dart';

@immutable
class DiscoveredHost {
  final String name;
  final String host;
  final int port;
  final String hostColor;
  final String timeLabel;
  final int timeMinutes;

  const DiscoveredHost({
    required this.name,
    required this.host,
    required this.port,
    required this.hostColor,
    required this.timeLabel,
    required this.timeMinutes,
  });
}
