import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../settings/presentation/pages/in_app_webview_screen.dart';
import '../../domain/entities/tv_channel_models.dart';
import '../pages/live_tv_board_screen.dart';

class WatchHeader extends StatelessWidget {
  final String text;
  const WatchHeader(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: c.textSecondary,
        ),
      ),
    );
  }
}

class WatchEmptyBox extends StatelessWidget {
  final String msg;
  const WatchEmptyBox(this.msg, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.borderHairline),
      ),
      child: Text(msg, style: TextStyle(fontSize: 13, color: c.textSecondary)),
    );
  }
}

class TvChannelListCard extends StatelessWidget {
  final List<TvChannelGame> channels;
  const TvChannelListCard({super.key, required this.channels});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Material(
      color: c.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < channels.length; i++) ...[
            if (i > 0)
              Divider(height: 0.5, indent: 16, color: c.borderHairline),
            ListTile(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LiveTvBoardScreen(channelGame: channels[i]),
                ),
              ),
              leading: Icon(Icons.live_tv_rounded, color: c.primaryCta),
              title: Text(
                channels[i].channelLabel,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: c.textPrimary,
                ),
              ),
              subtitle: Text(
                '${channels[i].title != null ? '${channels[i].title} ' : ''}${channels[i].playerName} (${channels[i].rating})',
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
              trailing: Icon(Icons.chevron_right, color: c.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class LiveStreamerListCard extends StatelessWidget {
  final List<LiveStreamer> streamers;
  const LiveStreamerListCard({super.key, required this.streamers});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Material(
      color: c.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: c.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < streamers.length; i++) ...[
            if (i > 0)
              Divider(height: 0.5, indent: 16, color: c.borderHairline),
            ListTile(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => InAppWebViewScreen(
                    title: streamers[i].name,
                    url: streamers[i].streamUrl,
                  ),
                ),
              ),
              leading: CircleAvatar(
                backgroundColor: c.surfaceHighlight,
                backgroundImage: streamers[i].avatarUrl != null
                    ? NetworkImage(streamers[i].avatarUrl!)
                    : null,
                child: streamers[i].avatarUrl == null
                    ? Icon(Icons.person, color: c.textSecondary)
                    : null,
              ),
              title: Row(
                children: [
                  if (streamers[i].title != null)
                    Container(
                      margin: const EdgeInsets.only(right: 6),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: c.accentGold.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        streamers[i].title!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: c.accentGold,
                        ),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      streamers[i].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              subtitle: Text(
                '${streamers[i].language.toUpperCase()} • ${streamers[i].headline}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: c.textSecondary),
              ),
              trailing: Icon(
                streamers[i].service == 'youtube'
                    ? Icons.play_circle_outline_rounded
                    : Icons.videocam_outlined,
                color: c.primaryCta,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
