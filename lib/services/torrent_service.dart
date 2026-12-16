import 'dart:async';

import 'package:flutter/services.dart';

/// NextHour free torrent streaming (Android native via libtorrent4j).
/// Web uses WebTorrent.js in the browser; Android uses the native engine
/// behind channel `com.mediacity.nexthour/torrent`. iOS has no native
/// engine yet — magnet titles there fall back to an explanatory toast.
class TorrentService {
  static const MethodChannel _channel =
      MethodChannel('com.mediacity.nexthour/torrent');

  static bool get isMagnet => true;

  static bool looksLikeMagnet(String? url) =>
      url != null && url.trim().startsWith('magnet:');

  /// Starts streaming; resolves with a localhost http URL once the first
  /// pieces are ready (player treats it like any direct link).
  static Future<String?> start(String magnet) async {
    final res = await _channel.invokeMapMethod<String, dynamic>('start', {
      'magnet': magnet,
    });
    final url = res?['url'] as String?;
    final err = res?['error'] as String?;
    if (url == null) {
      throw PlatformException(
        code: 'TORRENT_FAILED',
        message: err ?? 'Torrent failed to start',
      );
    }
    return url;
  }

  static Future<void> stop() async {
    try {
      await _channel.invokeMethod('stop');
    } on PlatformException {
      // engine not registered (e.g. iOS / web) — safe to ignore
    }
  }

  /// Buffering progress events: buffer % ready to play, overall %, bytes/s.
  static Stream<Map<String, dynamic>> get progress async* {
    final controller = StreamController<Map<String, dynamic>>();
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onProgress') {
        controller.add(Map<String, dynamic>.from(call.arguments as Map));
      } else if (call.method == 'onError') {
        controller.addError(
          (call.arguments as Map)['error']?.toString() ?? 'torrent error',
        );
      }
      return null;
    });
    yield* controller.stream;
    await controller.close();
  }
}
