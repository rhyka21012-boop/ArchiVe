import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'list_reload_provider.dart';
import 'main.dart' show rootNavigatorKey;
import 'random_image_reload_provider.dart';

/// バックグラウンドでサムネを取得中の作品
@immutable
class ThumbnailJob {
  final String url;
  final String title;
  const ThumbnailJob({required this.url, required this.title});
}

/// 保存後のサムネ取得をバックグラウンドで行うキュー。
///
/// 以前は保存時にサムネ取得 (最大 30 秒) を全画面のローディングで待たせていた。
/// 作品は先にサムネなしで保存し、取得できたらあとから書き足す。
/// 取得中の作品はグリッドでぐるぐるを出し、ダウンロード状況のシートにも並べる。
final thumbnailQueueProvider =
    StateNotifierProvider<ThumbnailQueueNotifier, List<ThumbnailJob>>((ref) {
  return ThumbnailQueueNotifier(ref);
});

class ThumbnailQueueNotifier extends StateNotifier<List<ThumbnailJob>> {
  ThumbnailQueueNotifier(this._ref) : super(const []);

  final Ref _ref;
  final Set<String> _cancelled = {};

  /// 非表示の WebView を同時に何枚も開かないよう、1 件ずつ順番に処理する
  Future<void> _chain = Future.value();

  bool isPending(String url) => state.any((j) => j.url == url.trim());

  /// サムネ取得を予約する。同じ URL が取得中なら何もしない
  void enqueue({required String url, required String title}) {
    final u = url.trim();
    if (u.isEmpty || isPending(u)) return;
    _cancelled.remove(u);
    state = [...state, ThumbnailJob(url: u, title: title)];
    _chain = _chain.then((_) => _run(u));
  }

  /// 取得をやめる (作品はサムネなしのまま残る)
  void cancel(String url) {
    final u = url.trim();
    if (!isPending(u)) return;
    _cancelled.add(u);
    _remove(u);
  }

  void cancelAll() {
    for (final j in [...state]) {
      cancel(j.url);
    }
  }

  Future<void> _run(String url) async {
    if (_cancelled.contains(url)) return;
    String? thumb;
    try {
      // 軽いもの (HTML の og:image) を先に試し、取れなければ WebView で描画して探す
      thumb = await _fetchOgImage(url);
      if ((thumb == null || thumb.isEmpty) && !_cancelled.contains(url)) {
        thumb = await _fetchByWebView(url);
      }
    } catch (_) {}
    if (_cancelled.remove(url)) return;
    if (thumb != null && thumb.isNotEmpty) {
      await _persist(url, thumb);
    }
    _remove(url);
    // グリッド・ホームのランダム画像などに反映させる
    _ref.read(randomImageReloadProvider.notifier).state++;
    _ref.read(listReloadProvider.notifier).state++;
  }

  void _remove(String url) {
    state = state.where((j) => j.url != url).toList();
  }

  /// 保存済みの作品にサムネを書き足す。
  /// 取得中に利用者が自分でサムネを設定していたら、それを優先して触らない
  Future<void> _persist(String url, String thumb) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('saved_metadata') ?? [];
    var changed = false;
    final updated = [
      for (final item in list)
        () {
          try {
            final map = jsonDecode(item) as Map<String, dynamic>;
            if (map['url'] != url) return item;
            final current = (map['image'] ?? '').toString();
            if (current.isNotEmpty) return item;
            map['image'] = thumb;
            changed = true;
            return jsonEncode(map);
          } catch (_) {
            return item;
          }
        }(),
    ];
    if (changed) await prefs.setStringList('saved_metadata', updated);
  }
}

/// HTML の og:image / twitter:image を取得する (数百ミリ秒で済むことが多い)
Future<String?> _fetchOgImage(String url) async {
  try {
    final res = await http.get(
      Uri.parse(url),
      headers: {
        'User-Agent':
            'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1',
      },
    ).timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    final html = utf8.decode(res.bodyBytes, allowMalformed: true);
    for (final name in ['og:image', 'twitter:image']) {
      for (final pattern in [
        RegExp(
          '<meta[^>]+(?:property|name)=["\']$name["\'][^>]+content=["\']([^"\'<>]+)["\']',
          caseSensitive: false,
        ),
        RegExp(
          '<meta[^>]+content=["\']([^"\'<>]+)["\'][^>]+(?:property|name)=["\']$name["\']',
          caseSensitive: false,
        ),
      ]) {
        final m = pattern.firstMatch(html);
        final v = m?.group(1)?.trim().replaceAll('&amp;', '&');
        if (v != null && v.isNotEmpty) {
          return Uri.parse(url).resolve(v).toString();
        }
      }
    }
    return null;
  } catch (_) {
    return null;
  }
}

/// JavaScript で組み立てるページ向けに、非表示の WebView で描画して画像を探す。
/// (作品詳細画面にあった取得処理を、画面を閉じても続くよう全体の Overlay に移したもの)
Future<String?> _fetchByWebView(String url) async {
  final overlay = rootNavigatorKey.currentState?.overlay;
  if (overlay == null) return null;
  final completer = Completer<String?>();

  final webView = InAppWebView(
    initialUrlRequest: URLRequest(url: WebUri(url)),
    initialSettings: InAppWebViewSettings(
      javaScriptEnabled: true,
      transparentBackground: true,
    ),
    onLoadStop: (controller, uri) async {
      try {
        const js = """
          (function() {
            var og = document.querySelector('meta[property="og:image"]');
            if (og && og.content) return og.content;
            var item = document.querySelector('meta[itemprop="image"]');
            if (item && item.content) return item.content;
            var video = document.querySelector('video');
            if (video && video.poster) return video.poster;
            var link = document.querySelector('link[rel="image_src"]');
            if (link && link.href) return link.href;
            var imgs = document.querySelectorAll('img');
            for (var i = 0; i < imgs.length; i++) {
              var s = imgs[i].src;
              if (s.includes("/wp-content/uploads")) return s;
            }
            var img = document.querySelector('img');
            if (img && img.src) return img.src;
            return null;
          })();
        """;
        final result = await controller.evaluateJavascript(source: js);
        if (completer.isCompleted) return;
        if (result == null || result == 'null') {
          completer.complete(null);
        } else {
          completer.complete(Uri.parse(url).resolve(result.toString()).toString());
        }
      } catch (_) {
        if (!completer.isCompleted) completer.complete(null);
      }
    },
  );

  final entry = OverlayEntry(
    builder: (_) => Positioned(
      left: 0,
      top: 0,
      width: 1,
      height: 1,
      child: IgnorePointer(child: Opacity(opacity: 0, child: webView)),
    ),
  );
  overlay.insert(entry);
  try {
    return await completer.future
        .timeout(const Duration(seconds: 30), onTimeout: () => null);
  } finally {
    entry.remove();
  }
}
