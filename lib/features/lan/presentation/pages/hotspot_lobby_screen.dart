import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/pages/chess_game_page.dart';
import 'package:grandmaster_chess/features/lan/presentation/providers/lan_match_provider.dart';
import 'package:grandmaster_chess/features/lan/presentation/widgets/lan_host_tab.dart';
import 'package:grandmaster_chess/features/lan/presentation/widgets/lan_join_tab.dart';

class HotspotLobbyScreen extends ConsumerWidget {
  const HotspotLobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: colors.backgroundPrimary,
          appBar: AppBar(
            backgroundColor: colors.backgroundPrimary,
            elevation: 0,
            scrolledUnderElevation: 0,
            title: Text(
              'Hotspot / Wi-Fi',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            centerTitle: true,
            bottom: TabBar(
              labelColor: colors.primaryCta,
              unselectedLabelColor: colors.textSecondary,
              indicatorColor: colors.primaryCta,
              dividerColor: colors.borderHairline,
              tabs: const [
                Tab(text: 'Host Game'),
                Tab(text: 'Join Game'),
              ],
            ),
          ),
          body: const SafeArea(
            child: TabBarView(
              children: [
                LanHostTab(),
                LanJoinTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
