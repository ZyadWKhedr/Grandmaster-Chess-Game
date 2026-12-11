import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_actions_section.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_ad_dock.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_engagement_grid.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_explore_strip.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_hero_section.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_top_bar.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/settings_page.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';

class ChessHomePage extends ConsumerWidget {
  const ChessHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(themeProvider);
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        body: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      children: [
                        HomeTopBar(
                          onSettingsTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SettingsPage(),
                            ),
                          ),
                        ),
                          Expanded(
                            child: SingleChildScrollView(
                              padding: EdgeInsets.only(bottom: 16.h),
                              child: Column(
                                children: [
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight:
                                          MediaQuery.sizeOf(context).height *
                                              0.22,
                                    ),
                                    child: const HomeHeroSection(),
                                  ),
                                  SizedBox(height: 16.h),
                                  const HomeActionsSection(),
                                  SizedBox(height: 16.h),
                                  const HomeEngagementGrid(),
                                  SizedBox(height: 16.h),
                                  const HomeExploreStrip(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                  ),
                ),
              ),
            ),
            const HomeAdDock(),
          ],
        ),
      ),
    );
  }
}
