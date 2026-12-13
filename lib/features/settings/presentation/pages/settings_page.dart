import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/app/localization/supported_locales.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/responsive_scaffold_body.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_ad_dock.dart';
import 'package:grandmaster_chess/features/ai/presentation/providers/bot_roast_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/providers/online_profile_provider.dart';
import 'package:grandmaster_chess/features/online/presentation/widgets/online_nickname_dialog.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/board_theme_page.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/custom_roasts_screen.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/language_page.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/piece_set_page.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/theme_page.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/board_appearance_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/sound_haptics_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/providers/theme_provider.dart';
import 'package:grandmaster_chess/features/settings/presentation/widgets/settings_group_card.dart';
import 'package:grandmaster_chess/features/settings/presentation/widgets/settings_legal_section.dart';
import 'package:grandmaster_chess/features/settings/presentation/widgets/settings_row_tile.dart';
import 'package:grandmaster_chess/features/settings/presentation/widgets/settings_version_footer.dart';

typedef SettingsScreen = SettingsPage;

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  String _themeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'theme_system_short'.tr(),
        ThemeMode.light => 'theme_light_short'.tr(),
        ThemeMode.dark => 'theme_dark_short'.tr(),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final appearance = ref.watch(boardAppearanceProvider);
    final themeMode = ref.watch(themeProvider);
    final roast = ref.watch(botRoastProvider);
    final soundHaptics = ref.watch(soundHapticsProvider);

    void pushPage(Widget page) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        body: ResponsiveScaffoldBody(
          child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              backgroundColor: colors.backgroundPrimary,
              pinned: true,
              elevation: 0,
              scrolledUnderElevation: 0,
              leadingWidth: 88.w,
              leading: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: Icon(Icons.arrow_back_ios_new_rounded, size: 17.sp),
                label: Text('back'.tr(), style: TextStyle(fontSize: 15.sp)),
                style: TextButton.styleFrom(
                  foregroundColor: colors.primaryCta,
                  padding: EdgeInsets.only(left: 10.w),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  Padding(
                    padding: EdgeInsets.only(left: 4.w, bottom: 20.h),
                    child: Text(
                      'settings'.tr(),
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  SettingsGroupCard(
                    title: 'appearance'.tr(),
                    children: [
                      SettingsRowTile(
                        icon: Icons.grid_on_rounded,
                        badgeColor: colors.primaryCta,
                        title: 'board_theme'.tr(),
                        trailingText: 'board_theme_${appearance.boardTheme.id}'.tr(),
                        onTap: () => pushPage(const BoardThemePage()),
                      ),
                      SettingsRowTile(
                        icon: Icons.castle_rounded,
                        badgeColor: colors.accentGold,
                        title: 'piece_set'.tr(),
                        trailingText: 'piece_set_${appearance.pieceSet.id}'.tr(),
                        onTap: () => pushPage(const PieceSetPage()),
                      ),
                      SettingsRowTile(
                        icon: Icons.dark_mode_rounded,
                        badgeColor: const Color(0xFF5856D6),
                        title: 'app_theme'.tr(),
                        trailingText: _themeLabel(themeMode),
                        onTap: () => pushPage(const ThemePage()),
                      ),
                    ],
                  ),
                  SizedBox(height: 22.h),
                  SettingsGroupCard(
                    title: 'gameplay_ai'.tr(),
                    children: [
                      SettingsRowTile.toggle(
                        icon: Icons.local_fire_department_rounded,
                        badgeColor: colors.accentGold,
                        title: 'bot_roasting'.tr(),
                        value: roast.isEnabled,
                        onChanged: ref
                            .read(botRoastProvider.notifier)
                            .setEnabled,
                      ),
                      if (roast.isEnabled)
                        SettingsRowTile(
                          icon: Icons.edit_note_rounded,
                          badgeColor: const Color(0xFFFF9500),
                          title: 'custom_roasts'.tr(),
                          trailingText: 'added_count'.tr(
                            namedArgs: {'count': '${roast.customRoasts.length}'},
                          ),
                          onTap: () => pushPage(const CustomRoastsScreen()),
                        ),
                      SettingsRowTile.toggle(
                        icon: Icons.volume_up_rounded,
                        badgeColor: const Color(0xFF34C759),
                        title: 'sound_effects'.tr(),
                        value: soundHaptics.soundEnabled,
                        onChanged: ref
                            .read(soundHapticsProvider.notifier)
                            .setSoundEnabled,
                      ),
                      SettingsRowTile.toggle(
                        icon: Icons.vibration_rounded,
                        badgeColor: const Color(0xFF8E8E93),
                        title: 'haptic_feedback'.tr(),
                        value: soundHaptics.hapticsEnabled,
                        onChanged: ref
                            .read(soundHapticsProvider.notifier)
                            .setHapticsEnabled,
                      ),
                    ],
                  ),
                  SizedBox(height: 22.h),
                  SettingsGroupCard(
                    title: 'general'.tr(),
                    children: [
                      SettingsRowTile(
                        icon: Icons.badge_outlined,
                        badgeColor: colors.primaryCta,
                        title: 'online_nickname'.tr(),
                        trailingText: ref
                                .watch(onlineProfileProvider)
                                .asData
                                ?.value
                                .nickname ??
                            'Player',
                        onTap: () => OnlineNicknameDialog.show(context, ref),
                      ),
                      SettingsRowTile(
                        icon: Icons.language_rounded,
                        badgeColor: const Color(0xFF007AFF),
                        title: 'language'.tr(),
                        trailingText: AppLocales.byCode(
                          (EasyLocalization.of(context)?.locale ??
                                  Localizations.localeOf(context))
                              .languageCode,
                        ).nativeName,
                        onTap: () => pushPage(const LanguagePage()),
                      ),
                    ],
                  ),
                  SizedBox(height: 22.h),
                  const SettingsLegalSection(),
                  const SettingsVersionFooter(),
                ]),
              ),
            ),
          ],
        ),
        ),
        bottomNavigationBar: const HomeAdDock(),
      ),
    );
  }
}
