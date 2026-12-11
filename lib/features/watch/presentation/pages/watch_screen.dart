import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/services/lichess_tv_service.dart';
import '../widgets/watch_widgets.dart';

class WatchScreen extends ConsumerWidget {
  const WatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final channelsAsync = ref.watch(tvChannelsProvider);
    final streamersAsync = ref.watch(liveStreamersProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: c.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: c.backgroundPrimary,
          elevation: 0,
          foregroundColor: c.textPrimary,
          title: Text(
            'watch_live_tv'.tr(),
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                ref.invalidate(tvChannelsProvider);
                ref.invalidate(liveStreamersProvider);
              },
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            WatchHeader('lichess_tv_channels'.tr()),
            channelsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) => const WatchEmptyBox('Unable to load TV channels'),
              data: (channels) => channels.isEmpty
                  ? const WatchEmptyBox('No live TV channels right now (offline?)')
                  : TvChannelListCard(channels: channels),
            ),
            const SizedBox(height: 20),
            WatchHeader('live_chess_streamers'.tr()),
            streamersAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (_, __) =>
                  const WatchEmptyBox('Unable to load live streamers'),
              data: (streamers) => streamers.isEmpty
                  ? const WatchEmptyBox('No streamers online right now')
                  : LiveStreamerListCard(streamers: streamers),
            ),
          ],
        ),
      ),
    );
  }
}
