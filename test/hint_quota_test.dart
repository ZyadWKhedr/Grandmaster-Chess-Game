import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/hint_quota_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('HintQuotaNotifier gives 5 daily free hints and +2 rewarded bonus', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(container.read(hintQuotaProvider), 5);

    for (var i = 0; i < 5; i++) {
      expect(container.read(hintQuotaProvider.notifier).tryConsumeHint(), isTrue);
    }
    expect(container.read(hintQuotaProvider), 0);
    expect(container.read(hintQuotaProvider.notifier).tryConsumeHint(), isFalse);

    await container.read(hintQuotaProvider.notifier).grantRewardedHints();
    expect(container.read(hintQuotaProvider), 2);
    expect(container.read(hintQuotaProvider.notifier).tryConsumeHint(), isTrue);
    expect(container.read(hintQuotaProvider), 1);
  });
}
