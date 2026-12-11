import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/chess_game_notifier.dart';
import 'package:grandmaster_chess/features/gameplay/presentation/providers/game_state.dart';

class RestartGameDialog {
  const RestartGameDialog._();

  static void show(BuildContext context, WidgetRef ref, GameState state) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Colors.orange,
                size: 28.sp,
              ),
              SizedBox(width: 8.w),
              Text('restart_game'.tr()),
            ],
          ),
          content: Text('are_you_sure_restart'.tr()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text('cancel'.tr()),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref.read(chessGameProvider.notifier).initGame(
                      state.gameMode,
                      playerColor: state.playerColor,
                      maxTime: state.maxTime,
                    );
              },
              child: Text('ok'.tr()),
            ),
          ],
        );
      },
    );
  }
}
