import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:grandmaster_chess/core/constants/app_links_config.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/settings/presentation/pages/in_app_webview_screen.dart';
import 'package:grandmaster_chess/features/settings/presentation/widgets/settings_group_card.dart';
import 'package:grandmaster_chess/features/settings/presentation/widgets/settings_row_tile.dart';

class SettingsLegalSection extends StatelessWidget {
  const SettingsLegalSection({super.key});

  void _openWeb(BuildContext context, String title, String url) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InAppWebViewScreen(title: title, url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return SettingsGroupCard(
      title: 'legal_about'.tr(),
      children: [
        SettingsRowTile(
          icon: Icons.privacy_tip_rounded,
          badgeColor: const Color(0xFF30B0C7),
          title: 'privacy_policy'.tr(),
          onTap: () => _openWeb(
            context,
            'privacy_policy'.tr(),
            AppLinksConfig.privacyPolicyUrl,
          ),
        ),
        SettingsRowTile(
          icon: Icons.description_rounded,
          badgeColor: const Color(0xFF636366),
          title: 'terms_conditions'.tr(),
          onTap: () => _openWeb(
            context,
            'terms_conditions'.tr(),
            AppLinksConfig.termsConditionsUrl,
          ),
        ),
        SettingsRowTile(
          icon: Icons.code_rounded,
          badgeColor: colors.primaryCta,
          title: 'about_developer'.tr(),
          onTap: () => _openWeb(
            context,
            'about_developer'.tr(),
            AppLinksConfig.aboutDeveloperUrl,
          ),
        ),
      ],
    );
  }
}
