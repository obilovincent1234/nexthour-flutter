// Platform router for NextHour app playback.
// Mirrors server-side App\Services\EmbedResolver so the app plays EVERY
// content source the admin can pick: direct media (mp4/m3u8/mkv/webm),
// embed hosts (DoodStream, Streamtape, Dailymotion, VK, OK.ru, Vimeo,
// YouTube/Live, Facebook, Yandex, AnimixPlay, GogoAnime, Drive preview...),
// Dropbox/OneDrive direct, and magnets (native torrent on Android).
// Returns how the caller should play a URL; callers keep their existing
// players (MyCustomPlayer for direct, IFramePlayerPage for embeds).

enum PlayKind { direct, embed, magnet, unknown }

class RoutedSource {
  final PlayKind kind;
  final String url; // normalized playable URL (embed or direct)
  final String provider;
  // Upstream request headers required by some direct hosts (e.g. Referer).
  // Populated by playback-refresh responses; empty for normal stored links.
  final Map<String, String> headers;
  const RoutedSource(this.kind, this.url, this.provider,
      {this.headers = const {}});
}

class PlatformRouter {
  static RoutedSource route(String? raw) {
    final url = (raw ?? '').trim();
    if (url.isEmpty) return const RoutedSource(PlayKind.unknown, '', 'none');
    if (url.startsWith('magnet:')) {
      return RoutedSource(PlayKind.magnet, url, 'webtorrent');
    }
    if (url.startsWith('<iframe')) {
      final m = RegExp(r'''src=["']([^"']+)''').firstMatch(url);
      if (m != null) return route(m.group(1));
      return RoutedSource(PlayKind.embed, url, 'embed');
    }
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) {
      return RoutedSource(PlayKind.unknown, url, 'invalid');
    }
    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();

    // Direct media files — native player (Chewie/video_player).
    if (RegExp(r'\.(mp4|m3u8|webm|mkv|mov|m4v|mpd)(\?|$)')
            .hasMatch(path) ||
        host.contains('cloudflarestream.com')) {
      return RoutedSource(PlayKind.direct, url, 'direct');
    }

    // YouTube (watch/embed/shorts/live/youtu.be) — IFramePlayerPage handles natively.
    final yt = RegExp(
            r'(?:youtube\.com/(?:watch\?(?:.*&)?v=|embed/|v/|shorts/|live/)|youtu\.be/)([A-Za-z0-9_-]{6,})')
        .firstMatch(url);
    if (yt != null) {
      return RoutedSource(
          PlayKind.embed, 'https://www.youtube.com/embed/${yt.group(1)}', 'youtube');
    }
    final vm = RegExp(
            r'(?:vimeo\.com/(?:video/|channels/[^/]+/|groups/[^/]+/videos/)?|player\.vimeo\.com/video/)(\d+)')
        .firstMatch(url);
    if (vm != null) {
      return RoutedSource(
          PlayKind.embed, 'https://player.vimeo.com/video/${vm.group(1)}', 'vimeo');
    }

    // Known embed hosts → normalized embed URL in WebView iframe.
    RoutedSource hit(String provider, String embed) =>
        RoutedSource(PlayKind.embed, embed, provider);

    final dm = RegExp(r'dailymotion\.com/(?:video|embed/video)/([A-Za-z0-9]+)')
            .firstMatch(url) ??
        RegExp(r'dai\.ly/([A-Za-z0-9]+)').firstMatch(url);
    if (dm != null) {
      return hit('dailymotion',
          'https://www.dailymotion.com/embed/video/${dm.group(1)}');
    }
    final fb = RegExp(r'facebook\.com/.*?(?:videos|watch)/?(?:\?v=)?(\d+)')
        .firstMatch(url);
    if (fb != null) {
      return hit(
          'facebook',
          'https://www.facebook.com/plugins/video.php?href=${Uri.encodeComponent(url)}&show_text=false');
    }
    final vk = RegExp(r'vk\.com/video(-?\d+_\d+)').firstMatch(url);
    if (vk != null) {
      return hit('vk', 'https://vk.com/video_ext.php?hash=${vk.group(1)}&hd=2');
    }
    final ok = RegExp(r'ok\.ru/video/(\d+)').firstMatch(url);
    if (ok != null) return hit('okru', 'https://ok.ru/videoembed/${ok.group(1)}');

