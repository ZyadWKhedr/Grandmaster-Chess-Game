import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';

class _RoomCodeFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final clean = newValue.text
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
    final clipped = clean.length > 6 ? clean.substring(0, 6) : clean;
    final formatted = clipped.length > 3
        ? '${clipped.substring(0, 3)}-${clipped.substring(3)}'
        : clipped;
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

class OnlineJoinRoomCard extends StatefulWidget {
  final ValueChanged<String> onJoinRoom;

  const OnlineJoinRoomCard({super.key, required this.onJoinRoom});

  @override
  State<OnlineJoinRoomCard> createState() => _OnlineJoinRoomCardState();
}

class _OnlineJoinRoomCardState extends State<OnlineJoinRoomCard> {
  final _codeController = TextEditingController();
  bool _canJoin = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _onCodeChanged(String value) {
    final cleanLen = value.replaceAll('-', '').trim().length;
    if ((cleanLen == 6) != _canJoin) {
      setState(() => _canJoin = cleanLen == 6);
    }
  }

  Future<void> _pasteCode() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = (data?.text ?? '')
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (raw.isEmpty) return;
    final clipped = raw.length > 6 ? raw.substring(0, 6) : raw;
    final formatted = clipped.length > 3
        ? '${clipped.substring(0, 3)}-${clipped.substring(3)}'
        : clipped;
    _codeController.value = TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
    _onCodeChanged(formatted);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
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
            'join_room'.tr(),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.bold,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 10.h),
          Directionality(
            textDirection: ui.TextDirection.ltr,
            child: TextField(
              controller: _codeController,
              onChanged: _onCodeChanged,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [_RoomCodeFormatter()],
              style: TextStyle(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
                letterSpacing: 2,
              ),
              decoration: InputDecoration(
                hintText: 'K7M-92P',
                hintStyle: TextStyle(
                  color: colors.textSecondary,
                  letterSpacing: 2,
                ),
                filled: true,
                fillColor: colors.surfaceHighlight,
                suffixIcon: TextButton(
                  onPressed: _pasteCode,
                  child: Text(
                    'paste'.tr(),
                    style: TextStyle(
                      color: colors.primaryCta,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                  borderSide: BorderSide(color: colors.borderHairline),
                ),
              ),
            ),
          ),
          SizedBox(height: 12.h),
          ElevatedButton(
            onPressed:
                _canJoin ? () => widget.onJoinRoom(_codeController.text) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primaryCta,
              foregroundColor: colors.textOnPrimary,
              disabledBackgroundColor: colors.surfaceHighlight,
              disabledForegroundColor: colors.textSecondary,
              minimumSize: Size(double.infinity, 48.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
            child: Text('join_room'.tr()),
          ),
        ],
      ),
    );
  }
}
