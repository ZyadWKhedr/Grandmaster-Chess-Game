import 'package:flutter/foundation.dart';

@immutable
class PieceSetOption {
  final String id;
  final String name;

  const PieceSetOption({
    required this.id,
    required this.name,
  });
}

class PieceSets {
  const PieceSets._();

  static const List<PieceSetOption> all = [
    PieceSetOption(id: 'cburnett', name: 'Classic Staunton'),
    PieceSetOption(id: 'merida', name: 'Merida'),
    PieceSetOption(id: 'maestro', name: 'Maestro'),
    PieceSetOption(id: 'alpha', name: 'Alpha'),
    PieceSetOption(id: 'pixel', name: 'Pixel Retro'),
  ];

  static PieceSetOption byId(String id) {
    return all.firstWhere(
      (s) => s.id == id,
      orElse: () => all.first,
    );
  }
}
