import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_join_room_card.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_room_ready_card.dart';

class OnlineFriendRoomTab extends StatelessWidget {
  final OnlineTimeControl selected;
  final String? activeRoomCode;
  final ValueChanged<OnlineTimeControl> onSelectTime;
  final VoidCallback onCreateRoom;
  final VoidCallback onCancelRoom;
  final ValueChanged<String> onJoinRoom;

  const OnlineFriendRoomTab({
    super.key,
    required this.selected,
    this.activeRoomCode,
    required this.onSelectTime,
    required this.onCreateRoom,
    required this.onCancelRoom,
    required this.onJoinRoom,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final hasRoom = activeRoomCode != null && activeRoomCode!.isNotEmpty;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (hasRoom)
            OnlineRoomReadyCard(
              roomCode: activeRoomCode!,
              onCancel: onCancelRoom,
            )
          else
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: colors.surfaceElevated,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: colors.borderHairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'create_friend_room'.tr(),
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: colors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    children: OnlineTimeControl.presets.map((tc) {
                      final active = tc.id == selected.id;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: ChoiceChip(
                            label: Directionality(
                              textDirection: ui.TextDirection.ltr,
                              child: Text(tc.label),
                            ),
                            selected: active,
                            onSelected: (_) => onSelectTime(tc),
                            selectedColor: colors.primaryCta,
                            backgroundColor: colors.surfaceHighlight,
                            labelStyle: TextStyle(
                              color: active
                                  ? colors.textOnPrimary
                                  : colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 14.h),
                  ElevatedButton.icon(
                    onPressed: onCreateRoom,
                    icon: const Icon(Icons.add_circle_outline_rounded),
                    label: Text('create_room'.tr()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primaryCta,
                      foregroundColor: colors.textOnPrimary,
                      minimumSize: Size(double.infinity, 48.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: 14.h),
          OnlineJoinRoomCard(onJoinRoom: onJoinRoom),
        ],
      ),
    );
  }
}
