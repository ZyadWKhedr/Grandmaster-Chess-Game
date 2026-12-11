import 'package:flutter/material.dart';

@immutable
class BoardTheme {
  final String id;
  final String name;
  final Color lightSquare;
  final Color darkSquare;
  final Color highlightSquare;
  final Color coordinateColor;

  const BoardTheme({
    required this.id,
    required this.name,
    required this.lightSquare,
    required this.darkSquare,
    required this.highlightSquare,
    required this.coordinateColor,
  });
}

class BoardThemes {
  const BoardThemes._();

  static const tournamentGreen = BoardTheme(
    id: 'tournament_green',
    name: 'Tournament Green',
    lightSquare: Color(0xFFEBECD0),
    darkSquare: Color(0xFF739552),
    highlightSquare: Color(0xFFF5F682),
    coordinateColor: Color(0xFF739552),
  );

  static const classicWalnut = BoardTheme(
    id: 'classic_walnut',
    name: 'Classic Walnut',
    lightSquare: Color(0xFFF0D9B5),
    darkSquare: Color(0xFFB58863),
    highlightSquare: Color(0xFFCDD26A),
    coordinateColor: Color(0xFFB58863),
  );

  static const arcticBlue = BoardTheme(
    id: 'arctic_blue',
    name: 'Arctic Blue',
    lightSquare: Color(0xFFDEE3E6),
    darkSquare: Color(0xFF8CA2AD),
    highlightSquare: Color(0xFF72B4D4),
    coordinateColor: Color(0xFF8CA2AD),
  );

  static const midnightSlate = BoardTheme(
    id: 'midnight_slate',
    name: 'Midnight Slate',
    lightSquare: Color(0xFF4B525E),
    darkSquare: Color(0xFF2C313A),
    highlightSquare: Color(0xFF5D9948),
    coordinateColor: Color(0xFF8E96A4),
  );

  static const emeraldMarble = BoardTheme(
    id: 'emerald_marble',
    name: 'Emerald Marble',
    lightSquare: Color(0xFFE3EFE8),
    darkSquare: Color(0xFF4E7A65),
    highlightSquare: Color(0xFFE5A93C),
    coordinateColor: Color(0xFF4E7A65),
  );

  static const royalBurgundy = BoardTheme(
    id: 'royal_burgundy',
    name: 'Royal Burgundy',
    lightSquare: Color(0xFFF2E4E4),
    darkSquare: Color(0xFF8C4A4A),
    highlightSquare: Color(0xFFE5A93C),
    coordinateColor: Color(0xFF8C4A4A),
  );

  static const List<BoardTheme> all = [
    tournamentGreen,
    classicWalnut,
    arcticBlue,
    midnightSlate,
    emeraldMarble,
    royalBurgundy,
  ];

  static BoardTheme byId(String id) {
    return all.firstWhere(
      (t) => t.id == id,
      orElse: () => tournamentGreen,
    );
  }
}
