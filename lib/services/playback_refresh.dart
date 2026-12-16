// Playback link refresh client.
//
// Laravel endpoint: POST {api}/playback/refresh {owner_type, owner_id}
// Re-resolves a fresh direct link via the TMDB-Embed-API when a stored
// (signed/temporary) upstream link has expired. Returns the new URL plus
// any headers the upstream requires (e.g. Referer/User-Agent).
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../common/apipath.dart';

class RefreshedSource {
  final String url;
  final Map<String, String> headers;
  const RefreshedSource(this.url, this.headers);
}

class PlaybackRefresher {
  /// ownerType: "movie" | "episode". Returns null on any failure (caller
  /// keeps the original URL/controller state untouched).
  static Future<RefreshedSource?> refresh(String ownerType, int ownerId) async {
    try {
      final uri = Uri.parse('${APIData.domainApiLink}playback/refresh');
      final resp = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'owner_type': ownerType, 'owner_id': ownerId}),
          )
          .timeout(const Duration(seconds: 70)); // Render free cold start
      if (resp.statusCode != 200) return null;
      final data = jsonDecode(resp.body);
      if (data is! Map || data['ok'] != true) return null;
      final url = (data['url'] ?? '').toString();
      if (url.isEmpty) return null;
      final rawHeaders = data['headers'];
      final headers = <String, String>{};
      if (rawHeaders is Map) {
        rawHeaders.forEach((k, v) => headers[k.toString()] = v.toString());
      }
      return RefreshedSource(url, headers);
    } catch (_) {
      return null;
    }
  }
}
