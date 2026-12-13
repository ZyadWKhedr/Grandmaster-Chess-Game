import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/responsive_scaffold_body.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_ad_dock.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_player_profile.dart';
import 'package:grandmaster_chess/features/online/presentation/pages/online_game_screen.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_profile_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/animated_segmented_tab_bar.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_friend_room_tab.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_quick_match_tab.dart';

class OnlineLobbyScreen extends ConsumerStatefulWidget {
  const OnlineLobbyScreen({super.key});

  @override
  ConsumerState<OnlineLobbyScreen> createState() => _OnlineLobbyScreenState();
}

class _OnlineLobbyScreenState extends ConsumerState<OnlineLobbyScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(onlineMatchProvider.notifier).checkPendingRejoin();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onlineState = ref.watch(onlineMatchProvider);
    final notifier = ref.read(onlineMatchProvider.notifier);
    final profile = ref.watch(onlineProfileProvider).asData?.value ??
        const OnlinePlayerProfile(uid: '', nickname: 'Player');

    ref.listen<OnlineMatchState>(onlineMatchProvider, (prev, next) {
      if (prev?.lobbyStatus != OnlineLobbyStatus.playing &&
          next.lobbyStatus == OnlineLobbyStatus.playing) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnlineGameScreen()),
        );
      } else if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        final key = next.errorMessage!;
        final msg = (key == 'room_not_found' ||
                key == 'room_already_started' ||
                key == 'connection_error' ||
                key == 'online_room_not_found')
            ? key.tr()
            : key;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      }
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: colors.textPrimary,
              size: 20.sp,
            ),
            onPressed: () {
              notifier.cancelSearch();
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            'play_online'.tr(),
            style: TextStyle(
              color: colors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            Center(
              child: Container(
                margin: EdgeInsetsDirectional.only(end: 14.w),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  color: colors.surfaceElevated,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: colors.borderHairline),
                ),
                child: Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        profile.nickname,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '${profile.rating}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: colors.accentGold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ResponsiveScaffoldBody(
                child: Column(
                  children: [
                    if (onlineState.rejoinMatchId != null &&
                        onlineState.rejoinSecondsLeft > 0)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
                        child: ElevatedButton.icon(
                          onPressed: notifier.rejoinActiveMatch,
                          icon: const Icon(Icons.login_rounded),
                          label: Text(
                            '${'rejoin_match'.tr()} • 00:${onlineState.rejoinSecondsLeft.toString().padLeft(2, '0')}',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.accentGold,
                            foregroundColor: colors.textOnPrimary,
                            minimumSize: Size(double.infinity, 46.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            textStyle: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    AnimatedSegmentedTabBar(
                      controller: _tabController,
                      labels: ['quick_match'.tr(), 'play_with_friend'.tr()],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          OnlineQuickMatchTab(
                            selected: onlineState.selectedTimeControl,
                            isSearching: onlineState.lobbyStatus ==
                                OnlineLobbyStatus.searching,
                            searchElapsedSeconds:
                                onlineState.searchElapsedSeconds,
                            onSelectTime: notifier.selectTimeControl,
                            onFindMatch: notifier.startQuickMatch,
                            onCancelSearch: notifier.cancelSearch,
                          ),
                          OnlineFriendRoomTab(
                            selected: onlineState.selectedTimeControl,
                            activeRoomCode: onlineState.lobbyStatus ==
                                    OnlineLobbyStatus.waitingRoom
                                ? onlineState.match?.roomCode
                                : null,
                            onSelectTime: notifier.selectTimeControl,
                            onCreateRoom: notifier.createFriendRoom,
                            onCancelRoom: notifier.cancelSearch,
                            onJoinRoom: notifier.joinFriendRoom,
                          ),
                        ],
                      ),
                    ),
                  ],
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
