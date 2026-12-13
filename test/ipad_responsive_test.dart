import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grandmaster_chess/core/theme/app_theme.dart';
import 'package:grandmaster_chess/features/home/presentation/pages/chess_home_page.dart';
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

Widget _wrapForTablet(
  Widget child, {
  required SharedPreferences prefs,
  required Size size,
}) {
  final effectiveWidth = math.min(size.width, 500.0);
  final effectiveHeight = math.min(size.height, 1050.0);
  final widthFactor = size.width / effectiveWidth;
  final heightFactor = size.height / effectiveHeight;

  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      onlineProfileProvider.overrideWith(_FakeOnlineProfileNotifier.new),
      openTablesProvider
          .overrideWith((ref) => Stream.value(const <OnlineMatch>[])),
    ],
    child: ScreenUtilInit(
      designSize: Size(360 * widthFactor, 690 * heightFactor),
      builder: (_, __) => MaterialApp(
        theme: AppTheme.dark,
        home: child,
      ),
    ),
  );
}

void main() {
  const ipadAirSize = Size(820, 1180);

  testWidgets('OnlineLobbyScreen renders cleanly on iPad Air 11"', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = ipadAirSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrapForTablet(const OnlineLobbyScreen(), prefs: prefs, size: ipadAirSize),
    );
    await tester.pumpAndSettle();
    expect(find.text('Player #7914'), findsOneWidget);
    expect(find.text('1216'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ChessHomePage renders cleanly on iPad Air 11"', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = ipadAirSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrapForTablet(const ChessHomePage(), prefs: prefs, size: ipadAirSize),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('SettingsPage renders cleanly on iPad Air 11"', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = ipadAirSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrapForTablet(const SettingsPage(), prefs: prefs, size: ipadAirSize),
    );
    await tester.pumpAndSettle();
    expect(find.text('settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
