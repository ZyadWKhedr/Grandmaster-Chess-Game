import 'package:flutter/material.dart';
import 'package:grandmaster_chess/core/constants/app_ads_config.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/banner_ad_widget.dart';

class HomeAdDock extends StatelessWidget {
  const HomeAdDock({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppAdsConfig.adsEnabled) return const SizedBox.shrink();
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        border: Border(
          top: BorderSide(color: colors.borderHairline, width: 1),
        ),
      ),
      child: const SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BannerAdWidget(),
          ],
        ),
      ),
    );
  }
}