    final st = RegExp(r'streamtape\.com/(?:v|e)/([A-Za-z0-9]+)').firstMatch(url);
    if (st != null) return hit('streamtape', 'https://streamtape.com/e/${st.group(1)}');
    final dood = RegExp(r'dood\.(?:to|stream|ws|la|watch)/(?:e|d)/([A-Za-z0-9]{6,})')
        .firstMatch(url);
    if (dood != null) return hit('doodstream', 'https://dood.to/e/${dood.group(1)}');
    final fe = RegExp(r'fembed\.com/(?:v|e)/([A-Za-z0-9]+)').firstMatch(url);
    if (fe != null) return hit('fembed', 'https://fembed.com/e/${fe.group(1)}');
    final mx = RegExp(r'mixdrop\.(?:to|ag|ch)/(?:f|e)/([A-Za-z0-9]+)').firstMatch(url);
    if (mx != null) return hit('mixdrop', 'https://mixdrop.to/e/${mx.group(1)}');
    final sb = RegExp(r'streamsb\.(?:net|com)/(?:d|e)/([A-Za-z0-9]+)').firstMatch(url);
    if (sb != null) return hit('streamsb', 'https://streamsb.net/e/${sb.group(1)}');
    final voe = RegExp(r'voe\.(?:sx|un|site)/(?:e|v)/(\w+)').firstMatch(url);
    if (voe != null) return hit('voex', 'https://voe.sx/e/${voe.group(1)}');
    final vd = RegExp(r'vudeo\.net/(?:e|v)/(\w+)').firstMatch(url);
    if (vd != null) return hit('vudeo', 'https://vudeo.net/e/${vd.group(1)}');

    final drive = RegExp(r'drive\.google\.com/file/d/([A-Za-z0-9_-]+)').firstMatch(url);
    if (drive != null) {
      // Preview embed (works without API key); direct uc? links stay direct.
      return hit('googledrive',
          'https://drive.google.com/file/d/${drive.group(1)}/preview');
    }
    if (host.contains('dropbox.com')) {
      final fixed = url.replaceAll(RegExp(r'[?&]dl=\d'), '?dl=1');
      return RoutedSource(PlayKind.direct, fixed, 'dropbox');
    }
    if (host.contains('onedrive.live.com') || host.contains('sharepoint.com')) {
      return RoutedSource(PlayKind.embed, url, 'onedrive');
    }

    const ambig = {
      'animixplay': 'animixplay',
      'gogoanime': 'gogoanime',
      'aniwatch': 'gogoanime',
      'mediashore': 'mediashore',
      'streamwish': 'streamwish',
      'filemoon': 'filemoon',
      'vidsrc': 'vidsrc',
      'yandex': 'yandex',
      'voot': 'voot',
      'twitter': 'twitter',
      'x.com': 'twitter',
    };
    for (final e in ambig.entries) {
      if (url.toLowerCase().contains(e.key)) {
        return RoutedSource(PlayKind.embed, url, e.value);
      }
    }

    if (RegExp(r'^https?://[^/]+/(embed|e|player|v)/').hasMatch(url)) {
      return RoutedSource(PlayKind.embed, url, 'embed');
    }
    // Unknown http(s): iframe embed (existing behaviour for generic hosts).
    return RoutedSource(PlayKind.embed, url, 'embed');
  }

  static bool isMagnet(String? url) =>
      url != null && url.trim().startsWith('magnet:');

  /// Ebook/audio file URLs: magnets must NOT be treated as http files.
  static bool isFileUrl(String? url) =>
      url != null &&
      (url.startsWith('http://') || url.startsWith('https://'));
}
