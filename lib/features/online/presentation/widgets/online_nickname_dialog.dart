import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_profile_provider.dart';

class OnlineNicknameDialog {
  const OnlineNicknameDialog._();

  static Future<void> show(BuildContext context, WidgetRef ref) async {
    final current =
        ref.read(onlineProfileProvider).asData?.value.nickname ?? '';
    final saved = await showDialog<String>(
      context: context,
      builder: (_) => _NicknameDialog(initialValue: current),
    );
    if (saved != null && saved.isNotEmpty) {
      await ref.read(onlineProfileProvider.notifier).updateNickname(saved);
    }
  }
}

class _NicknameDialog extends StatefulWidget {
  final String initialValue;
  const _NicknameDialog({required this.initialValue});

  @override
  State<_NicknameDialog> createState() => _NicknameDialogState();
}

class _NicknameDialogState extends State<_NicknameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AlertDialog(
      backgroundColor: colors.surfaceElevated,
      title: Text(
        'online_nickname'.tr(),
        style: TextStyle(color: colors.textPrimary),
      ),
      content: TextField(
        controller: _controller,
        maxLength: 20,
        autofocus: true,
        style: TextStyle(color: colors.textPrimary),
        decoration: InputDecoration(
          hintText: 'online_nickname_hint'.tr(),
          hintStyle: TextStyle(color: colors.textSecondary),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('cancel'.tr()),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: colors.primaryCta,
            foregroundColor: colors.textOnPrimary,
          ),
          onPressed: () => Navigator.pop(context, _controller.text.trim()),
          child: Text('save'.tr()),
        ),
      ],
    );
  }
}
