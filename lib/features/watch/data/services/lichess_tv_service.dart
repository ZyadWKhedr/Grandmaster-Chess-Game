import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../domain/entities/tv_channel_models.dart';

class LichessTvService {
  static const _channelMap = <String, String>{
    'topRated': 'Top Rated',
    'bullet': 'Bullet',
    'blitz': 'Blitz',
    'rapid': 'Rapid',
  };

  Future<List<TvChannelGame>> fetchTvChannels() async {
    try {
      final res = await http
          .get(
            Uri.parse('https://lichess.org/api/tv/channels'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return const [];
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final list = <TvChannelGame>[];
      for (final entry in _channelMap.entries) {
        final raw = data[entry.key] as Map<String, dynamic>?;
        if (raw == null) continue;
        final user = raw['user'] as Map<String, dynamic>? ?? const {};
        list.add(
          TvChannelGame(
            channelKey: entry.key,
            channelLabel: entry.value,
            gameId: raw['gameId'] as String? ?? '',
            playerName: user['name'] as String? ?? 'Lichess Player',
            title: user['title'] as String?,
            rating: (raw['rating'] as num?)?.toInt() ?? 2000,
          ),
        );
      }
      return list;
    } catch (_) {
      return const [];
    }
  }

  Future<List<LiveStreamer>> fetchLiveStreamers() async {
    try {
      final res = await http
          .get(
            Uri.parse('https://lichess.org/api/streamer/live'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 6));
      if (res.statusCode != 200) return const [];
      final rawList = jsonDecode(res.body) as List<dynamic>;
      return rawList.take(20).map((item) {
        final m = item as Map<String, dynamic>;
        final stream = m['stream'] as Map<String, dynamic>? ?? const {};
        final streamer = m['streamer'] as Map<String, dynamic>? ?? const {};
        final service = stream['service'] as String? ?? 'twitch';
        final id = m['id'] as String? ?? '';
        final url = service == 'youtube'
            ? 'https://www.youtube.com/channel/${streamer['channelId'] ?? ''}'
            : 'https://www.twitch.tv/${streamer['twitch'] ?? id}';
        return LiveStreamer(
          id: id,
          name: m['name'] as String? ?? id,
          title: m['title'] as String?,
          headline:
              streamer['headline'] as String? ??
              stream['status'] as String? ??
              'Live Chess Stream',
          language: stream['lang'] as String? ?? 'en',
          service: service,
          streamUrl: url,
          avatarUrl: streamer['image'] as String?,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  Stream<TvMoveEvent> streamChannelFeed(String channel) async* {
    final client = http.Client();
    try {
      final req = http.Request(
        'GET',
        Uri.parse('https://lichess.org/api/tv/$channel/feed'),
      );
      final streamed = await client.send(req).timeout(
        const Duration(seconds: 8),
      );
      await for (final line
          in streamed.stream
              .transform(utf8.decoder)
              .transform(const LineSplitter())) {
        if (line.trim().isEmpty) continue;
        final json = jsonDecode(line) as Map<String, dynamic>;
        final type = json['t'] as String?;
        final d = json['d'] as Map<String, dynamic>?;
        if (d == null) continue;
        if (type == 'featured') {
          final players = d['players'] as List<dynamic>? ?? const [];
          final w = players.isNotEmpty
              ? players[0] as Map<String, dynamic>
              : const <String, dynamic>{};
          final b = players.length > 1
              ? players[1] as Map<String, dynamic>
              : const <String, dynamic>{};
          yield TvMoveEvent(
            fen: d['fen'] as String? ??
                'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
            whiteName: (w['user'] as Map?)?['name'] as String?,
            blackName: (b['user'] as Map?)?['name'] as String?,
            whiteRating: (w['rating'] as num?)?.toInt(),
            blackRating: (b['rating'] as num?)?.toInt(),
            whiteClockSec: (w['seconds'] as num?)?.toInt(),
            blackClockSec: (b['seconds'] as num?)?.toInt(),
          );
        } else if (type == 'fen') {
          yield TvMoveEvent(
            fen: d['fen'] as String? ?? '',
            lastMoveUci: d['lm'] as String?,
            whiteClockSec: (d['wc'] as num?)?.toInt(),
            blackClockSec: (d['bc'] as num?)?.toInt(),
          );
        }
      }
    } finally {
      client.close();
    }
  }
}

final lichessTvServiceProvider = Provider<LichessTvService>(
  (_) => LichessTvService(),
);

final tvChannelsProvider = FutureProvider<List<TvChannelGame>>(
  (ref) => ref.watch(lichessTvServiceProvider).fetchTvChannels(),
);

final liveStreamersProvider = FutureProvider<List<LiveStreamer>>(
  (ref) => ref.watch(lichessTvServiceProvider).fetchLiveStreamers(),
);
