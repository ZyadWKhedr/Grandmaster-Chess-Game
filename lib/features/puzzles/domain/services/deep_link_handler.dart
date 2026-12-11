import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:grandmaster_chess/features/puzzles/presentation/pages/puzzle_screen.dart';

final appNavigatorKey = GlobalKey<NavigatorState>();

class DeepLinkHandler {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _sub;

  void init() {
    runZonedGuarded(
      () {
        _appLinks.getInitialLink().then((uri) {
          if (uri != null) _handleUri(uri);
        }).catchError((_) {});

        _sub = _appLinks.uriLinkStream.listen(
          _handleUri,
          onError: (_) {},
        );
      },
      (error, _) {
        if (error is MissingPluginException) {
          debugPrint('DeepLinkHandler: native plugin not yet registered.');
        }
      },
    );
  }

  void _handleUri(Uri uri) {
    final segments = uri.pathSegments;
    if (segments.length >= 2 && segments[0] == 'p' && segments[1].isNotEmpty) {
      final puzzleId = segments[1];
      appNavigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => PuzzleScreen(initialPuzzleId: puzzleId),
        ),
      );
    }
  }

  void dispose() {
    _sub?.cancel();
  }
}

final deepLinkHandlerProvider = Provider<DeepLinkHandler>((ref) {
  final handler = DeepLinkHandler();
  ref.onDispose(handler.dispose);
  return handler;
});
