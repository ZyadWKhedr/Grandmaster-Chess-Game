import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/ai/data/repositories/localized_roast_repository.dart';
import 'package:grandmaster_chess/features/ai/domain/services/roast_selector_service.dart';

void main() {
  test('Unified shuffle deck gives equal weight and avoids back-to-back repeats', () {
    final repo = LocalizedRoastRepository();
    final builtIn = List.generate(9, (i) => 'built_in_$i');
    final custom = ['custom_1'];
    final allCandidates = [...builtIn, ...custom];

    // Over 1 full cycle of 10 draws, every item appears exactly once
    final cycle1 = <String>[];
    for (int i = 0; i < allCandidates.length; i++) {
      cycle1.add(repo.selectFromPool('en_playerBlunder', allCandidates));
    }
    expect(cycle1.toSet().length, allCandidates.length);
    expect(cycle1.where((r) => r == 'custom_1').length, 1);

    // Next draw (first of reshuffled deck) must not equal last of previous cycle
    final firstOfCycle2 = repo.selectFromPool('en_playerBlunder', allCandidates);
    expect(firstOfCycle2, isNot(equals(cycle1.last)));
  });

  test('invalidateDecks rebuilds pool immediately on change', () {
    final repo = LocalizedRoastRepository();
    final first = repo.selectFromPool('en_botCheck', ['a', 'b', 'c']);
    expect(['a', 'b', 'c'], contains(first));

    repo.invalidateDecks();
    final afterInvalidate = repo.selectFromPool('en_botCheck', ['x', 'y']);
    expect(['x', 'y'], contains(afterInvalidate));
  });

  test('RoastSelectorService never repeats consecutively across reshuffles', () {
    final selector = RoastSelectorService();
    final trashPool = ['t1', 't2', 't3', 't4'];
    final excusePool = ['e1', 'e2', 'e3'];

    String? prevTrash;
    for (int i = 0; i < 20; i++) {
      final next = selector.pickNext(RoastMood.botTrashTalk, trashPool);
      expect(next, isNotNull);
      expect(next, isNot(equals(prevTrash)));
      prevTrash = next;
    }

    String? prevExcuse;
    for (int i = 0; i < 15; i++) {
      final next = selector.pickNext(RoastMood.botDefeatedExcuse, excusePool);
      expect(next, isNotNull);
      expect(next, isNot(equals(prevExcuse)));
      prevExcuse = next;
    }
  });
}
