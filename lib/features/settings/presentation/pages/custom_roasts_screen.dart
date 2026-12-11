import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/ai/presentation/providers/bot_roast_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/widgets/custom_roasts_list_card.dart';

class CustomRoastsScreen extends ConsumerStatefulWidget {
  const CustomRoastsScreen({super.key});

  @override
  ConsumerState<CustomRoastsScreen> createState() => _CustomRoastsScreenState();
}

class _CustomRoastsScreenState extends ConsumerState<CustomRoastsScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _showInAllLanguages = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addRoast() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    ref.read(botRoastProvider.notifier).addCustomRoast(
          text,
          showInAllLanguages: _showInAllLanguages,
        );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final roasts = ref.watch(botRoastProvider).customRoasts;
    final notifier = ref.read(botRoastProvider.notifier);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          title: Text('custom_roasts'.tr()),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.all(16.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'custom_roasts_helper'.tr(),
                  style: TextStyle(fontSize: 13.sp, color: colors.textSecondary),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        maxLength: 80,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: colors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'custom_roast_hint'.tr(),
                          hintStyle: TextStyle(color: colors.textSecondary),
                          counterText: '',
                          filled: true,
                          fillColor: colors.surfaceElevated,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14.w,
                            vertical: 12.h,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide(color: colors.borderHairline),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                            borderSide: BorderSide(color: colors.borderHairline),
                          ),
                        ),
                        onSubmitted: (_) => _addRoast(),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primaryCta,
                        foregroundColor: colors.textOnPrimary,
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 14.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      onPressed: _addRoast,
                      child: Text(
                        'add'.tr(),
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: colors.surfaceElevated,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: colors.borderHairline, width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'show_in_all_languages'.tr(),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w500,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      Switch.adaptive(
                        value: _showInAllLanguages,
                        activeThumbColor: colors.primaryCta,
                        activeTrackColor:
                            colors.primaryCta.withValues(alpha: 0.5),
                        onChanged: (v) =>
                            setState(() => _showInAllLanguages = v),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 16.h),
                CustomRoastsListCard(
                  roasts: roasts,
                  onDelete: notifier.removeCustomRoast,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
