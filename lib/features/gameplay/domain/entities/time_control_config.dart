import 'package:flutter/foundation.dart';

@immutable
class TimeControlConfig {
  final Duration? initialTime;
  final Duration increment;

  const TimeControlConfig({
    this.initialTime,
    this.increment = Duration.zero,
  });

  static const noLimit = TimeControlConfig(
    initialTime: null,
    increment: Duration.zero,
  );
}
