import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/domain/entities/online_match.dart';

class OnlineFriendRoomTab extends StatefulWidget {
  final OnlineTimeControl selected;
  final ValueChanged<OnlineTimeControl> onSelectTime;
  final VoidCallback onCreateRoom;
  final ValueChanged<String> onJoinRoom;

  const OnlineFriendRoomTab({
    super.key,
    required this.selected,
    required this.onSelectTime,
    required this.onCreateRoom,
    required this.onJoinRoom,
  });

  @override
  State<OnlineFriendRoomTab> createState() => _OnlineFriendRoomTabState();
}

class _OnlineFriendRoomTabState extends State<OnlineFriendRoomTab> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(14.r),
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
                SizedBox(height: 10.h),
                Row(
                  children: OnlineTimeControl.presets.map((tc) {
                    final active = tc.id == widget.selected.id;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        child: ChoiceChip(
                          label: Text(tc.label),
                          selected: active,
                          onSelected: (_) => widget.onSelectTime(tc),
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
                SizedBox(height: 12.h),
                ElevatedButton.icon(
                  onPressed: widget.onCreateRoom,
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  label: Text('create_room'.tr()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primaryCta,
                    foregroundColor: colors.textOnPrimary,
                    minimumSize: Size(double.infinity, 46.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: colors.surfaceElevated,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: colors.borderHairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'join_room'.tr(),
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: 10.h),
                TextField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                  decoration: InputDecoration(
                    hintText: 'enter_room_code_hint'.tr(),
                    hintStyle: TextStyle(
                      color: colors.textSecondary,
                      letterSpacing: 0,
                      fontWeight: FontWeight.normal,
                    ),
                    filled: true,
                    fillColor: colors.surfaceHighlight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                      borderSide: BorderSide(color: colors.borderHairline),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                OutlinedButton(
                  onPressed: () => widget.onJoinRoom(_codeController.text),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primaryCta,
                    side: BorderSide(color: colors.primaryCta),
                    minimumSize: Size(double.infinity, 46.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  child: Text('join_room'.tr()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
