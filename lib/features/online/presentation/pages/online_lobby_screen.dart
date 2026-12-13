import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/presentation/pages/online_game_screen.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_match_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_profile_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_friend_room_tab.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_quick_match_tab.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_waiting_card.dart';

class OnlineLobbyScreen extends ConsumerWidget {
  const OnlineLobbyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onlineState = ref.watch(onlineMatchProvider);
    final notifier = ref.read(onlineMatchProvider.notifier);
    final profileAsync = ref.watch(onlineProfileProvider);

    ref.listen<OnlineMatchState>(onlineMatchProvider, (prev, next) {
      if (prev?.lobbyStatus != OnlineLobbyStatus.playing &&
          next.lobbyStatus == OnlineLobbyStatus.playing) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const OnlineGameScreen()),
        );
      } else if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage) {
        final msg = next.errorMessage == 'online_room_not_found'
            ? 'online_room_not_found'.tr()
            : next.errorMessage!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg)),
        );
      }
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          backgroundColor: colors.backgroundPrimary,
          appBar: AppBar(
            backgroundColor: colors.backgroundPrimary,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_ios_new_rounded,
                  color: colors.textPrimary, size: 20.sp),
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
              profileAsync.when(
                data: (p) => Container(
                  margin: EdgeInsets.only(right: 12.w),
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: colors.surfaceHighlight,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: colors.borderHairline),
                  ),
                  child: Row(
                    children: [
                      Text(
                        p.nickname,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        '${p.rating}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: colors.accentGold,
                        ),
                      ),
                    ],
                  ),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
            bottom: onlineState.isWaiting
                ? null
                : TabBar(
                    labelColor: colors.primaryCta,
                    unselectedLabelColor: colors.textSecondary,
                    indicatorColor: colors.primaryCta,
                    tabs: [
                      Tab(text: 'quick_match'.tr()),
                      Tab(text: 'play_with_friend'.tr()),
                    ],
                  ),
          ),
          body: onlineState.isWaiting
              ? OnlineWaitingCard(
                  roomCode: onlineState.match?.roomCode,
                  onCancel: notifier.cancelSearch,
                )
              : TabBarView(
                  children: [
                    OnlineQuickMatchTab(
                      selected: onlineState.selectedTimeControl,
                      onSelect: notifier.selectTimeControl,
                      onFindMatch: notifier.startQuickMatch,
                    ),
                    OnlineFriendRoomTab(
                      selected: onlineState.selectedTimeControl,
                      onSelectTime: notifier.selectTimeControl,
                      onCreateRoom: notifier.createFriendRoom,
                      onJoinRoom: notifier.joinFriendRoom,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
