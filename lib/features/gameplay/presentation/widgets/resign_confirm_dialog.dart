import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class ResignConfirmDialog {
  const ResignConfirmDialog._();

  static Future<bool> show(BuildContext context) async {
    final colors = context.appColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surfaceElevated,
        icon: Icon(Icons.flag_outlined, color: colors.danger, size: 30),
        title: Text(
          'resign_confirm_title'.tr(),
          style: TextStyle(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          'resign_confirm_body'.tr(),
          style: TextStyle(color: colors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('cancel'.tr()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.danger,
              foregroundColor: colors.textOnPrimary,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('resign'.tr()),
          ),
        ],
      ),
    );
    return confirmed == true;
  }
}
