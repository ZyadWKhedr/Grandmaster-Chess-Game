# AI Engine and Bot Roasting Module

**Author & Credit:** Zyad Wael ([ZyadWKhedr](https://github.com/ZyadWKhedr))

This module powers the offline **Solo vs AI** opponent and the **Context-Aware Bot Roasting** system in Grandmaster Chess.

## How the Chess AI Engine Works

The engine (`lib/features/ai/domain/services/ai/`) is implemented in pure Dart without external native binaries:

1. **Legal Move Generation (`move_generation/`)**
   - Generates pseudo-legal moves per piece type (`pawn_moves.dart`, `knight_moves.dart`, `sliding_moves.dart`, `king_moves.dart`), including castling, en passant, and promotions.
   - Filters out moves that leave the moving side's king in check (`legal_move_filter.dart`, `attack_map.dart`).

2. **Search (`search/`)**
   - **Iterative Deepening (`iterative_deepening.dart`)**: Searches progressively deeper plies within the configured difficulty depth/time budget.
   - **Negamax with Alpha-Beta Pruning (`negamax.dart`)**: Prunes suboptimal branches using move ordering (`move_ordering.dart`), Killer Moves (`killer_moves.dart`), and History Heuristics (`history_heuristic.dart`).
   - **Quiescence Search (`quiescence.dart`)**: Extends capture sequences at leaf nodes to prevent horizon-effect blunders.
   - **Transposition Table & Zobrist Hashing (`core/transposition_table.dart`, `core/zobrist.dart`)**: Caches evaluated board positions to avoid redundant subtree searches.
   - **Repetition Detection (`repetition_detector.dart`)**: Penalizes threefold repetitions when ahead.

3. **Static Evaluation (`evaluation/`)**
   - Combines Material balance (`material_evaluator.dart`), Piece-Square Tables (`pst_evaluator.dart`), Mobility (`mobility_evaluator.dart`), and King Safety (`king_safety_evaluator.dart`) in `board_evaluator.dart`.

4. **Difficulty Levels**
   - Level 1: Beginner (800)
   - Level 3: Intermediate (1200)
   - Level 5: Master (1800)
   - Level 7: Grandmaster (2400)

## How Bot Roasting Works

1. **Localized Roast Pool (`data/repositories/localized_roast_repository.dart`)**
   - Loads built-in chess-specific roasts in all 14 supported languages (`assets/l10n/` and `assets/translations/`), categorized by game event (`playerBlunder`, `botCapture`, `botCheck`, `gameOverWin`, and general banter).
2. **Equal-Weight Shuffle Deck (`presentation/providers/bot_roast_provider.dart`)**
   - Merges eligible built-in roasts and user-created custom roasts (`CustomRoastsScreen`) into a single flat shuffle deck (`_remainingDeck`).
   - Pops one line per trigger so every roast appears at most once per full cycle and never repeats back-to-back across reshuffles.
3. **In-Game Display (`presentation/widgets/bot_roast_speech_bubble.dart`)**
   - Renders inside a fixed-height slot in `OpponentHeaderBar` above the board so the chessboard never shifts vertically when a roast appears or hides.
