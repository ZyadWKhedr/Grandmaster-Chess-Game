import 'dart:math' as math;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_theme.dart';
import 'package:grandmaster_chess/features/puzzles/domain/services/deep_link_handler.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:grandmaster_chess/features/splash/presentation/pages/splash_screen.dart';

class ChessApp extends ConsumerStatefulWidget {
  const ChessApp({super.key});

  @override
  ConsumerState<ChessApp> createState() => _ChessAppState();
}

class _ChessAppState extends ConsumerState<ChessApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(deepLinkHandlerProvider).init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final mq = MediaQuery.of(context);
    final clampedScaler = TextScaler.linear(
      mq.textScaler.scale(1.0).clamp(0.85, 1.15),
    );
    final effectiveWidth = math.min(mq.size.width, 500.0);
    final effectiveHeight = math.min(mq.size.height, 1050.0);
    final widthFactor =
        effectiveWidth > 0 ? (mq.size.width / effectiveWidth) : 1.0;
    final heightFactor =
        effectiveHeight > 0 ? (mq.size.height / effectiveHeight) : 1.0;

    return ScreenUtilInit(
      designSize: Size(360 * widthFactor, 690 * heightFactor),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp(
          navigatorKey: appNavigatorKey,
          title: 'Grandmaster Chess',
          debugShowCheckedModeBanner: false,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          themeMode: themeMode,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          builder: (ctx, appChild) => MediaQuery(
            data: mq.copyWith(textScaler: clampedScaler),
            child: appChild ?? const SizedBox.shrink(),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
