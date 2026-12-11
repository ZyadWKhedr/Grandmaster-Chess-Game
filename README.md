# Grandmaster Chess

A modern, cross-platform Flutter chess application built with Clean Architecture, Riverpod, and tournament-grade UI/UX.

## Features

### Game Modes
- **Play vs Computer (Solo vs AI)**: Offline chess engine with 4 strength levels (Beginner 800, Intermediate 1200, Master 1800, Grandmaster 2400), selectable side (White, Black, or Random), and localized AI Bot Roasting. See [AI Module Documentation](lib/features/ai/README.md).
- **Pass & Play (2 Players)**: Same-device local multiplayer with time controls (No Limit, 10 min Rapid, 5 min Blitz, 3 min Blitz, and tap-only Custom minute presets from 1 to 120 minutes) plus Tabletop Mode (180-degree rotated top pieces) and Pass-Phone Mode (auto-flipping board).
- **Hotspot / Wi-Fi Multiplayer (2 Devices)**: Zero-internet local network multiplayer using mDNS discovery, WebSockets, QR code pairing, camera QR scanning, and manual IP:Port fallback. See [Hotspot / LAN Module Documentation](lib/features/lan/README.md).

### Chess Rules & Gameplay UX
- Complete legal move generation and validation: Castling, En Passant, Pawn Promotion dialog, Check, Checkmate, Stalemate, Threefold Repetition, 50-Move Rule, and Insufficient Material.
- Responsive `CapturedPiecesStrip` with grouped piece overlap and material advantage score.
- Match toolbar with Menu (New Game, Resign, Offer Draw, Move History, Settings), Hint, Undo, Flip Board, and Post-Game Summary trigger.
- Move sound effects and configurable haptic feedback.

### Post-Game Summary & Accuracy Analysis
- Unified `PostGameSummarySheet` with player-aware outcome detection (Victory, Defeat, Draw).
- White-normalized depth-3 Negamax + Quiescence evaluator (`GameAnalyzerService`) and Lichess/Chess.com win-probability accuracy formula (`AccuracyCalculator`).
- Evaluation Swing sparkline (`CustomPaint`) colored green when ahead and red when behind, plus move classifications (Brilliant, Good, Inaccuracies, Mistakes, Blunders) and interactive Mistake Review.

### Puzzles & Learning
- **Daily & Offline Puzzles**: Fetches the daily puzzle from Lichess with automatic fallback to a bundled offline tactical puzzle pack, streak tracking, 7-day activity strip, solved history, difficulty/theme filters (`PuzzlesHubScreen`), and deep-link sharing (`app_links` + `share_plus`).
- **Learn & Practice**: Interactive Chess Basics drills (piece movement, captures, check, castling, en passant), 30-second Coordinate Training drill with persisted best score, Opening Studies with coach arrows, and categorized Tactical Practice.

### Customization, Themes & Localization
- **App Theme**: Dark Mode (`#16181D` Slate Charcoal), Light Mode (`#F6F5F2` Warm Stone), and System Default with adaptive status bar styling and unified `GrandmasterLogoWidget`.
- **Board & Piece Customization**: 6 board themes (Tournament Green, Classic Walnut, Arctic Blue, Midnight Slate, Emerald Marble, Royal Burgundy) and 5 SVG piece sets (`cburnett`, `merida`, `maestro`, `alpha`, `pixel`) with live mini-board previews.
- **14 Languages**: English, Arabic (full RTL), Hindi, Russian, Japanese, Chinese, German, French, Portuguese, Spanish, Indonesian, Turkish, Italian, and Korean.
- **iOS-Style Settings**: Inset grouped sections, Custom Roasts manager, dynamic version footer (`package_info_plus`), and in-app WebView for Privacy Policy, Terms & Conditions, and Developer Portfolio.

## Tech Stack
- **Framework**: Flutter
- **State Management**: Riverpod (`flutter_riverpod`)
- **Localization**: `easy_localization`
- **Responsive Layout**: `flutter_screenutil`
- **Networking & LAN**: `bonsoir`, `network_info_plus`, `dart:io` WebSockets, `http`
- **QR & Media**: `qr_flutter`, `mobile_scanner`, `flutter_svg`, `audioplayers`
- **Sharing & Links**: `share_plus`, `app_links`, `webview_flutter`, `url_launcher`

## Getting Started

1. **Clone the repository**
   ```bash
   git clone https://github.com/ZyadWKhedr/Grandmaster-Chess-Game.git
   cd Grandmaster-Chess-Game
   ```
2. **Install dependencies**
   ```bash
   flutter pub get
   ```
3. **Run tests**
   ```bash
   flutter test
   ```
4. **Run the app**
   ```bash
   flutter run
   ```

## License & Attribution

This project is open for anyone to use under the terms in [LICENSE](LICENSE).

**Required Credit:** If you use, fork, or redistribute the **AI Engine & Bot Roasting** feature (`lib/features/ai/`) or the **Hotspot / Local Wi-Fi Multiplayer** feature (`lib/features/lan/`), you must give clear credit to **Zyad Wael ([ZyadWKhedr](https://github.com/ZyadWKhedr))**.
