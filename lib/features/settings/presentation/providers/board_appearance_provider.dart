import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/settings/domain/entities/board_theme.dart';
import 'package:grandmaster_chess/features/settings/domain/entities/piece_set_option.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';

@immutable
class BoardAppearanceState {
  final String selectedBoardThemeId;
  final String selectedPieceSetId;

  const BoardAppearanceState({
    this.selectedBoardThemeId = 'tournament_green',
    this.selectedPieceSetId = 'cburnett',
  });

  BoardTheme get boardTheme => BoardThemes.byId(selectedBoardThemeId);

  PieceSetOption get pieceSet => PieceSets.byId(selectedPieceSetId);

  BoardAppearanceState copyWith({
    String? selectedBoardThemeId,
    String? selectedPieceSetId,
  }) {
    return BoardAppearanceState(
      selectedBoardThemeId: selectedBoardThemeId ?? this.selectedBoardThemeId,
      selectedPieceSetId: selectedPieceSetId ?? this.selectedPieceSetId,
    );
  }
}

class BoardAppearanceNotifier extends Notifier<BoardAppearanceState> {
  static const _boardThemeKey = 'selected_board_theme_id';
  static const _pieceSetKey = 'selected_piece_set_id';

  @override
  BoardAppearanceState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return BoardAppearanceState(
      selectedBoardThemeId:
          prefs.getString(_boardThemeKey) ?? 'tournament_green',
      selectedPieceSetId: prefs.getString(_pieceSetKey) ?? 'cburnett',
    );
  }

  void selectBoardTheme(String id) {
    if (state.selectedBoardThemeId == id) return;
    HapticFeedback.selectionClick();
    ref.read(sharedPreferencesProvider).setString(_boardThemeKey, id);
    state = state.copyWith(selectedBoardThemeId: id);
  }

  void selectPieceSet(String id) {
    if (state.selectedPieceSetId == id) return;
    HapticFeedback.selectionClick();
    ref.read(sharedPreferencesProvider).setString(_pieceSetKey, id);
    state = state.copyWith(selectedPieceSetId: id);
  }
}

final boardAppearanceProvider =
    NotifierProvider<BoardAppearanceNotifier, BoardAppearanceState>(
  BoardAppearanceNotifier.new,
);
