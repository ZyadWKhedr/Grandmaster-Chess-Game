import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/analysis/data/repositories/opening_explorer_repository.dart';
import 'package:grandmaster_chess/features/learn/data/repositories/opening_study_repository.dart';
import 'package:grandmaster_chess/features/learn/presentation/providers/coordinate_trainer_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('OpeningExplorerRepository', () {
    test('lookupOffline returns Italian Game for 1. e4 e5 2. Nf3 Nc6 3. Bc4', () async {
      final repo = OpeningExplorerRepository();
      // FEN after 1. e4 e5 2. Nf3 Nc6 3. Bc4
      const fen =
          'r1bqkbnr/pppp1ppp/2n5/4p3/2B1P3/5N2/PPPP1PPP/RNBQK2R b KQkq - 3 3';
      final result = await repo.lookupOffline(fen);
      expect(result.isOfflineFallback, isTrue);
      expect(result.eco, 'C50');
      expect(result.name, contains('Italian'));
    });

    test('lookupOffline returns starting position moves cleanly', () async {
      final repo = OpeningExplorerRepository();
      const startFen =
          'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1';
      final result = await repo.lookupOffline(startFen);
      expect(result.isOfflineFallback, isTrue);
      expect(result.moves, isNotEmpty);
    });
  });

  group('CoordinateTrainerNotifier', () {
    test('tracks score, accuracy, and persists bestScore', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(coordinateTrainerProvider.notifier);
      notifier.startDrill();

      final target1 = container.read(coordinateTrainerProvider).targetSquare;
      notifier.tapSquare(target1);
      var state = container.read(coordinateTrainerProvider);
      expect(state.score, 1);
      expect(state.attempts, 1);
      expect(state.accuracyPercent, 100.0);
      expect(state.bestScore, 1);
      expect(prefs.getInt('coordinate_trainer_best_score'), 1);

      final target2 = state.targetSquare;
      final wrong = target2 == 'a1' ? 'h8' : 'a1';
      notifier.tapSquare(wrong);
      state = container.read(coordinateTrainerProvider);
      expect(state.score, 1);
      expect(state.attempts, 2);
      expect(state.accuracyPercent, 50.0);
    });
  });

  group('OpeningStudyRepository', () {
    test('loads all 20 studies including Napoleon Attack and Endgame FEN', () async {
      final repo = OpeningStudyRepository();
      final studies = await repo.loadStudies();
      expect(studies.length, 20);

      final napoleon = studies.firstWhere((s) => s.id == 'napoleon_attack');
      expect(napoleon.eco, 'C20');
      expect(napoleon.movesLine, contains('2. Qf3'));
      expect(napoleon.totalSteps, 6);

      final endgame = studies.firstWhere((s) => s.id == 'endgame_fundamentals');
      expect(
        endgame.chapters.first.fen,
        '8/8/8/4k3/8/8/4P3/4K3 w - - 0 1',
      );
    });
  });
}
