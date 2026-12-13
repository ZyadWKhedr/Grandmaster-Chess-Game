import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/responsive_scaffold_body.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/pages/chess_game_page.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_ad_dock.dart';
import 'package:grandmaster_chess/features/lan/presentation/providers/lan_match_provider.dart';
import 'package:grandmaster_chess/features/lan/presentation/widgets/lan_host_tab.dart';
import 'package:grandmaster_chess/features/lan/presentation/widgets/lan_join_tab.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/animated_segmented_tab_bar.dart';

class HotspotLobbyScreen extends ConsumerStatefulWidget {
  const HotspotLobbyScreen({super.key});

  @override
  ConsumerState<HotspotLobbyScreen> createState() => _HotspotLobbyScreenState();
}

class _HotspotLobbyScreenState extends ConsumerState<HotspotLobbyScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen<LanLobbyStatus>(
      lanMatchProvider.select((s) => s.status),
      (previous, next) {
        if (next == LanLobbyStatus.connected &&
            previous != LanLobbyStatus.connected) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const ChessGamePage()),
          );
        }
      },
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: colors.textPrimary,
          title: Text(
            'hotspot_wifi_two'.tr(),
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: colors.textPrimary,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: ResponsiveScaffoldBody(
            child: Column(
              children: [
                AnimatedSegmentedTabBar(
                  controller: _tabController,
                  labels: const ['Host Game', 'Join Game'],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: const [
                      LanHostTab(),
                      LanJoinTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const HomeAdDock(),
      ),
    );
  }
}
