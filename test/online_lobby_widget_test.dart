import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/core/theme/app_theme.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/online/presentation/pages/online_lobby_screen.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_profile_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/settings_page.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeOnlineProfileNotifier extends OnlineProfileNotifier {
  @override
  AsyncValue<OnlinePlayerProfile> build() => const AsyncValue.data(
        OnlinePlayerProfile(
          uid: 'u1',
          nickname: 'Player #7914',
          rating: 1216,
          wins: 12,
          draws: 2,
          losses: 5,
        ),
      );
}

void main() {
  testWidgets('OnlineLobbyScreen renders AppBar, profile, tabs, and Quick Match',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          onlineProfileProvider.overrideWith(_FakeOnlineProfileNotifier.new),
          openTablesProvider
              .overrideWith((ref) => Stream.value(const <OnlineMatch>[])),
        ],
        child: ScreenUtilInit(
          designSize: const Size(360, 690),
          builder: (_, __) => MaterialApp(
            theme: AppTheme.dark,
            home: const OnlineLobbyScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Player #7914'), findsOneWidget);
    expect(find.text('1216'), findsOneWidget);
    expect(find.text('3 min'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('10 min'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('SettingsPage renders SliverAppBar, sections, and HomeAdDock',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          onlineProfileProvider.overrideWith(_FakeOnlineProfileNotifier.new),
        ],
        child: ScreenUtilInit(
          designSize: const Size(360, 690),
          builder: (_, __) => MaterialApp(
            theme: AppTheme.dark,
            home: const SettingsPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('settings'), findsOneWidget);
    expect(find.text('APPEARANCE'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Player #7914'), 200);
    expect(find.text('Player #7914'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
