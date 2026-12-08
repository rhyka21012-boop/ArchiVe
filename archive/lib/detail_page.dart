import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' show parse;
import 'package:palette_generator/palette_generator.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:image_picker/image_picker.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:flutter/services.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'activity_service.dart';
import 'download_queue_provider.dart';
import 'thumbnail_queue_provider.dart';
import 'community_tags_service.dart';
import 'download_progress_fab.dart';
import 'offline_quality_picker.dart';
import 'local_video_player_page.dart';
import 'offline_video_path.dart';
import 'mini_player_provider.dart';
import 'browser_session_provider.dart';
import 'offline_cleanup.dart';
import 'video_url_resolver.dart';

import 'view_counter.dart';
import 'premium_detail.dart';
import 'pro_detail.dart';
import 'ai_service.dart';
import 'l10n/app_localizations.dart';
import 'duplicate_url.dart';
import 'unlock_badges.dart';
import 'chara.dart';
import 'tutorial_page.dart';
import 'random_image_reload_provider.dart';
import 'search_result_page.dart';
import "save_limit_helper.dart";
import 'rating_label_provider.dart';
import 'circle_app_bar_icon.dart';
import 'smart_thumbnail.dart';
import 'list_reload_provider.dart';
import 'subscription_prompt_dialog.dart';
import 'grid_page.dart';
import 'http_body_decoder.dart';

class DetailPage extends ConsumerStatefulWidget {
  final String? listName;
  final String? url;
  final String? title;
  final String? image;
  final String? cast;
  final String? genre;
  final String? series;
  final String? label;
  final String? maker;
  final String? memo;
  final String? rating;
  final bool isReadOnly;
  final VoidCallback? onCreated;
  // true の時、URL から自動でタイトルを取得して埋める (クリップボードフックからの遷移用)
  final bool autoFetchTitle;

  const DetailPage({
    super.key,
    this.listName,
    this.url,
    this.title,
    this.image,
    this.cast,
    this.genre,
    this.series,
    this.label,
    this.maker,
    this.memo,
    this.rating,
    this.isReadOnly = false,
    this.onCreated,
    this.autoFetchTitle = false,
  });

  @override
  ConsumerState<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends ConsumerState<DetailPage> {
  late TextEditingController _urlController;
  late TextEditingController _titleController;
  late TextEditingController _castController;
  late TextEditingController _genreController;
  late TextEditingController _seriesController;
  late TextEditingController _labelController;
  late TextEditingController _makerController;
  late TextEditingController _memoController;

  //サムネイル画像のURL (グリッド/リストで表示するもの。カスタム時は file://)
  String? _thumbnailUrl;

  // カスタムサムネ設定後もカルーセル 1 ページ目に表示する
  // 元 URL 由来のサムネ。 (saved_metadata の `original_image` フィールドに永続化)
  String? _originalThumbnailUrl;

  //編集モードの有効無効
  bool isEditing = false;

  /// まだ一度も保存していない新規作成か。保存ボタンの左にオフライン保存の
  /// トグルを出す (保存後は閲覧画面の既存のダウンロードボタンを使う)
  bool _isNewItem = false;

  /// 新規保存と同時にオフライン保存も始めるか
  bool _offlineOnSave = false;

  //選択中の評価
  String? selectedRating;

  //背景の初期色
  Color _dominantColor = Colors.transparent;

  //視聴数カウント
  int count = 0;

  //新旧比較用のURL
  late String _originalUrl;

  //サムネ押下時のアニメーション
  bool _isPressed = false;

  //メモ欄
  // {'type': 'text'|'image', 'content': String}
  List<Map<String, dynamic>> memoItems = [];

  //final FocusNode _focusNode = FocusNode();

  bool _isPremium = false;
  bool _isPro = false;
  // 非 Pro 向けに「タグ提案 FAB」を今日だけ非表示にするフラグ
  // (ユーザーが FAB 右上の × を押した日付を prefs に保存し翌日には自動復帰)
  bool _aiFabHiddenToday = false;
  // 非 Pro 向けの タグ提案 1日1回制限用: 最終利用日 (yyyy-MM-dd)
  String? _aiLastUsedDate;
  static const _kPrefAiFabHiddenDate = 'ai_fab_hidden_date';
  static const _kPrefAiLastUsedDate = 'ai_last_used_date';

  //ローカル画像
  //表示されているページ数保持
  int _localImageCorrentIndex = 1;
  //最大ページ数保持
  int _localImageMaxIndex = 1;

  //リスト一覧
  List<String> _listNames = [];
  String? isSelectedValue;


  //選択なし
  static const String noneListValue = '__none__';

  //チュートリアル用
  final GlobalKey _urlFieldKey = GlobalKey();
  final GlobalKey _fetchTitleKey = GlobalKey();
  final GlobalKey _saveIconKey = GlobalKey();
  Rect? _urlRect;
  Rect? _fetchRect;
  Rect? _saveRect;

  //スクロールコントローラ
  //final ScrollController _scrollController = ScrollController();

  //タイトルフェチ中判定
  bool _isFetchingTitle = false;
  bool _isFetchingAi = false;

  // AppBar/FAB: Twitter風 - 下スクロールで隠す、上スクロールで表示
  final ScrollController _detailScrollController = ScrollController();
  bool _showChrome = true;
  double _lastScrollOffset = 0;

  RewardedAd? _rewardedAd;

  bool _isLoadingThumbnail = false;
  bool _showSkipButton = false;
  // バックグラウンド (init / URL focus-out) 起点の非表示フェッチと
  // 保存時起点のフェッチを1本のフューチャで管理し、二重発火を防ぐ
  Future<void>? _thumbnailFetchFuture;
  // 既に取得済み or 取得試行済みの URL (URL 変更時に再取得を許可するために比較)
  String? _thumbnailUrlSource;
  // URL 欄フォーカス変化を検知するためのフォーカスノード
  final FocusNode _urlFocusNode = FocusNode();
  bool _cancelThumbnailFetch = false;
  Timer? _skipTimer;

  void _loadAd() {
    String adUnitId;

    const bool isTest = false; // ←テスト時だけtrueにする

    if (isTest) {
      adUnitId = 'ca-app-pub-3940256099942544/1712485313';
    } else if (Platform.isAndroid) {
      adUnitId = 'ca-app-pub-8268997781284735/8948638186';
    } else if (Platform.isIOS) {
      adUnitId = 'ca-app-pub-8268997781284735/5356923320';
    } else {
      return;
    }

    RewardedAd.load(
      adUnitId: adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;

          /// ⭐ 見終わったら自動再ロード（超重要）
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadAd();
            },
            onAdFailedToShowFullScreenContent: (ad, _) {
              ad.dispose();
              _loadAd();
            },
          );
        },
        onAdFailedToLoad: (_) {
          _rewardedAd = null;
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _initializeControllers();

    // Twitter風スクロール検知：下スクロールで隠す、上スクロール（または最上部）で表示
    _detailScrollController.addListener(() {
      final offset = _detailScrollController.offset;
      if (offset <= 40) {
        if (!_showChrome) setState(() => _showChrome = true);
      } else if (offset > _lastScrollOffset + 8 && _showChrome) {
        setState(() => _showChrome = false);
      } else if (offset < _lastScrollOffset - 8 && !_showChrome) {
        setState(() => _showChrome = true);
      }
      _lastScrollOffset = offset;
    });
    //_initializeFirebase();

    if ((widget.image == null || widget.image!.isEmpty) && widget.url != null) {
      //_initializeThumbnail(widget.url!); //URLから取得
    } else {
      _thumbnailUrl = widget.image; //保存済み画像を使う
    }
    // 元 URL 由来サムネ (カスタムサムネ後もカルーセル 1 ページ目で表示するもの)
    // を saved_metadata から復元。無ければ widget.image がまだ URL 由来なら
    // それを採用 (最初にサムネ設定するとき用のシード)。
    // ignore: unawaited_futures
    _loadOriginalThumbnail();

    // パレット生成は最初のフレーム後に遅延して、初期表示の待ち時間に含めない
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _updatePalette();
    });

    _loadAd();

    _originalUrl = widget.url ?? '';
    _urlController.text = _originalUrl;
    unawaited(_detectNewItem());
    _controllers['cast'] = _castController;
    _controllers['genre'] = _genreController;
    _controllers['series'] = _seriesController;
    _controllers['label'] = _labelController;
    _controllers['maker'] = _makerController;

    for (final key in _controllers.keys) {
      _focusNodes[key] = FocusNode();
      _hashButtonFocusNodes[key] = FocusNode(
        skipTraversal: true,
        canRequestFocus: false,
      );
    }

    for (final key in _controllers.keys) {
      _controllers[key]!.addListener(() => _onFieldChanged(key));
    }

    _checkSubscriptionStatus();
    _loadAiFabHiddenState();

    _loadLists();

    _loadLocalImages();

    // クリップボードフックからの遷移時など、URL のみ渡された場合に
    // タイトルも自動でフェッチしてフィールドに埋める
    if (widget.autoFetchTitle &&
        (widget.title == null || widget.title!.trim().isEmpty) &&
        (widget.url != null && widget.url!.trim().isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _fetchTitleFromUrl();
      });
    }

    // URL 欄のフォーカスが外れたタイミングで、まだ未取得ならサムネを
    // バックグラウンドでフェッチしておく (保存押下時の待ち時間短縮)
    _urlFocusNode.addListener(() {
      if (_urlFocusNode.hasFocus) return;
      if (!isEditing) return;
      final url = _urlController.text.trim();
      if (url.isEmpty) return;
      _startBackgroundThumbnailFetch(url);
    });

    // URL があらかじめ入っている場合は開いた直後にバックグラウンドで取得開始
    if (widget.url != null &&
        widget.url!.trim().isNotEmpty &&
        (widget.image == null || widget.image!.isEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _startBackgroundThumbnailFetch(widget.url!);
      });
    }

    // ローカル動画パス (オフライン再生用) のキャッシュを初期化
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshLocalVideoCache();
    });
    // ダウンロードキューの変化を監視: 完了時はキャッシュ更新、失敗時は通知
    ref.listenManual<List<DownloadTask>>(downloadQueueProvider, (prev, next) {
      final url = _urlController.text.trim();
      if (url.isEmpty) return;
      final prevList = prev ?? const <DownloadTask>[];
      // このアイテム宛で「今回 completed / failed に変わった」タスクを検出
      for (final t in next) {
        if (t.itemUrl != url) continue;
        final wasFinished = prevList.any((p) =>
            p.id == t.id &&
            (p.status == DownloadStatus.completed ||
                p.status == DownloadStatus.failed));
        if (wasFinished) continue;
        if (t.status == DownloadStatus.completed) {
          _refreshLocalVideoCache();
        } else if (t.status == DownloadStatus.failed) {
          _showDownloadFailedMessage(t.error);
        }
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final step = ref.read(tutorialStepProvider);

      if (step == TutorialStep.createItem) {
        ref.read(tutorialStepProvider.notifier).state = TutorialStep.inputUrl;
      }

      if (ref.read(tutorialStepProvider.notifier).state ==
          TutorialStep.inputUrl) {
        _urlController.text =
            'https://www.youtube.com/watch?v=sPyAQQklc1s';
      }

      final ctx = _urlFieldKey.currentContext;
      if (ctx != null) {
        _urlRect = getRectFromKey(_urlFieldKey, context);
        _fetchRect = getRectFromKey(_fetchTitleKey, context);
        _saveRect = getRectFromKey(_saveIconKey, context);
        setState(() {});
      }
    });
  }

  void _initializeControllers() {
    _urlController = TextEditingController(text: widget.url ?? '');
    _titleController = TextEditingController(text: widget.title ?? '');
    _castController = TextEditingController(text: widget.cast ?? '');
    _genreController = TextEditingController(text: widget.genre ?? '');
    _seriesController = TextEditingController(text: widget.series ?? '');
    _labelController = TextEditingController(text: widget.label ?? '');
    _makerController = TextEditingController(text: widget.maker ?? '');
    _memoController = TextEditingController(text: widget.memo ?? '');
    selectedRating = widget.rating;
    isEditing = !widget.isReadOnly;
    _snapshotEditFields();
  }

  /// 編集中の入力内容の「保存済みスナップショット」を撮る。
  /// 保存 or 破棄後にリセット、保存漏れダイアログの差分判定に使う。
  Map<String, String?> _lastSavedSnapshot = const {};
  void _snapshotEditFields() {
    _lastSavedSnapshot = {
      'url': _urlController.text,
      'title': _titleController.text,
      'cast': _castController.text,
      'genre': _genreController.text,
      'series': _seriesController.text,
      'label': _labelController.text,
      'maker': _makerController.text,
      'memo': _memoController.text,
      'rating': selectedRating,
      'listName': isSelectedValue,
    };
  }

  bool _hasUnsavedChanges() {
    if (_lastSavedSnapshot.isEmpty) return false;
    if (_lastSavedSnapshot['url'] != _urlController.text) return true;
    if (_lastSavedSnapshot['title'] != _titleController.text) return true;
    if (_lastSavedSnapshot['cast'] != _castController.text) return true;
    if (_lastSavedSnapshot['genre'] != _genreController.text) return true;
    if (_lastSavedSnapshot['series'] != _seriesController.text) return true;
    if (_lastSavedSnapshot['label'] != _labelController.text) return true;
    if (_lastSavedSnapshot['maker'] != _makerController.text) return true;
    if (_lastSavedSnapshot['memo'] != _memoController.text) return true;
    if (_lastSavedSnapshot['rating'] != selectedRating) return true;
    if (_lastSavedSnapshot['listName'] != isSelectedValue) return true;
    return false;
  }

  /// 未保存の変更があれば「保存されていません」ダイアログを出し、
  /// 「破棄」を選ばれた場合のみ true (画面遷移許可) を返す。
  /// 未編集モード or 差分なしの場合は即 true。
  Future<bool> _confirmDiscardIfDirty() async {
    if (!isEditing) return true;
    if (!_hasUnsavedChanges()) return true;
    final l = L10n.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final result = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: colorScheme.secondary,
        title: Center(
          child: Text(
            l.detail_page_unsaved_title,
            textAlign: TextAlign.center,
          ),
        ),
        content: Text(
          l.detail_page_unsaved_body,
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            style: ButtonStyle(
              elevation: MaterialStateProperty.all(0),
              backgroundColor: MaterialStateProperty.all(Colors.grey[300]),
              foregroundColor: MaterialStateProperty.all(Colors.black),
              shape: MaterialStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, true),
            style: ButtonStyle(
              elevation: MaterialStateProperty.all(0),
              backgroundColor: MaterialStateProperty.all(colorScheme.primary),
              foregroundColor: MaterialStateProperty.all(Colors.white),
              shape: MaterialStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            child: Text(l.detail_page_unsaved_discard),
          ),
        ],
      ),
    );
    return result == true;
  }

  /*
  Future<void> _initializeFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      await FirebaseAuth.instance.signInAnonymously();
    }
  }
  */

  /// URL 入力直後や URL 欄フォーカスアウト時に呼ぶバックグラウンドフェッチ。
  /// - ローディングUIは出さない
  /// - フェッチ結果は _thumbnailUrl にセットするのみで、prefs への永続化はしない
  ///   (ユーザーが保存ボタンを押した時に既存の保存フローで書き込まれる)
  void _startBackgroundThumbnailFetch(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;
    // 既存の画像 (widget.image) がある場合はフェッチしない
    if (widget.image != null && widget.image!.isNotEmpty) return;
    // このURLで既にサムネ取得済み
    if (_thumbnailUrl != null &&
        _thumbnailUrl!.isNotEmpty &&
        _thumbnailUrlSource == trimmed) {
      return;
    }
    // 既にフェッチ中
    if (_thumbnailFetchFuture != null) return;
    _thumbnailFetchFuture =
        _runThumbnailFetch(trimmed, showUi: false, persist: false);
  }

  /// サムネフェッチ本体。showUi/persist で挙動を切り替える。
  Future<void> _runThumbnailFetch(
    String url, {
    required bool showUi,
    required bool persist,
  }) async {
    _cancelThumbnailFetch = false;
    if (showUi) {
      setState(() {
        _isLoadingThumbnail = true;
        _showSkipButton = false;
      });
      _skipTimer?.cancel();
      _skipTimer = Timer(const Duration(seconds: 3), () {
        if (!mounted) return;
        setState(() {
          _showSkipButton = true;
        });
      });
    }
    try {
      final thumb = await fetchThumbnailByWebView(url);
      if (!mounted || _cancelThumbnailFetch) return;
      if (thumb != null && thumb.isNotEmpty) {
        setState(() {
          _thumbnailUrl = thumb;
          _thumbnailUrlSource = url;
        });
        if (persist) {
          await _saveChanges(exitEditMode: false);
        }
      } else {
        // 空 URL でも「この URL は試した」記録は残さない
        // (失敗時は次回同一 URL でも再フェッチできるようにする)
      }
    } finally {
      _thumbnailFetchFuture = null;
      _skipTimer?.cancel();
      if (mounted && showUi) {
        setState(() {
          _isLoadingThumbnail = false;
          _showSkipButton = false;
        });
      }
    }
  }

  /// URL 未指定、または指定 URL がまだ保存されていなければ新規作成とみなす
  /// (クリップボードや共有から URL 入りで開かれる新規作成もあるため、URL の有無だけでは決めない)
  Future<void> _detectNewItem() async {
    final url = widget.url?.trim() ?? '';
    var isNew = url.isEmpty;
    if (!isNew) {
      final prefs = await SharedPreferences.getInstance();
      isNew = !DuplicateUrl.exists(
        prefs.getStringList('saved_metadata') ?? const [],
        url,
      );
    }
    if (mounted && isNew != _isNewItem) setState(() => _isNewItem = isNew);
  }

  /// 保存済みデータからサムネを読み直して表示に反映する
  Future<void> _reloadThumbnailFromSaved(String url) async {
    final prefs = await SharedPreferences.getInstance();
    for (final item in prefs.getStringList('saved_metadata') ?? const []) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        if (map['url'] != url) continue;
        final image = (map['image'] ?? '').toString();
        if (image.isNotEmpty && mounted) {
          setState(() {
            _thumbnailUrl = image;
            _thumbnailUrlSource = url;
          });
        }
        return;
      } catch (_) {}
    }
  }

  //サムネ取得をスキップ
  void _skipThumbnail() async {
    _cancelThumbnailFetch = true;
    _skipTimer?.cancel();

    if (!mounted) return;

    setState(() {
      _isLoadingThumbnail = false;
      _showSkipButton = false;
    });

    // サムネなしで保存
    await _saveChanges(exitEditMode: false);
  }

  //****サムネイル取得処理****
  Future<String?> fetchThumbnailByWebView(String url) async {
    final Completer<String?> completer = Completer();

    // Invisible WebView を作る
    final InAppWebView webView = InAppWebView(
      initialUrlRequest: URLRequest(url: WebUri(url)),
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        transparentBackground: true,
      ),
      onLoadStop: (controller, uri) async {
        try {
          final js = """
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

          if (!completer.isCompleted) {
            if (result == null || result == "null") {
              completer.complete(null);
            } else {
              String resolved =
                  Uri.parse(url).resolve(result.toString()).toString();
              completer.complete(resolved);
            }
          }
        } catch (_) {
          if (!completer.isCompleted) completer.complete(null);
        }
      },
    );

    // WebView を非表示で画面に追加する
    OverlayEntry entry = OverlayEntry(
      builder: (_) {
        return Positioned(
          left: 0,
          top: 0,
          width: 1,
          height: 1,
          child: Opacity(opacity: 0.0, child: webView),
        );
      },
    );

    Overlay.of(context).insert(entry);

    // タイムアウト 10秒
    return completer.future
        .timeout(
          Duration(seconds: 30),
          onTimeout: () {
            entry.remove();
            return null;
          },
        )
        .whenComplete(() {
          entry.remove();
        });
  }

  //入力情報を保存
  Future<void> _saveChanges({bool exitEditMode = true}) async {
    // 保存ボタンでの初回保存か (評価タップ等の自動保存では対象外)
    final firstExplicitSave = exitEditMode && _isNewItem;
    final prefs = await SharedPreferences.getInstance();
    final newUrl = _urlController.text.trim();
    final colorScheme = Theme.of(context).colorScheme;

    // URLが入力されているかチェック
    if (newUrl.isEmpty) {
      await showDialog<void>(
        context: context,
        builder:
            (context) => AlertDialog(
              backgroundColor: colorScheme.secondary,
              title: Text(
                L10n.of(context)!.detail_page_url_empty,
                textAlign: TextAlign.center,
              ),
              content: Text(
                L10n.of(context)!.detail_page_input_url,
                textAlign: TextAlign.center,
              ),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ButtonStyle(
                    elevation: MaterialStateProperty.all(0),
                    backgroundColor: MaterialStateProperty.all(
                      colorScheme.primary,
                    ),
                    foregroundColor: MaterialStateProperty.all(Colors.black),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  child: Text(L10n.of(context)!.ok),
                ),
              ],
            ),
      );
      return; // 保存処理を中断
    }

    // 新規作成や URL の変更で、別の保存済み作品と同じ URL になる場合は
    // 黙って混ぜずに上書きするか確認する
    if (_originalUrl.trim() != newUrl &&
        DuplicateUrl.exists(
          prefs.getStringList('saved_metadata') ?? [],
          newUrl,
        )) {
      if (!await DuplicateUrl.confirmOverwrite(context)) return;
      if (!mounted) return;
    }

    // URLが変更されている場合の処理
    if (widget.url != null && _originalUrl.trim() != newUrl) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              backgroundColor: colorScheme.secondary,
              title: Text(L10n.of(context)!.detail_page_url_changed),
              content: Text(L10n.of(context)!.detail_page_url_changed_note),
              actionsAlignment: MainAxisAlignment.center,
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, false),
                  style: ButtonStyle(
                    elevation: MaterialStateProperty.all(0),
                    backgroundColor: MaterialStateProperty.all(
                      Colors.grey[300],
                    ),
                    foregroundColor: MaterialStateProperty.all(Colors.black),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  child: Text(L10n.of(context)!.cancel),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ButtonStyle(
                    elevation: MaterialStateProperty.all(0),
                    backgroundColor: MaterialStateProperty.all(
                      colorScheme.primary,
                    ),
                    foregroundColor: MaterialStateProperty.all(Colors.white),
                    shape: MaterialStateProperty.all(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  child: Text(L10n.of(context)!.ok),
                ),
              ],
            ),
      );

      if (confirmed != true) return;

      /// 作品数上限チェック
      if (!await SaveLimitHelper.canSave(context, _rewardedAd, ref)) {
        _loadAd();
        return;
      }

      _originalUrl = newUrl;
    }

    String? toSaveListName;

    if (isSelectedValue == noneListValue) {
      toSaveListName = '';
    } else {
      toSaveListName = isSelectedValue;
    }

    final data = {
      'listName': toSaveListName,
      'url': _urlController.text,
      'title': _titleController.text,
      // _thumbnailUrl は「サムネにする」で更新されるので widget.image より優先。
      // (widget.image は DetailPage 生成時の固定値なのでユーザー操作後は古い)
      'image': _thumbnailUrl ?? widget.image,
      'cast': _castController.text,
      'genre': _genreController.text,
      'series': _seriesController.text,
      'label': _labelController.text,
      'maker': _makerController.text,
      'memo': _memoController.text,
      'rating': selectedRating,
    };

    final savedList = prefs.getStringList('saved_metadata') ?? [];
    final updatedList = <String>[];
    bool found = false;

    for (final item in savedList) {
      final map = jsonDecode(item) as Map<String, dynamic>;
      if (map['url'] == _urlController.text) {
        // 既存マップを data で置き換えると、data に含まれないフィールド
        // (localVideoPath / localVideoSize / localVideoDownloadedAt などの
        //  オフライン動画情報や original_image) が保存のたびに失われる。
        // 評価タップやサムネ再取得でも _saveChanges は走るため、
        // 既存フィールドを保持したまま data の内容だけ上書きする。
        map.addAll(data);
        updatedList.add(jsonEncode(map));
        found = true;
      } else {
        updatedList.add(item);
      }
    }

    if (!found) updatedList.add(jsonEncode(data));
    bool success = await prefs.setStringList('saved_metadata', updatedList);

    if (exitEditMode) {
      // サムネが未取得なら、保存は待たせずにバックグラウンドで取得する
      // (以前はここで最大 30 秒、全画面のローディングで待たせていた)
      final hasThumb = (data['image'] ?? '').toString().isNotEmpty;
      if (!hasThumb && _urlController.text.trim().isNotEmpty) {
        _cancelThumbnailFetch = true;
        ref.read(thumbnailQueueProvider.notifier).enqueue(
              url: _urlController.text,
              title: _titleController.text,
            );
      }
      setState(() => isEditing = false);
    }

    //保存完了時
    if (success) {
      // 以降の自動保存 (評価タップ・サムネ取得など) で、自分自身を
      // 重複として確認しないよう、保存した URL を基準にする
      _originalUrl = _urlController.text.trim();
      // 保存済みスナップショット更新 → 以降 unsaved diff が無い状態に
      _snapshotEditFields();
      // 新規保存 (URL 一致なし = 追加) のみ ActivityService に記録
      if (!found) {
        // ignore: unawaited_futures
        ActivityService.incrementSaveCount();
      }
      //RandomImageを更新
      ref.read(randomImageReloadProvider.notifier).state++;
      // 検索画面のタグ一覧 / リスト画面のカウント等を即再構築させる
      ref.read(listReloadProvider.notifier).state++;

      widget.onCreated?.call(); //作成処理の最後に親に通知

      // 「みんなのタグ」に協力している人だけ、この作品のタグを匿名で送る
      unawaited(CommunityTagsService.contributeIfConsented(data));

      var startedOffline = false;
      if (firstExplicitSave) {
        final startOffline = _offlineOnSave;
        setState(() {
          _isNewItem = false;
          _offlineOnSave = false;
        });
        if (startOffline) {
          // 既存のダウンロードボタンと同じ流れ (権利の確認 → 画質選択 → 開始)
          await _handleOfflineDownload();
          startedOffline = true;
        }
      }

      // 保存完了後にレビュー促進。
      // オフライン保存の確認と続けて出ると重なるので、そのときは出さない
      if (!startedOffline) await _maybeShowReviewPrompt();
    } else {}

    await _saveLocalImages();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _titleController.dispose();
    _castController.dispose();
    _genreController.dispose();
    _seriesController.dispose();
    _labelController.dispose();
    _makerController.dispose();
    _memoController.dispose();
    _detailScrollController.dispose();
    for (final focusNode in _focusNodes.values) {
      focusNode.dispose();
    }
    for (final focusNode in _hashButtonFocusNodes.values) {
      focusNode.dispose();
    }
    for (final node in _clearFocusNodes.values) {
      node.dispose();
    }
    _urlFocusNode.dispose();
    _skipTimer?.cancel();
    super.dispose();
  }

  // 編集モード時の AppBar (削除 / ブラウザ / 保存など従来のアクション)
  AppBar _buildEditingAppBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final chipBg = Colors.white.withValues(alpha: 0.9);
    return AppBar(
      backgroundColor: const Color(0xFF121212).withOpacity(0.3),
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: CircleAppBarIcon(
        icon: Icons.arrow_back,
        onPressed: () async {
          if (!await _confirmDiscardIfDirty()) return;
          if (!mounted) return;
          Navigator.of(context).maybePop();
        },
        backgroundColor: chipBg,
      ),
      title: Text(
        L10n.of(context)!.detail_page_item_detail,
        style: const TextStyle(color: Colors.white),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        CircleAppBarIcon(
          icon: Icons.delete,
          tooltip: L10n.of(context)!.detail_page_delete,
          onPressed: _confirmDelete,
          backgroundColor: chipBg,
        ),
        // 新規作成のときだけ、保存と同時にオフライン保存するかを選べる
        if (_isNewItem)
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 6, left: 4),
            child: _offlineToggle(colorScheme, chipBg),
          ),
        Padding(
          key: _saveIconKey,
          padding:
              const EdgeInsets.only(right: 12, top: 6, bottom: 6, left: 4),
          child: _pillButton(
            label: L10n.of(context)!.detail_page_save,
            bg: colorScheme.primary,
            fg: Colors.white,
            onTap: _saveChanges,
          ),
        ),
      ],
    );
  }

  // 閲覧モード時の AppBar (円形バック / タイトル / 共有ピル / 編集ピル)
  AppBar _buildReadOnlyAppBar(BuildContext context, ColorScheme colorScheme) {
    // パレット由来の背景に対しても読みやすい文字色を選ぶ
    final headerTextColor = _dominantColor == Colors.transparent
        ? Colors.black87
        : (_dominantColor.computeLuminance() > 0.5
            ? Colors.black87
            : Colors.white);
    final chipBg = headerTextColor == Colors.white
        ? Colors.white.withValues(alpha: 0.9)
        : Colors.white;
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: Padding(
        padding: const EdgeInsets.only(left: 8, top: 6, bottom: 6),
        child: Material(
          color: chipBg,
          shape: const CircleBorder(),
          elevation: 1,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => Navigator.pop(context),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(Icons.arrow_back, size: 20, color: Colors.black87),
            ),
          ),
        ),
      ),
      title: Text(
        L10n.of(context)!.detail_page_item_detail,
        style: TextStyle(
          color: headerTextColor,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      actions: [
        _buildDownloadAppBarIcon(chipBg),
        CircleAppBarIcon(
          icon: Icons.open_in_new,
          tooltip: L10n.of(context)!.detail_page_access,
          onPressed: _launchUrl,
          backgroundColor: chipBg,
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12, top: 6, bottom: 6, left: 4),
          child: _pillButton(
            label: L10n.of(context)!.detail_page_modify,
            bg: colorScheme.primary,
            fg: Colors.white,
            onTap: () => setState(() => isEditing = true),
          ),
        ),
      ],
    );
  }

  /// 新規保存時のオフライン保存トグル。オンでテーマ色、オフで白
  Widget _offlineToggle(ColorScheme colorScheme, Color chipBg) {
    final on = _offlineOnSave;
    final fg = on ? Colors.white : Colors.black87;
    return Material(
      color: on ? colorScheme.primary : chipBg,
      borderRadius: BorderRadius.circular(22),
      elevation: 1,
      shadowColor: Colors.black26,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => setState(() => _offlineOnSave = !_offlineOnSave),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                on ? Icons.download_done : Icons.download_outlined,
                size: 16,
                color: fg,
              ),
              const SizedBox(width: 4),
              Text(
                L10n.of(context)!.detail_page_offline,
                style: TextStyle(
                  color: fg,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillButton({
    required String label,
    required Color bg,
    required Color fg,
    required VoidCallback onTap,
  }) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(22),
      elevation: 1,
      shadowColor: Colors.black26,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // 評価アイコン3種 (編集/閲覧モード共通)
  Widget _buildRatingSection(ColorScheme colorScheme, {bool showLabel = true}) {
    final labels = ref.watch(ratingLabelsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel)
          Text(
            L10n.of(context)!.detail_page_rate,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimary,
            ),
          ),
        // 3等分の Expanded スロットに割り当てることで、評価名の長さに関わらず
        // ボタン位置が固定される。長い名前は省略表示。
        Row(
          children: [
            Expanded(
              child: _ratingButton(
                'critical',
                ratingLabelOf(context, labels, kRatingCritical),
                'assets/icons/critical.png',
                'assets/icons/critical_gray.png',
              ),
            ),
            Expanded(
              child: _ratingButton(
                'normal',
                ratingLabelOf(context, labels, kRatingNormal),
                'assets/icons/normal.png',
                'assets/icons/normal_gray.png',
              ),
            ),
            Expanded(
              child: _ratingButton(
                'maniac',
                ratingLabelOf(context, labels, kRatingManiac),
                'assets/icons/maniac.png',
                'assets/icons/maniac_gray.png',
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 閲覧モードのタイトル (太字大 - サブタイトルは廃止)
  Widget _buildReadOnlyTitle(ColorScheme colorScheme) {
    final title = _titleController.text.trim().isEmpty
        ? (widget.url ?? '')
        : _titleController.text.trim();
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: colorScheme.onPrimary,
          height: 1.3,
        ),
      ),
    );
  }

  /// タグ名 (利用者が付け替えていればそれを使う)。
  ///
  /// 既定値を引数で受けるのは、同じタグでも画面ごとに別の訳語が割り当てられて
  /// いるため。呼び出し元のキーをそのまま渡すことで、名前を変えていない
  /// 利用者の表示は一切変わらない。
  String _tagLabel(String category, String fallback) =>
      tagLabelOr(ref.watch(tagLabelsProvider), category, fallback);

  /// 入力欄の見出し。カスタム名があるときだけ「○○ (#で複数入力)」を組み立てる。
  String _tagFieldLabel(String category, String fallback) {
    final custom = ref.watch(tagLabelsProvider)[category];
    if (custom == null) return fallback;
    return L10n.of(context)!.detail_page_tag_multi(custom);
  }

  /// 入力欄の placeholder。
  /// 既定文は訳ごとに語形が違う (仏語は見出し "Distribution" に対し
  /// placeholder が "#Acteur1") ため、未設定時は既存の文言に触らない。
  String _tagFieldHint(String category, String fallback) {
    final custom = ref.watch(tagLabelsProvider)[category];
    if (custom == null) return fallback;
    return L10n.of(context)!.detail_page_tag_placeholder(custom);
  }

  // 閲覧モードの情報カード (リスト / URL / 出演 / ジャンル / シリーズ / メーカー / レーベル)
  Widget _buildReadOnlyInfoCard(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final url = _urlController.text.trim();
    final rows = <_InfoRowSpec>[
      if ((widget.listName ?? '').isNotEmpty)
        _InfoRowSpec(L10n.of(context)!.detail_page_list, widget.listName!),
      if (url.isNotEmpty)
        _InfoRowSpec(
          'URL',
          url,
          trailing: _CopyIconButton(
            value: url,
            iconColor: isDark ? Colors.white70 : Colors.grey.shade500,
            copiedLabel: L10n.of(context)!.detail_page_copied,
          ),
        ),
      if (_castController.text.trim().isNotEmpty)
        _InfoRowSpec(
          _tagLabel(kTagCast, L10n.of(context)!.detail_page_cast_short),
          _castController.text.trim(),
          tags: _parseHashtags(_castController.text),
          tagCategory: 'cast',
        ),
      if (_genreController.text.trim().isNotEmpty)
        _InfoRowSpec(
          _tagLabel(kTagGenre, L10n.of(context)!.detail_page_genre_short),
          _genreController.text.trim(),
          tags: _parseHashtags(_genreController.text),
          tagCategory: 'genre',
        ),
      if (_seriesController.text.trim().isNotEmpty)
        _InfoRowSpec(
          _tagLabel(kTagSeries, L10n.of(context)!.detail_page_series_short),
          _seriesController.text.trim(),
          tags: _parseHashtags(_seriesController.text),
          tagCategory: 'series',
        ),
      if (_makerController.text.trim().isNotEmpty)
        _InfoRowSpec(
          _tagLabel(kTagMaker, L10n.of(context)!.detail_page_maker_short),
          _makerController.text.trim(),
          tags: _parseHashtags(_makerController.text),
          tagCategory: 'maker',
        ),
      if (_labelController.text.trim().isNotEmpty)
        _InfoRowSpec(
          _tagLabel(kTagLabel, L10n.of(context)!.detail_page_label_short),
          _labelController.text.trim(),
          tags: _parseHashtags(_labelController.text),
          tagCategory: 'label',
        ),
      if (_memoController.text.trim().isNotEmpty)
        _InfoRowSpec(
          L10n.of(context)!.detail_page_memo,
          _memoController.text.trim(),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();

    final cardBg = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    final labelColor = isDark ? Colors.white60 : Colors.grey.shade500;
    final valueColor = isDark ? Colors.white : Colors.black87;
    final dividerColor =
        isDark ? Colors.white.withValues(alpha: 0.08) : Colors.grey.shade200;

    return Material(
      color: cardBg,
      borderRadius: BorderRadius.circular(16),
      elevation: isDark ? 0 : 3,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            for (int i = 0; i < rows.length; i++) ...[
              if (i > 0) Divider(height: 1, color: dividerColor),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 76,
                      child: Text(
                        rows[i].label,
                        style: TextStyle(fontSize: 13, color: labelColor),
                      ),
                    ),
                    Expanded(
                      child: rows[i].tags != null
                          ? Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final t in rows[i].tags!)
                                  _InfoTagChip(
                                    label: t,
                                    isDark: isDark,
                                    onTap: rows[i].tagCategory == null
                                        ? null
                                        : () => _openTagSearch(
                                              category: rows[i].tagCategory!,
                                              tag: t,
                                            ),
                                  ),
                              ],
                            )
                          : Text(
                              rows[i].value,
                              style: TextStyle(
                                fontSize: 14,
                                color: valueColor,
                                fontWeight: FontWeight.w600,
                                height: 1.35,
                              ),
                            ),
                    ),
                    if (rows[i].trailing != null) ...[
                      const SizedBox(width: 8),
                      rows[i].trailing!,
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// 閲覧モードのタグ (#hoge) タップ → アプリ内検索の結果画面へ遷移。
  /// `selectedItems: {category: [tag]}` で GridPage を開く。
  void _openTagSearch({required String category, required String tag}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GridPage(
          selectedItems: {category: [tag]},
          searchText: '',
          rating: '',
          listName: '',
          fromSearch: true,
        ),
      ),
    );
  }

  Widget _ratingButton(
    String type,
    String label,
    String imagePath,
    String grayPath,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final isSelected = selectedRating == type;

    return GestureDetector(
      onTap: () {
        setState(() {
          if (selectedRating == type) {
            selectedRating = null; //もう一度押すとクリア
          } else {
            selectedRating = type;
          }
        });
        _saveChanges(exitEditMode: false); //保存しても編集モードを継続
      },
      child: AnimatedScale(
        scale: isSelected ? 1.2 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeInOut,
        child: Column(
          children: [
            Image.asset(
              isSelected ? imagePath : grayPath,
              width: 40,
              height: 40,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //========
  //メイン画面
  //========
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final tutorialStep = ref.watch(tutorialStepProvider);

    // バックグラウンドのサムネ取得が終わったら、保存された画像を表示に反映する
    ref.listen<List<ThumbnailJob>>(thumbnailQueueProvider, (prev, next) {
      final url = _urlController.text.trim();
      final was = prev?.any((j) => j.url == url) ?? false;
      final now = next.any((j) => j.url == url);
      if (was && !now) _reloadThumbnailFromSaved(url);
    });

    return Stack(
      children: [
        WillPopScope(
          onWillPop: () async {
            if (_isLoadingThumbnail) return false;
            // 未保存の変更があれば確認ダイアログを出す
            return await _confirmDiscardIfDirty();
          },
          child: Scaffold(
            //backgroundColor: Colors.transparent,
            extendBodyBehindAppBar: true,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                offset: _showChrome ? Offset.zero : const Offset(0, -1.5),
                child: isEditing
                    ? _buildEditingAppBar(context)
                    : _buildReadOnlyAppBar(context, colorScheme),
              ),
            ),
            floatingActionButton: isEditing &&
                    !(!_isPro && _aiFabHiddenToday)
                ? _buildAiTagFab(colorScheme)
                : null,
            body: Container(
              // フォールバック: グラデーション末端色を Scaffold 全体の背景にも敷いて、
              // スクロール前後やコンテンツ短時にも境目が生まれないようにする
              color: colorScheme.secondary,
              child: LayoutBuilder(
                builder: (context, viewportConstraints) {
                  return SingleChildScrollView(
                    controller: _detailScrollController,
                    child: ConstrainedBox(
                      // viewport の実測高を必ず確保 → 下部の黒抜け (Scaffold 背景の露出) を防止
                      constraints: BoxConstraints(
                        minHeight: viewportConstraints.maxHeight,
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [_dominantColor, colorScheme.secondary],
                          ),
                        ),
                        padding: const EdgeInsets.all(16.0),
                  child: Column(
                  children: [
                    /*
              if ((widget.image ?? _thumbnailUrl) != null) ...[
                SizedBox(height: 100),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Image.network(
                        widget.image ?? _thumbnailUrl!,
                        width: double.infinity,
                        height: 200,
                        fit: BoxFit.cover,
                        errorBuilder:
                            (context, error, stackTrace) => const SizedBox(),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ViewingCounterWidget(url: widget.url),
                      ),
                    ],
                  ),
                ),
              ] else
                SizedBox(
                  height: 300,
                  child: const Align(
                    alignment: Alignment.bottomCenter,
                    child: Text('保存するとサムネイルが表示されます'),
                  ),
                ),
                */
                    const SizedBox(height: 100),
                    //if (_localImagePaths.isNotEmpty) ...[
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      //height: 200,
                      child: PageView.builder(
                        itemCount:
                            _localImagePaths.length +
                            1, //1ページ目：サムネ、2ページ目以降：ローカル画像
                        onPageChanged: (index) {
                          setState(() {
                            _localImageCorrentIndex = index + 1;
                          });
                        },
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            /*
                          //サムネ取得中
                          if (_isLoadingThumbnail) {
                            return Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                const SizedBox(
                                  height: 200,
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: ViewingCounterWidget(url: widget.url),
                                ),
                              ],
                            );
                          }
                          */

                            //サムネ表示
                            // カスタムサムネを設定していても、詳細ページの 1 ページ目は
                            // 元 URL 由来サムネ (_originalThumbnailUrl) を優先表示する。
                            final page0Thumb = _originalThumbnailUrl ??
                                widget.image ??
                                _thumbnailUrl;
                            if (page0Thumb != null) {
                              return AnimatedScale(
                                scale: _isPressed ? 0.94 : 1.0,
                                duration: const Duration(milliseconds: 120),
                                curve: Curves.easeOut,
                                child: GestureDetector(
                                  onTapDown:
                                      (_) => setState(() => _isPressed = true),
                                  onTapUp:
                                      (_) => setState(() => _isPressed = false),
                                  onTapCancel:
                                      () => setState(() => _isPressed = false),
                                  onTap: () => openPlayer(widget.url!),
                                  onLongPress: _promptOpenInAppBrowser,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        /// 背景画像 (元 URL 由来サムネを優先)
                                        SmartThumbnail(
                                          imageUrl: page0Thumb,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),

                                        /// ⭐ 上端: 前回シークバー (オフライン時のみ)
                                        _buildOfflineTopBar(),

                                        /// ⭐ ファビコン + オフライン時サイズ (左下)
                                        Positioned(
                                          left: 8,
                                          bottom: 8,
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(3),
                                                decoration: BoxDecoration(
                                                  color: Colors.white,
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black26,
                                                      blurRadius: 4,
                                                    ),
                                                  ],
                                                ),
                                                child: Image.network(
                                                  _getFaviconUrl(
                                                    _urlController.text,
                                                  ),
                                                  width: 20,
                                                  height: 20,
                                                  errorBuilder:
                                                      (_, __, ___) =>
                                                          const SizedBox(),
                                                ),
                                              ),
                                              _buildOfflineSizeBadge(),
                                              _buildAudioOnlyBadge(),
                                            ],
                                          ),
                                        ),

                                        /// 再生ボタン
                                        AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 150,
                                          ),
                                          padding: const EdgeInsets.all(18),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(
                                              0.6,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.play_arrow,
                                            size: 40,
                                            color: Colors.white,
                                          ),
                                        ),

                                        /// 下部情報バー
                                        Positioned(
                                          bottom: 8,
                                          left: 8,
                                          right: 8,
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              /// 再生時間（後程実装する）
                                              /*
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 6,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: Colors.black87,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: const Text(
                                                "00:32",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ), */
                                              SizedBox(),

                                              /// 閲覧数
                                              ViewingCounterWidget(
                                                url: widget.url,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            } else if (ref
                                .watch(thumbnailQueueProvider)
                                .any((j) =>
                                    j.url == _urlController.text.trim())) {
                              // バックグラウンドでサムネ取得中
                              return SizedBox(
                                height: 300,
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CircularProgressIndicator(),
                                      const SizedBox(height: 12),
                                      Text(
                                        L10n.of(context)!
                                            .detail_page_fetching_thumbnail,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            } else {
                              //サムネ未取得
                              return GestureDetector(
                                onTap: () {
                                  if (widget.url != null &&
                                      widget.url!.isNotEmpty) {
                                    openPlayer(widget.url!);
                                  }
                                },
                                onLongPress: _promptOpenInAppBrowser,
                                child: Stack(
                                  alignment: Alignment.bottomRight,
                                  children: [
                                    SizedBox(
                                      height: 300,
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Text(
                                          L10n.of(
                                            context,
                                          )!.detail_page_thumbnail_placeholder,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: ViewingCounterWidget(
                                        url: widget.url,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                          } else {
                            final imageIndex = index - 1;
                            // ⚠️ ImagePicker 経由の写真は 4000x3000 級のフル解像度で
                            // 保存されている場合が多く、cacheWidth 未指定で Image.file
                            // すると main isolate デコードが数秒フリーズ (Davey!)
                            // 表示先は画面幅 (最大 ~800dp × devicePixelRatio) なので、
                            // 十分な精度を保ちつつデコード解像度を制限
                            final dpr =
                                MediaQuery.of(context).devicePixelRatio;
                            final cacheWidth =
                                (MediaQuery.of(context).size.width * dpr)
                                    .clamp(320.0, 1600.0)
                                    .toInt();
                            final imageWidget = Image.file(
                              File(_localImagePaths[imageIndex]),
                              fit: BoxFit.contain,
                              width: double.infinity,
                              cacheWidth: cacheWidth,
                              filterQuality: FilterQuality.medium,
                              gaplessPlayback: true,
                            );
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8.0,
                              ),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: imageWidget,
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Builder(builder: (_) {
                                      final localPath =
                                          _localImagePaths[imageIndex];
                                      final currentThumb = _thumbnailUrl;
                                      final isActive = currentThumb != null &&
                                          isLocalThumbnailPath(currentThumb) &&
                                          stripFileScheme(currentThumb) ==
                                              localPath;
                                      final activeColor =
                                          Theme.of(context).colorScheme.primary;
                                      return Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // ローカル画像をサムネイルに設定
                                          GestureDetector(
                                            onTap: isActive
                                                ? null
                                                : () => _setAsThumbnail(
                                                      localPath,
                                                    ),
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isActive
                                                    ? activeColor
                                                        .withOpacity(0.9)
                                                    : Colors.black54,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    isActive
                                                        ? Icons.check_circle
                                                        : Icons.wallpaper,
                                                    color: Colors.white,
                                                    size: 16,
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    isActive
                                                        ? L10n.of(context)!
                                                            .detail_page_thumbnail_active
                                                        : L10n.of(context)!
                                                            .detail_page_use_as_thumbnail,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          // 現在サムネの場合は「元に戻す」ボタン (無料でも押せる)
                                          if (isActive) ...[
                                            const SizedBox(width: 6),
                                            GestureDetector(
                                              onTap: () =>
                                                  _revertThumbnailToDefault(),
                                              child: Container(
                                                padding: const EdgeInsets
                                                    .symmetric(
                                                  horizontal: 10,
                                                  vertical: 6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.black54,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      Icons.settings_backup_restore,
                                                      color: Colors.white,
                                                      size: 16,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      L10n.of(context)!
                                                          .detail_page_revert_thumbnail,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                          const SizedBox(width: 6),
                                          GestureDetector(
                                            onTap: () =>
                                                _removeLocalImage(imageIndex),
                                            child: Container(
                                              decoration: const BoxDecoration(
                                                color: Colors.black54,
                                                shape: BoxShape.circle,
                                              ),
                                              padding: const EdgeInsets.all(6),
                                              child: const Icon(
                                                Icons.close,
                                                color: Colors.white,
                                                size: 20,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }),
                                  ),
                                ],
                              ),
                            );
                          }
                        },
                      ),
                    ),

                    //],
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        //ローカル画像追加 (Premium+)
                        if (isEditing) ...[
                          _buildPremiumTextButton(
                            icon: Icons.add_photo_alternate,
                            label: L10n.of(context)!.detail_page_add_image,
                            colorScheme: colorScheme,
                            onPressed: () async {
                              // 既に Premium/Pro なら promo をスキップして即実行
                              if (!_isPremium) {
                                final bought = await promptAndOpenPurchase(
                                  context: context,
                                  tier: SubscriptionTier.premium,
                                  featureLabel: L10n.of(context)!
                                      .purchase_feature_custom_thumbnail,
                                  imageAsset:
                                      'assets/subscription/custom_thumbnail.png',
                                  icon: Icons.add_photo_alternate,
                                );
                                if (!bought) return;
                                setState(() => _isPremium = true);
                              }
                              ref
                                  .read(unlockBadgesProvider.notifier)
                                  .markSeen(UnlockFeature.addImage);
                              _addLocalImage();
                            },
                          ),
                        ],
                          SizedBox(width: 8),

                          //ローカル画像の枚数
                          _localImageMaxIndex > 1
                              ? Container(
                                margin: EdgeInsets.only(top: 2.0),
                                padding: EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.image_outlined,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    Text(
                                      '$_localImageCorrentIndex/$_localImageMaxIndex',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                              : SizedBox(),
                        ],
                      ),

                    SizedBox(height: isEditing ? 10 : 4),
                    if (isEditing) ...[
                      _buildRatingSection(colorScheme),
                      //リスト一覧
                      _buildListDropdownButton(),

                      //URL入力欄
                      _buildTextField(_urlController, 'URL', 'https://...'),

                      //タイトル入力欄
                      _buildTextField(
                        _titleController,
                        L10n.of(context)!.detail_page_title,
                        L10n.of(context)!.detail_page_title_placeholder,
                        withFetchTitle: true,
                      ),

                      //出演入力欄
                      _buildTextField(
                        _castController,
                        _tagFieldLabel(kTagCast,
                            L10n.of(context)!.detail_page_cast),
                        _tagFieldHint(kTagCast,
                            L10n.of(context)!.detail_page_cast_placeholder),
                        autocompleteKey: 'cast',
                      ),

                      //ジャンル入力欄
                      _buildTextField(
                        _genreController,
                        _tagFieldLabel(kTagGenre,
                            L10n.of(context)!.detail_page_genre),
                        _tagFieldHint(kTagGenre,
                            L10n.of(context)!.detail_page_genre_placeholder),
                        autocompleteKey: 'genre',
                      ),

                      //シリーズ入力欄
                      _buildTextField(
                        _seriesController,
                        _tagFieldLabel(kTagSeries,
                            L10n.of(context)!.detail_page_series),
                        _tagFieldHint(kTagSeries,
                            L10n.of(context)!.detail_page_series_placeholder),
                        autocompleteKey: 'series',
                      ),

                      //メーカー入力欄
                      _buildTextField(
                        _makerController,
                        _tagFieldLabel(kTagMaker,
                            L10n.of(context)!.detail_page_maker),
                        _tagFieldHint(kTagMaker,
                            L10n.of(context)!.detail_page_maker_placeholder),
                        autocompleteKey: 'maker',
                      ),

                      //レーベル入力欄
                      _buildTextField(
                        _labelController,
                        _tagFieldLabel(kTagLabel,
                            L10n.of(context)!.detail_page_label),
                        _tagFieldHint(kTagLabel,
                            L10n.of(context)!.detail_page_label_placeholder),
                        autocompleteKey: 'label',
                      ),

                      //メモ欄
                      _buildMemoTextField(),
                    ] else ...[
                      _buildReadOnlyTitle(colorScheme),
                      const SizedBox(height: 14),
                      _buildRatingSection(colorScheme, showLabel: false),
                      const SizedBox(height: 16),
                      _buildReadOnlyInfoCard(colorScheme),
                    ],

                    const SizedBox(height: 70),
                  ],
                ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        // ===== チュートリアル：createItem =====
        //チュートリアル：URLを入力
        if (tutorialStep == TutorialStep.inputUrl) ...[
          TutorialOverlayPseudoTap(
            holeRect: _urlRect ?? Rect.zero,
            onTap: () {
              //タイトル取得ボタンはスクロールのため、別途関数を呼び出す
              startFetchTitleTutorial();
            },
          ),
          // 説明バルーン
          _buildBalloonFromRect(
            _urlRect ?? Rect.zero,
            L10n.of(context)!.tutorial_04,
            offsetY: -60,
          ),
        ],

        //チュートリアル：タイトルを取得
        if (tutorialStep == TutorialStep.fetchTitle) ...[
          TutorialOverlayPseudoTap(
            holeRect: getRectFromKey(_fetchTitleKey, context),
            onTap: () async {
              await _fetchTitleFromUrl();
              if (!mounted) return;
              // 保存ボタンまで確実にスクロールしてAppBarを表示
              await startSaveTutorial();
            },
          ),
          _buildBalloonFromRect(
            getRectFromKey(_fetchTitleKey, context),
            L10n.of(context)!.tutorial_05,
            offsetX: -140,
            offsetY: -60,
          ),
        ],

        //チュートリアル：アイテムを保存
        if (tutorialStep == TutorialStep.saveItem) ...[
          TutorialOverlayPseudoTap(
            holeRect: getRectFromKey(_saveIconKey, context),
            onTap: () async {
              await _saveChanges();
              ref.read(tutorialStepProvider.notifier).state = TutorialStep.done;
            },
          ),
          _buildBalloonFromRect(
            getRectFromKey(_saveIconKey, context),
            L10n.of(context)!.tutorial_06,
            offsetX: -190,
            offsetY: 70,
          ),
        ],
        if (tutorialStep == TutorialStep.done)
          TutorialCompleteOverlay(
            onFinished: () async {
              final navigator = Navigator.of(context);
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('isFirstLaunch', false);

              ref.read(isTutorialModeProvider.notifier).state = false;
              ref.read(tutorialStepProvider.notifier).state = TutorialStep.none;

              navigator.pushAndRemoveUntil(
                MaterialPageRoute(
                  // やり切った場合なので、続けて追加手段を案内する
                  builder: (_) =>
                      const PostTutorialPremiumPromptPage(
                    showAddMethods: true,
                  ),
                ),
                (_) => false,
              );
            },
          ),

        if (_isLoadingThumbnail)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    L10n.of(context)!.detail_page_fetching_thumbnail,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (_showSkipButton)
                    ElevatedButton(
                      onPressed: _skipThumbnail,
                      child: Text(L10n.of(context)!.skip),
                      style: ButtonStyle(
                        elevation: MaterialStateProperty.all(0),
                        backgroundColor: MaterialStateProperty.all(
                          Colors.grey[300],
                        ),
                        foregroundColor: MaterialStateProperty.all(
                          Colors.black,
                        ),
                        shape: MaterialStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  //===============
  //テキストフィールド
  //===============
  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hintLabel, {
    bool withFetchTitle = false,
    String? autocompleteKey,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final hashHintLabel =
        autocompleteKey == null ? null : _hashHintLabel(label);
    final focusNode =
        autocompleteKey == null ? null : _focusNodes[autocompleteKey];
    final hashButtonFocusNode =
        autocompleteKey == null ? null : _hashButtonFocusNodes[autocompleteKey];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _baseLabel(label),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimary,
              ),
            ),

            /// 右側ボタン群
            Row(
              children: [
                /// URL用：ペーストボタン
                if (isEditing && controller == _urlController)
                  TextButton.icon(
                    icon: Icon(
                      Icons.paste,
                      size: 20,
                      color: colorScheme.onPrimary,
                    ),
                    label: Text(
                      L10n.of(context)!.detail_page_paste_url,
                      style: TextStyle(color: colorScheme.onPrimary),
                    ),
                    onPressed: () async {
                      final data = await Clipboard.getData(
                        Clipboard.kTextPlain,
                      );
                      if (data?.text != null) {
                        controller.text = data!.text!;
                        controller.selection = TextSelection.fromPosition(
                          TextPosition(offset: controller.text.length),
                        );
                        // ペースト直後にバックグラウンドでサムネ取得を開始
                        _startBackgroundThumbnailFetch(controller.text);
                      }
                    },
                  ),

                //URLからタイトル取得
                // ③ URL が入力済み & タイトルが空 のときのみ表示。
                // 埋まっている場合は × クリアで消せば再度現れる。
                if (isEditing && withFetchTitle)
                  ListenableBuilder(
                    listenable: Listenable.merge(
                        [_urlController, _titleController]),
                    builder: (_, __) {
                      final urlHasText =
                          _urlController.text.trim().isNotEmpty;
                      final titleEmpty =
                          _titleController.text.trim().isEmpty;
                      final shouldShow = urlHasText && titleEmpty;
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: !shouldShow
                            ? const SizedBox.shrink()
                            : TextButton.icon(
                                key: _fetchTitleKey,
                                onPressed: _fetchTitleFromUrl,
                                icon: _isFetchingTitle
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Icon(
                                        Icons.download,
                                        size: 18,
                                        color: colorScheme.onPrimary,
                                      ),
                                label: Text(
                                  L10n.of(context)!.detail_page_fetch_title,
                                  style: TextStyle(
                                    color: colorScheme.onPrimary,
                                  ),
                                ),
                              ),
                      );
                    },
                  ),


                if (isEditing &&
                    hashHintLabel != null &&
                    focusNode != null &&
                    hashButtonFocusNode != null)
                  TextButton.icon(
                    focusNode: hashButtonFocusNode,
                    onPressed: () => _insertHash(controller, focusNode),
                    icon: Icon(
                      Icons.tag,
                      size: 18,
                      color: colorScheme.onPrimary,
                    ),
                    label: Text(
                      hashHintLabel,
                      style: TextStyle(color: colorScheme.onPrimary),
                    ),
                  ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 4),

        CompositedTransformTarget(
          key: controller == _urlController ? _urlFieldKey : null,
          link:
              autocompleteKey != null
                  ? _layerLinks[autocompleteKey]!
                  : LayerLink(),
          child: Builder(builder: (context) {
            // クリアボタン制御用の FocusNode 決定
            final resolvedFocusNode = controller == _urlController
                ? _urlFocusNode
                : (focusNode ?? _clearFocusFor(controller));
            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: TextField(
                controller: controller,
                focusNode: resolvedFocusNode,
                readOnly: !isEditing,
                decoration: InputDecoration(
                  hintText: hintLabel,
                  hintStyle: const TextStyle(color: Colors.grey),
                  filled: true,
                  fillColor: isEditing ? Colors.white : Colors.grey[300],
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  suffixIcon: !isEditing
                      ? null
                      : ListenableBuilder(
                          listenable: Listenable.merge(
                              [controller, resolvedFocusNode]),
                          builder: (_, __) {
                            if (!resolvedFocusNode.hasFocus) {
                              return const SizedBox.shrink();
                            }
                            if (controller.text.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            return IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: Colors.grey,
                              ),
                              onPressed: () => _clearWithUndo(controller),
                            );
                          },
                        ),
                ),
                style:
                    const TextStyle(fontSize: 14, color: Colors.black),
              ),
            );
          }),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  //オートコンプリート関連
  final _layerLinks = {
    'cast': LayerLink(),
    'genre': LayerLink(),
    'series': LayerLink(),
    'label': LayerLink(),
    'maker': LayerLink(),
  };

  OverlayEntry? _autocompleteOverlay;
  List<String> _suggestions = [];
  String _activeFieldKey = '';
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focusNodes = {};
  final Map<String, FocusNode> _hashButtonFocusNodes = {};
  // 各テキストフィールドの × クリアボタン用の FocusNode。
  // 既存の autocomplete 用 FocusNode が無いフィールド (タイトル/メモ 等) 向けに
  // TextEditingController 単位で 1 つずつ遅延生成する。
  final Map<TextEditingController, FocusNode> _clearFocusNodes = {};

  FocusNode _clearFocusFor(TextEditingController c) =>
      _clearFocusNodes.putIfAbsent(c, () => FocusNode());

  /// テキストフィールドの × ボタンで即クリア。SnackBar 等の通知は出さない。
  void _clearWithUndo(TextEditingController controller) {
    if (controller.text.isEmpty) return;
    controller.clear();
  }

  void _onFieldChanged(String fieldKey) async {
    final controller = _controllers[fieldKey]!;
    final text = controller.text;
    final cursorPos = controller.selection.base.offset;

    // カーソル位置の直前にある「#未確定文字列」を抽出
    final regex = RegExp(r'(?:^|\s)#([^\s#]*)$');
    final match = regex.firstMatch(text.substring(0, cursorPos));
    if (match == null) {
      _removeAutocompleteOverlay();
      return;
    }

    final inputTag = match.group(1)!; // 例: "あ" （"#"なし）
    if (inputTag.isEmpty && !text.endsWith('#')) {
      _removeAutocompleteOverlay();
      return;
    }

    // 候補を収集
    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('saved_metadata') ?? [];
    final Set<String> allTags = {};

    for (final item in savedList) {
      final map = jsonDecode(item);
      final field = map[fieldKey];
      if (field != null && field is String) {
        allTags.addAll(
          field.split('#').map((s) => s.trim()).where((s) => s.isNotEmpty),
        );
      }
    }

    // 入力に部分一致するタグだけ抽出（大文字・小文字無視）
    final lowerInput = inputTag.toLowerCase();
    final filtered =
        allTags.where((tag) => tag.toLowerCase().contains(lowerInput)).toList();

    if (filtered.isEmpty) {
      _removeAutocompleteOverlay();
      return;
    }

    setState(() {
      _suggestions = filtered;
      _activeFieldKey = fieldKey;
    });

    _showAutocompleteOverlay(fieldKey);
  }

  String _baseLabel(String label) {
    final match = RegExp(r'^(.*?)\s*\((#[^)]+)\)$').firstMatch(label);
    return match?.group(1) ?? label;
  }

  String? _hashHintLabel(String label) {
    final match = RegExp(r'^(.*?)\s*\((#[^)]+)\)$').firstMatch(label);
    return match?.group(2);
  }

  void _insertHash(TextEditingController controller, FocusNode focusNode) {
    if (!isEditing) return;

    final selection = controller.selection;
    final start = selection.isValid ? selection.start : controller.text.length;
    final end = selection.isValid ? selection.end : controller.text.length;

    final newText = controller.text.replaceRange(start, end, '#');
    controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: start + 1),
    );

    focusNode.requestFocus();
  }

  void _showAutocompleteOverlay(String fieldKey) {
    _removeAutocompleteOverlay();

    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _autocompleteOverlay = OverlayEntry(
      builder:
          (context) => Positioned(
            width: size.width - 32,
            //height: 300,
            child: CompositedTransformFollower(
              link: _layerLinks[fieldKey]!,
              showWhenUnlinked: false,
              offset: const Offset(0.0, 40.0),
              child: Material(
                elevation: 4.0,
                // ダーク/ライトモードに関わらず白塗りで統一
                color: Colors.white,
                child: SizedBox(
                  height: (_suggestions.length * 60).clamp(0, 240).toDouble(),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    //shrinkWrap: true,
                    children:
                        _suggestions.map((suggestion) {
                          return ListTile(
                            title: Text(
                              suggestion,
                              style: const TextStyle(color: Colors.black87),
                            ),
                            onTap: () {
                              final controller = _controllers[fieldKey]!;
                              final text = controller.text;
                              final cursorPos =
                                  controller.selection.base.offset;

                              // 置換対象の「#未確定文字列」を探す
                              final regex = RegExp(r'(?:^|\s)#([^\s#]*)$');
                              final match = regex.firstMatch(
                                text.substring(0, cursorPos),
                              );
                              if (match == null) return;

                              final start = match.start;
                              final newText = text.replaceRange(
                                start,
                                cursorPos,
                                '#$suggestion ',
                              );
                              controller.text = newText;
                              controller.selection = TextSelection.fromPosition(
                                TextPosition(
                                  offset: start + suggestion.length + 2,
                                ),
                              );
                              _removeAutocompleteOverlay();
                            },
                          );
                        }).toList(),
                  ),
                ),
              ),
            ),
          ),
    );

    overlay.insert(_autocompleteOverlay!);
  }

  void _removeAutocompleteOverlay() {
    _autocompleteOverlay?.remove();
    _autocompleteOverlay = null;
  }

  //===========================
  // リスト選択のドロップダウンリスト
  //===========================
  Widget _buildListDropdownButton() {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          L10n.of(context)!.detail_page_list,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: isEditing ? Colors.white : Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButton<String>(
                  menuMaxHeight: 300,
                  dropdownColor: Colors.white,

                  items: [
                    DropdownMenuItem<String>(
                      value: noneListValue, // '選択なし'
                      child: Text(
                        L10n.of(context)!.detail_page_no_selected,
                        style: const TextStyle(color: Colors.black),
                      ),
                    ),
                    ..._listNames.map(
                      (value) => DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          value,
                          style: const TextStyle(color: Colors.black),
                        ),
                      ),
                    ),
                  ],

                  value: isSelectedValue,

                  onChanged:
                      !isEditing
                          ? null
                          : (String? value) {
                            if (value == null) return;
                            setState(() {
                              isSelectedValue = value;
                            });
                          },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Future<void> _loadLists() async {
    final prefs = await SharedPreferences.getInstance();

    final loadedLists = prefs.getStringList('all_lists') ?? [];

    setState(() {
      _listNames = loadedLists; // ← ★ noneListValue を入れない

      if (widget.listName == null || widget.listName!.isEmpty) {
        isSelectedValue = noneListValue;
      } else if (_listNames.contains(widget.listName)) {
        isSelectedValue = widget.listName;
      } else {
        isSelectedValue = noneListValue;
      }
    });
    // リスト初期化後にスナップショット再取得
    // (initState 時は isSelectedValue が null なので差分が誤検知される)
    _snapshotEditFields();
  }

  //======================
  //メモ欄のテキストフィールド
  //======================
  Widget _buildMemoTextField() {
    final focusNode = _clearFocusFor(_memoController);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          L10n.of(context)!.detail_page_memo,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: TextField(
            controller: _memoController,
            focusNode: focusNode,
            readOnly: !isEditing,
            keyboardType: TextInputType.multiline,
            maxLines: 15,
            textAlign: TextAlign.left,
            decoration: InputDecoration(
              hintText: L10n.of(context)!.detail_page_memo,
              hintStyle: TextStyle(color: Colors.grey),
              filled: true,
              fillColor: isEditing ? Colors.white : Colors.grey[300],
              border: InputBorder.none,
              contentPadding: const EdgeInsets.only(top: 12.0, left: 12.0),
              // メモは複数行なので × を上寄せにする。
              // 上限 (maxWidth/maxHeight) を与えないと suffixIcon が
              // 入力領域の幅を奪い、本文が 1 文字ずつ折り返されてしまう。
              suffixIconConstraints: const BoxConstraints(
                minWidth: 40,
                maxWidth: 40,
                minHeight: 40,
                maxHeight: 40,
              ),
              suffixIcon: !isEditing
                  ? null
                  : ListenableBuilder(
                      listenable:
                          Listenable.merge([_memoController, focusNode]),
                      builder: (_, __) {
                        if (!focusNode.hasFocus ||
                            _memoController.text.isEmpty) {
                          return const SizedBox.shrink();
                        }
                        // Align で包むと自身のサイズを持たず横に広がるため、
                        // IconButton を直接返す (共通フィールドと同じ形)
                        return IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          icon: const Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.grey,
                          ),
                          onPressed: () => _clearWithUndo(_memoController),
                        );
                      },
                    ),
            ),
            style: TextStyle(fontSize: 14, color: Colors.black),
          ),
        ),
      ],
    );
  }

  /// タグ提案 FAB（Twitter風：下スクロールで隠す、上で表示）
  // AppBar 右側のダウンロードアイコン
  // - 未 DL: download_rounded (押下でダウンロード開始)
  // - DL 中: downloading + 進捗％ 表示 (押下でキャンセル)
  // - DL 済: download_done (押下でファイル削除確認)
  Widget _buildDownloadAppBarIcon(Color chipBg) {
    final url = _urlController.text.trim();
    final tasks = ref.watch(downloadQueueProvider);
    final activeTask = tasks
        .where((t) =>
            t.itemUrl == url &&
            (t.status == DownloadStatus.downloading ||
                t.status == DownloadStatus.queued))
        .toList();
    final isDownloading = activeTask.isNotEmpty;
    // 完了済みタスクが state に残っていればキャッシュ更新前でも「DL 済」表示
    final hasCompletedTask = tasks.any((t) =>
        t.itemUrl == url && t.status == DownloadStatus.completed);
    final isDownloaded = _hasLocalVideo() || hasCompletedTask;

    if (isDownloading) {
      final pct = (activeTask.first.progress * 100).round();
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        child: Material(
          color: chipBg,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            // タップでダウンロード状況ボトムシートを表示 (キャンセルは行わない)
            onTap: () => showDownloadQueueSheet(context),
            child: SizedBox(
              width: 40,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: CircularProgressIndicator(
                      value: activeTask.first.progress > 0
                          ? activeTask.first.progress
                          : null,
                      strokeWidth: 2.5,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.black87,
                      ),
                    ),
                  ),
                  Text(
                    '$pct',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      height: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return CircleAppBarIcon(
      icon: isDownloaded ? Icons.download_done : Icons.download_rounded,
      tooltip: isDownloaded
          ? L10n.of(context)!.detail_page_offline_downloaded
          : L10n.of(context)!.detail_page_offline,
      backgroundColor: chipBg,
      iconColor: isDownloaded ? Colors.green.shade700 : Colors.black87,
      onPressed: () async {
        if (isDownloaded) {
          await _confirmDeleteLocalVideo();
        } else {
          await _handleOfflineDownload();
        }
      },
    );
  }

  // 現在の URL に対応するローカル動画パス (saved_metadata から取得)
  String? _lookupLocalVideoPath() {
    final url = _urlController.text.trim();
    if (url.isEmpty) return null;
    // 非同期的な prefs 参照は build 中に呼べないので、下記の
    // ローカルキャッシュを更新する仕組みを持つ
    return _cachedLocalVideoPath;
  }

  String? _cachedLocalVideoPath;

  Future<void> _refreshLocalVideoCache() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      if (_cachedLocalVideoPath != null && mounted) {
        setState(() => _cachedLocalVideoPath = null);
      }
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('saved_metadata') ?? [];
    String? found;
    for (final s in list) {
      try {
        final map = jsonDecode(s) as Map<String, dynamic>;
        if (map['url'] == url) {
          found = map['localVideoPath'] as String?;
          break;
        }
      } catch (_) {}
    }
    if (mounted && found != _cachedLocalVideoPath) {
      setState(() => _cachedLocalVideoPath = found);
    }
  }

  bool _hasLocalVideo() {
    return OfflineVideoPaths.exists(_lookupLocalVideoPath());
  }

  Future<void> _confirmDeleteLocalVideo() async {
    final l = L10n.of(context)!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(l.detail_page_offline_downloaded),
        content: Text(l.detail_page_delete_offline_confirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final url = _urlController.text.trim();
    // ファイル削除 + offline_pos_/offline_dur_ prefs も一括で除去
    if (url.isNotEmpty) {
      await OfflineCleanup.forUrls([url]);
    }
    // prefs から localVideoPath 等のメタも除去 (アイテム自体は残す)
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('saved_metadata') ?? [];
    final updated = list.map((s) {
      try {
        final map = jsonDecode(s) as Map<String, dynamic>;
        if (map['url'] == url) {
          map.remove('localVideoPath');
          map.remove('localVideoSize');
          map.remove('localVideoDownloadedAt');
        }
        return jsonEncode(map);
      } catch (_) {
        return s;
      }
    }).toList();
    await prefs.setStringList('saved_metadata', updated);
    // キュー内の completed タスクも除去 (アイコンが「DL 済」判定に残らないように)
    ref.read(downloadQueueProvider.notifier).clearCompletedForItem(url);
    if (mounted) {
      setState(() => _cachedLocalVideoPath = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l.detail_page_offline_deleted),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showDownloadFailedMessage(String? error) {
    if (!mounted) return;
    final l = L10n.of(context)!;
    final String msg;
    switch (error) {
      case 'NOT_DIRECT_VIDEO_URL':
        msg = l.detail_page_offline_not_direct_video;
        break;
      case 'HLS_NOT_SUPPORTED':
        msg = l.detail_page_offline_hls_not_supported;
        break;
      default:
        msg = l.detail_page_offline_failed;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// オフライン動画のとき、サムネイル上端に前回シークバーを表示。
  /// キャッシュされた `_cachedLocalVideoPath` (存在) + prefs の位置/duration を参照。
  Widget _buildOfflineTopBar() {
    if (!_hasLocalVideo()) return const SizedBox.shrink();
    final url = _urlController.text.trim();
    if (url.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<Map<String, int?>>(
      future: _loadOfflineProgress(url),
      builder: (_, snap) {
        final pos = snap.data?['pos'];
        final dur = snap.data?['dur'];
        if (pos == null || dur == null || dur <= 0) {
          return const SizedBox.shrink();
        }
        final ratio = (pos / dur).clamp(0.0, 1.0);
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: SizedBox(
            height: 3,
            child: Stack(
              children: [
                Container(color: Colors.black.withValues(alpha: 0.35)),
                FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(color: Colors.redAccent),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOfflineSizeBadge() {
    if (!_hasLocalVideo()) return const SizedBox.shrink();
    final url = _urlController.text.trim();
    return FutureBuilder<int?>(
      future: _loadOfflineSize(url),
      builder: (_, snap) {
        final s = snap.data;
        if (s == null || s <= 0) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _formatSize(s),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  Future<Map<String, int?>> _loadOfflineProgress(String url) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'pos': prefs.getInt('offline_pos_$url'),
      'dur': prefs.getInt('offline_dur_$url'),
    };
  }

  /// 音声アイテムとして保存されたかを saved_metadata から読む。
  /// (ダウンロード時に download_queue_provider が isAudioOnly を立てる)
  Future<bool> _loadIsAudioOnly(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('saved_metadata') ?? [];
    for (final s in list) {
      try {
        final map = jsonDecode(s) as Map<String, dynamic>;
        if (map['url'] == url) {
          return map['isAudioOnly'] == true;
        }
      } catch (_) {}
    }
    return false;
  }

  /// サムネイル左下に出す「音声のみ」バッジ。
  /// サムネイル自体は従来どおり表示し、種別だけを示す。
  Widget _buildAudioOnlyBadge() {
    if (!_hasLocalVideo()) return const SizedBox.shrink();
    final url = _urlController.text.trim();
    if (url.isEmpty) return const SizedBox.shrink();
    return FutureBuilder<bool>(
      future: _loadIsAudioOnly(url),
      builder: (_, snap) {
        if (snap.data != true) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.music_note, size: 11, color: Colors.white),
                const SizedBox(width: 3),
                Text(
                  L10n.of(context)!.offline_quality_audio_only,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<int?> _loadOfflineSize(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('saved_metadata') ?? [];
    for (final s in list) {
      try {
        final map = jsonDecode(s) as Map<String, dynamic>;
        if (map['url'] == url) {
          return map['localVideoSize'] as int?;
        }
      } catch (_) {}
    }
    return null;
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)}KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)}MB';
    }
    return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(2)}GB';
  }

  Future<void> _handleOfflineDownload() async {
    final l = L10n.of(context)!;
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      _showMessage(l.detail_page_offline_no_url);
      return;
    }
    // 動画ダウンロードは無料化 (Premium ゲート撤去)。広告表示は継続。

    // 権利/EULA 確認 (「詳細を読む」で IP 免責事項の全文を表示)
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: Text(l.detail_page_offline_confirm_title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.detail_page_offline_confirm_body),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  await showDialog<void>(
                    context: dctx,
                    builder: (dctx2) => AlertDialog(
                      title: Text(l.settings_page_ip_disclaimer,
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold)),
                      content: SingleChildScrollView(
                        child: Text(
                          l.settings_page_ip_disclaimer_body,
                          style: const TextStyle(fontSize: 12, height: 1.6),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dctx2),
                          child: Text(l.close),
                        ),
                      ],
                    ),
                  );
                },
                child: Text(l.consent_page_read_more),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: Text(l.ok),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    // 実際にダウンロード可能な解像度を先に検出 (最大 15 秒でタイムアウト)
    // 検出中はローディングダイアログを表示 (キャンセル可)
    final probeFuture = VideoUrlResolver.probeAvailableHeights(url);
    final probingDialog = showDialog<Set<int>?>(
      context: context,
      barrierDismissible: false,
      builder: (dctx) {
        // Future 完了で自動で閉じる
        probeFuture.whenComplete(() {
          if (Navigator.of(dctx).canPop()) Navigator.pop(dctx);
        });
        return AlertDialog(
          content: Row(
            children: [
              const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 16),
              Expanded(child: Text(l.detail_page_offline_probing)),
            ],
          ),
        );
      },
    );
    await probingDialog;
    if (!mounted) return;
    final availableHeights = await probeFuture;

    // 解像度選択 (初期選択なし)
    final choice = await showOfflineQualitySheet(
      context,
      initial: null,
      showNoneOption: false,
      availableHeights: availableHeights,
    );
    if (!mounted) return;
    // ボトムシートを閉じただけ (キャンセル) の場合は何もしない
    // 明示的に「なし」を選択した場合も何もしない (Sheet 実装上区別不可のため
    // 「開始しない」= どちらでも中止で問題ない)
    if (choice == null) return;

    // 通知が拒否されているとバックグラウンドで継続できないため先に案内する
    await warnIfNotificationsBlockBackgroundDownload(context);
    if (!mounted) return;

    // キュー投入
    await ref.read(downloadQueueProvider.notifier).start(
          url: url,
          title: _titleController.text.trim().isNotEmpty
              ? _titleController.text.trim()
              : url,
          itemUrl: url,
          preferredHeight: choice.height,
          audioOnly: choice.audioOnly,
        );
    if (mounted) _showMessage(l.detail_page_offline_started);
    // 広告はダウンロードが実際に downloading 状態に遷移したタイミングで
    // main_page 側の listener が発火する (失敗した DL は広告カウントに含めない)
  }

  Widget _buildAiTagFab(ColorScheme colorScheme) {
    const tealDeep = Color(0xFF00695C);
    const tealLight = Color(0xFF26A69A);
    const gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [tealDeep, tealLight, tealDeep],
      stops: [0.0, 0.5, 1.0],
    );
    return AnimatedSlide(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      offset: _showChrome ? Offset.zero : const Offset(0, 2),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: _showChrome ? 1.0 : 0.0,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: tealLight.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(28),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _isFetchingAi ? null : _aiSuggestTags,
                  borderRadius: BorderRadius.circular(28),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _isFetchingAi
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      AlwaysStoppedAnimation(Colors.white),
                                ),
                              )
                            : const Icon(
                                Icons.auto_awesome,
                                size: 20,
                                color: Colors.white,
                              ),
                        const SizedBox(width: 8),
                        Text(
                          L10n.of(context)!.detail_page_ai_suggest,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Pro 購入直後は、回数制限が外れたことを NEW で知らせる
            if (_isPro &&
                ref
                    .watch(unlockBadgesProvider)
                    .contains(UnlockFeature.aiTagging))
              const Positioned(
                top: -6,
                right: -4,
                child: UnlockNewBadge(tier: UnlockTier.pro, onColored: true),
              ),
            // 非 Pro ユーザー向けの「今日だけ非表示」× ボタン
            if (!_isPro)
              Positioned(
                top: -8,
                right: -8,
                child: Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: Colors.black26,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _hideAiFabForToday,
                    child: const SizedBox(
                      width: 26,
                      height: 26,
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// AI でタグを提案し、確認ダイアログでユーザーが採用チップを選んでから反映。
  /// - Pro: 無制限
  /// - 無料 / Premium: 1 日 1 回まで。上限到達時は Pro 誘導ダイアログ
  Future<void> _aiSuggestTags() async {
    if (_isFetchingAi) return;

    final url = _urlController.text.trim();
    final title = _titleController.text.trim();
    if (url.isEmpty && title.isEmpty) return;

    // 非 Pro は 1日1回制限。今日既に使っていたら Pro 案内を出して return
    if (!_isPro && _aiLastUsedDate == _todayKey()) {
      await _showAiDailyLimitDialog();
      return;
    }
    if (_isPro) {
      ref.read(unlockBadgesProvider.notifier).markSeen(UnlockFeature.aiTagging);
    }
    // 初回だけ「みんなのタグ」への協力 (タグの匿名共有) を尋ねる
    await CommunityTagsService.askIfNeeded(context);
    if (!mounted) return;

    setState(() => _isFetchingAi = true);
    SuggestedTags? tags;
    bool serverDailyLimit = false;
    try {
      tags = await AiService.suggestTags(
        url: url,
        title: title,
        isPro: _isPro,
      );
    } on FirebaseFunctionsException catch (e) {
      // サーバ側の 1日1回制限に到達
      if (e.code == 'resource-exhausted') {
        serverDailyLimit = true;
      } else if (mounted) {
        _showMessage('${L10n.of(context)!.detail_page_ai_error}: ${e.message}');
      }
    } catch (e) {
      if (mounted) {
        _showMessage('${L10n.of(context)!.detail_page_ai_error}: $e');
      }
    } finally {
      if (mounted) setState(() => _isFetchingAi = false);
    }

    if (!mounted) return;

    if (serverDailyLimit) {
      // サーバ側でも今日の利用が確認されたので、ローカルも同期
      if (!_isPro) {
        final prefs = await SharedPreferences.getInstance();
        final today = _todayKey();
        await prefs.setString(_kPrefAiLastUsedDate, today);
        if (mounted) setState(() => _aiLastUsedDate = today);
      }
      await _showAiDailyLimitDialog();
      return;
    }
    if (tags == null) return;

    // 呼び出し成功時のみ、非 Pro の利用日をローカルにも記録
    if (!_isPro) {
      final prefs = await SharedPreferences.getInstance();
      final today = _todayKey();
      await prefs.setString(_kPrefAiLastUsedDate, today);
      if (mounted) setState(() => _aiLastUsedDate = today);
    }

    // AI 提案の実行回数を Firestore に記録 (Pro / 非 Pro 問わず)
    // ignore: unawaited_futures
    ActivityService.incrementAiSuggestCount();

    // AI 提案が空でも、既存タグからの候補を出せる場合はダイアログを開く
    final existing = await _loadExistingTagsByCategory();
    if (!mounted) return;
    final hasAny = !tags.isEmpty ||
        existing.values.any((set) => set.isNotEmpty);
    if (!hasAny) {
      _showMessage(L10n.of(context)!.detail_page_ai_no_suggestions);
      return;
    }
    await _showAiTagSuggestionDialog(tags, existing);
  }

  /// saved_metadata から全アイテムのカテゴリ別タグ集合を収集
  Future<Map<String, Set<String>>> _loadExistingTagsByCategory() async {
    final items = await _loadItemsTagsByCategory();
    final result = <String, Set<String>>{
      'cast': <String>{},
      'genre': <String>{},
      'series': <String>{},
      'maker': <String>{},
      'label': <String>{},
    };
    for (final item in items) {
      for (final k in result.keys) {
        result[k]!.addAll(item[k] ?? const <String>{});
      }
    }
    return result;
  }

  /// saved_metadata を「アイテム毎のカテゴリ別タグ集合」として返す
  /// (共起計算のため 1 アイテム単位で保持)
  Future<List<Map<String, Set<String>>>> _loadItemsTagsByCategory() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('saved_metadata') ?? [];
    const keys = ['cast', 'genre', 'series', 'maker', 'label'];
    final result = <Map<String, Set<String>>>[];
    for (final s in list) {
      try {
        final map = jsonDecode(s) as Map<String, dynamic>;
        final byCat = <String, Set<String>>{
          for (final k in keys)
            k: _parseHashtags(map[k]?.toString() ?? '').toSet(),
        };
        result.add(byCat);
      } catch (_) {}
    }
    return result;
  }

  /// 「共起」ランキングを算出:
  /// 現在の作品のタグ + AI 提案タグを「アンカータグ」として、
  /// アンカーと同じアイテムに登場した既存タグの回数をカウントする。
  /// カテゴリを跨いで共起を数える (キャスト A とジャンル B が一緒に使われている等)。
  /// 戻り値: {cat: {tag: count}} — 0 のタグは含めない。
  Future<Map<String, Map<String, int>>> _computeCooccurrence({
    required Map<String, Set<String>> currentTagsByCat,
    required SuggestedTags aiTags,
  }) async {
    final anchors = <String>{
      ...currentTagsByCat.values.expand((s) => s),
      ...aiTags.cast,
      ...aiTags.genre,
      ...aiTags.series,
      ...aiTags.maker,
      ...aiTags.label,
    };
    const keys = ['cast', 'genre', 'series', 'maker', 'label'];
    final counts = <String, Map<String, int>>{for (final k in keys) k: {}};
    if (anchors.isEmpty) return counts;
    final items = await _loadItemsTagsByCategory();
    for (final item in items) {
      // アイテムが持つ全タグ (カテゴリ横断) にアンカーが含まれるか
      final allItemTags = item.values.expand((s) => s).toSet();
      if (!allItemTags.any(anchors.contains)) continue;
      // 該当したアイテムのカテゴリ別タグを +1
      for (final k in keys) {
        for (final t in (item[k] ?? const <String>{})) {
          counts[k]![t] = (counts[k]![t] ?? 0) + 1;
        }
      }
    }
    return counts;
  }

  /// 1日 1回の上限に達した時の Pro 誘導ダイアログ
  Future<void> _showAiDailyLimitDialog() async {
    final l = L10n.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final upgrade = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: colorScheme.secondary,
        title: Text(l.detail_page_ai_daily_limit_title),
        content: Text(l.detail_page_ai_daily_limit_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(l.close),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(l.detail_page_ai_upgrade_pro),
          ),
        ],
      ),
    );
    if (upgrade != true || !mounted) return;
    // Pro 購入導線 (既存 ProGate を再利用)
    final bought = await ProGate.ensureProPurchaseFirst(context);
    if (bought && mounted) {
      setState(() => _isPro = true);
    }
  }

  Future<void> _showAiTagSuggestionDialog(
    SuggestedTags tags,
    Map<String, Set<String>> existingByCategory,
  ) async {
    final l = L10n.of(context)!;
    // 現在の作品のタグ (これは既存候補から除外する) と、
    // AI 提案タグを結合してユニークセットで扱う
    final currentTagsByCat = <String, Set<String>>{
      'cast': _parseHashtags(_castController.text).toSet(),
      'genre': _parseHashtags(_genreController.text).toSet(),
      'series': _parseHashtags(_seriesController.text).toSet(),
      'maker': _parseHashtags(_makerController.text).toSet(),
      'label': _parseHashtags(_labelController.text).toSet(),
    };

    // 「既存ライブラリからの候補」を共起でランキング (関連性の高い順)
    final coOccur = await _computeCooccurrence(
      currentTagsByCat: currentTagsByCat,
      aiTags: tags,
    );
    if (!mounted) return;

    // カテゴリごとの提案タグとキー・コントローラのマップ
    // (AI 提案 + 既存ライブラリのタグ、重複除去)
    // ここは await 後 (build 外) なので watch ではなく read を使う
    final tagLabels = ref.read(tagLabelsProvider);
    final sections = <_AiTagSection>[
      _AiTagSection(
          kTagCast,
          tagLabelOr(tagLabels, kTagCast, l.detail_page_cast_short), tags.cast,
          existingByCategory['cast'] ?? {}, currentTagsByCat['cast']!,
          coOccur['cast'] ?? const {}, _castController,
          community: tags.community['cast'] ?? const []),
      _AiTagSection(
          kTagGenre,
          tagLabelOr(tagLabels, kTagGenre, l.detail_page_genre_short),
          tags.genre,
          existingByCategory['genre'] ?? {}, currentTagsByCat['genre']!,
          coOccur['genre'] ?? const {}, _genreController,
          community: tags.community['genre'] ?? const []),
      _AiTagSection(
          kTagSeries,
          tagLabelOr(tagLabels, kTagSeries, l.detail_page_series_short),
          tags.series,
          existingByCategory['series'] ?? {}, currentTagsByCat['series']!,
          coOccur['series'] ?? const {}, _seriesController,
          community: tags.community['series'] ?? const []),
      _AiTagSection(
          kTagMaker,
          tagLabelOr(tagLabels, kTagMaker, l.detail_page_maker_short),
          tags.maker,
          existingByCategory['maker'] ?? {}, currentTagsByCat['maker']!,
          coOccur['maker'] ?? const {}, _makerController,
          community: tags.community['maker'] ?? const []),
      _AiTagSection(
          kTagLabel,
          tagLabelOr(tagLabels, kTagLabel, l.detail_page_label_short),
          tags.label,
          existingByCategory['label'] ?? {}, currentTagsByCat['label']!,
          coOccur['label'] ?? const {}, _labelController,
          community: tags.community['label'] ?? const []),
    ]
        .where((s) =>
            s.aiSuggestions.isNotEmpty ||
            s.communitySuggestions.isNotEmpty ||
            s.librarySuggestions.isNotEmpty)
        .toList();

    // 初期選択: AI 提案は全部選択、既存ライブラリタグは選択しない
    final selected = <String, Set<String>>{
      for (final s in sections) s.category: {...s.aiSuggestions},
    };

    final applied = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        final colorScheme = Theme.of(dialogCtx).colorScheme;
        return StatefulBuilder(
          builder: (_, setDlg) => AlertDialog(
            backgroundColor: colorScheme.secondary,
            title: Text(l.detail_page_ai_suggest_dialog_title),
            content: SizedBox(
              width: 380,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.detail_page_ai_suggest_dialog_hint,
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 12),
                    for (final section in sections) ...[
                      Padding(
                        padding:
                            const EdgeInsets.only(top: 6, bottom: 6),
                        child: Text(
                          section.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      // AI 提案タグ (紫系: プライマリ色で選択済み)
                      if (section.aiSuggestions.isNotEmpty)
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: section.aiSuggestions.map((tag) {
                            final isOn =
                                selected[section.category]!.contains(tag);
                            return FilterChip(
                              avatar: Icon(
                                Icons.auto_awesome,
                                size: 14,
                                color: isOn
                                    ? Colors.white
                                    : colorScheme.onSurface
                                        .withValues(alpha: 0.55),
                              ),
                              label: Text('#$tag'),
                              selected: isOn,
                              showCheckmark: false,
                              visualDensity: const VisualDensity(
                                horizontal: -1,
                                vertical: -1,
                              ),
                              labelStyle: TextStyle(
                                color: isOn
                                    ? Colors.white
                                    : colorScheme.onSurface
                                        .withValues(alpha: 0.75),
                                fontWeight: isOn
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                              ),
                              selectedColor: colorScheme.primary,
                              backgroundColor: colorScheme.onSurface
                                  .withValues(alpha: 0.08),
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              onSelected: (v) {
                                setDlg(() {
                                  if (v) {
                                    selected[section.category]!.add(tag);
                                  } else {
                                    selected[section.category]!.remove(tag);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      // みんなのタグ: 同じ・似た作品に他の利用者が付けたタグ (人数付き)
                      if (section.communitySuggestions.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.groups_outlined,
                                size: 12,
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                l.detail_page_ai_from_community,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: section.communitySuggestions.map((t) {
                            final isOn = selected[section.category]!
                                .contains(t.name);
                            return FilterChip(
                              label: Text('#${t.name}  ${t.count}'),
                              selected: isOn,
                              showCheckmark: false,
                              visualDensity: const VisualDensity(
                                horizontal: -1,
                                vertical: -1,
                              ),
                              labelStyle: TextStyle(
                                color: isOn
                                    ? Colors.white
                                    : colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                fontWeight: isOn
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                fontSize: 12,
                              ),
                              selectedColor: Colors.blue.shade600,
                              backgroundColor: colorScheme.onSurface
                                  .withValues(alpha: 0.05),
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              onSelected: (v) {
                                setDlg(() {
                                  if (v) {
                                    selected[section.category]!.add(t.name);
                                  } else {
                                    selected[section.category]!
                                        .remove(t.name);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                      // 既存ライブラリからの候補 (緑系: 未選択が既定)
                      if (section.librarySuggestions.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.library_books_outlined,
                                size: 12,
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                L10n.of(context)!
                                    .detail_page_ai_from_library,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: section.librarySuggestions.map((tag) {
                            final isOn =
                                selected[section.category]!.contains(tag);
                            return FilterChip(
                              label: Text('#$tag'),
                              selected: isOn,
                              showCheckmark: false,
                              visualDensity: const VisualDensity(
                                horizontal: -1,
                                vertical: -1,
                              ),
                              labelStyle: TextStyle(
                                color: isOn
                                    ? Colors.white
                                    : colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                fontWeight: isOn
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                fontSize: 12,
                              ),
                              selectedColor: Colors.green.shade600,
                              backgroundColor: colorScheme.onSurface
                                  .withValues(alpha: 0.05),
                              side: BorderSide.none,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              onSelected: (v) {
                                setDlg(() {
                                  if (v) {
                                    selected[section.category]!.add(tag);
                                  } else {
                                    selected[section.category]!.remove(tag);
                                  }
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 4),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx, false),
                child: Text(l.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx, true),
                style: TextButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(l.detail_page_ai_apply),
              ),
            ],
          ),
        );
      },
    );

    if (applied != true || !mounted) return;

    // 既存タグに採用チップを追加し、重複除去して再セット
    setState(() {
      for (final s in sections) {
        final chosen = selected[s.category] ?? const <String>{};
        if (chosen.isEmpty) continue;
        final existing = _parseHashtags(s.controller.text);
        final merged = <String>[
          ...existing,
          ...chosen.where((t) => !existing.contains(t)),
        ];
        s.controller.text = merged.map((t) => '#$t').join(' ');
      }
    });
  }

  /// "#foo #bar" → ["foo", "bar"] にパース (# なしテキストにも寛容)
  List<String> _parseHashtags(String raw) {
    if (raw.trim().isEmpty) return [];
    return raw
        .split(RegExp(r'\s*#\s*'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }

  //メタデータからタイトルを取得
  Future<void> _fetchTitleFromUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    if (_isFetchingTitle) return; // 二重押下防止

    setState(() {
      _isFetchingTitle = true;
    });

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: const {
          // 多くのサイトでボット扱いされないよう、
          // モバイル Safari 相当の UA と一般的な Accept ヘッダを付与
          'User-Agent':
              'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) '
              'AppleWebKit/605.1.15 (KHTML, like Gecko) '
              'Version/17.0 Mobile/15E148 Safari/604.1',
          'Accept':
              'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
          'Accept-Language': 'ja,en;q=0.9',
        },
      ).timeout(const Duration(seconds: 8));

      if (!mounted) return;

      if (response.statusCode == 200) {
        // charset 未宣言のサイト (141tube 等) は response.body が latin1 扱いで
        // 文字化けするため、明示的にデコードする
        final document = parse(decodeHttpBody(response));
        // <title> → og:title → twitter:title の順に探す
        String? found;
        final titleTag = document.getElementsByTagName('title').firstOrNull;
        if (titleTag != null && titleTag.text.trim().isNotEmpty) {
          found = titleTag.text.trim();
        }
        if (found == null || found.isEmpty) {
          final og = document
              .querySelector('meta[property="og:title"]')
              ?.attributes['content']
              ?.trim();
          if (og != null && og.isNotEmpty) found = og;
        }
        if (found == null || found.isEmpty) {
          final tw = document
              .querySelector('meta[name="twitter:title"]')
              ?.attributes['content']
              ?.trim();
          if (tw != null && tw.isNotEmpty) found = tw;
        }

        if (found != null && found.isNotEmpty) {
          setState(() {
            _titleController.text = found!;
          });
        } else {
          _showMessage(L10n.of(context)!.detail_page_fetch_title_fail);
        }
      } else {
        _showMessage(L10n.of(context)!.detail_page_fetch_page_fail);
      }
    } catch (e) {
      if (mounted) {
        _showMessage(L10n.of(context)!.detail_page_ex);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isFetchingTitle = false;
        });
      }
    }
  }

  //削除確認と削除処理
  void _confirmDelete() async {
    final colorScheme = Theme.of(context).colorScheme;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: colorScheme.secondary,
            title: Center(
              child: Text(
                L10n.of(context)!.detail_page_delete_confirm01,
                textAlign: TextAlign.center,
              ),
            ),
            content: Text(
              L10n.of(context)!.detail_page_delete_confirm02,
              textAlign: TextAlign.center,
            ),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: ButtonStyle(
                  elevation: MaterialStateProperty.all(0),
                  backgroundColor: MaterialStateProperty.all(Colors.grey[300]),
                  foregroundColor: MaterialStateProperty.all(Colors.black),
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                child: Text(L10n.of(context)!.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: ButtonStyle(
                  elevation: MaterialStateProperty.all(0),
                  backgroundColor: MaterialStateProperty.all(
                    colorScheme.primary,
                  ),
                  foregroundColor: MaterialStateProperty.all(Colors.white),
                  shape: MaterialStateProperty.all(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                child: Text(L10n.of(context)!.delete),
              ),
            ],
          ),
    );

    if (shouldDelete == true) {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList('saved_metadata') ?? [];
      final rankingList = prefs.getStringList('saved_ranking') ?? [];

      // オフライン動画ファイル + 位置 prefs を先に削除
      if (widget.url != null && widget.url!.isNotEmpty) {
        await OfflineCleanup.forUrls([widget.url!]);
      }

      final updatedList =
          savedList.where((item) {
            final map = jsonDecode(item) as Map<String, dynamic>;
            return map['url'] != widget.url;
          }).toList();

      final updatedRanking =
          rankingList
              .map((jsonStr) => jsonDecode(jsonStr) as Map<String, dynamic>)
              .where((item) => item['url'] != widget.url)
              .map((item) => jsonEncode(item))
              .toList();

      await prefs.remove('saved_metadata');
      await prefs.setStringList('saved_metadata', updatedList);
      await prefs.setStringList('saved_ranking', updatedRanking);
      //final confirm = prefs.getStringList('saved_metadata');
      //print('saved: $confirm');

      ref.read(randomImageReloadProvider.notifier).state++;

      Navigator.pop(context, true);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  //画像から色を取得
  Future<void> _updatePalette() async {
    try {
      final imageUrl = widget.image ?? _thumbnailUrl;
      if (imageUrl == null || imageUrl.isEmpty) {
        return;
      }

      final ImageProvider imageProvider = isLocalThumbnailPath(imageUrl)
          ? FileImage(File(stripFileScheme(imageUrl)))
          : NetworkImage(imageUrl);

      // 大きな写真ライブラリ画像を main isolate でフルデコードすると
      // 数秒フリーズするため、サムネ用途では 100x100 に縮小してから
      // パレット生成する (十分な精度 & 数十ms で完了)
      final PaletteGenerator paletteGenerator =
          await PaletteGenerator.fromImageProvider(
        imageProvider,
        size: const Size(100, 100),
        maximumColorCount: 8,
      );

      if (!mounted) return;
      setState(() {
        _dominantColor =
            paletteGenerator.dominantColor?.color ?? const Color(0xFF2C2C2C);
      });
    } catch (e) {
      debugPrint('Failed to generate palette: $e');
    }
  }

  Widget _buildIconWithLabel(
    IconData icon,
    String label,
    VoidCallback onPressed, {
    Key? key,
  }) {
    return Padding(
      key: key, // ← ここが重要
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: GestureDetector(
        onTap: onPressed,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // 閲覧モードのヘッダーから呼び出す共有アクション
  Future<void> _shareItem() async {
    final url = _urlController.text.trim();
    final title = _titleController.text.trim();
    final text = title.isNotEmpty && url.isNotEmpty
        ? '$title\n$url'
        : (url.isNotEmpty ? url : title);
    if (text.isEmpty) return;
    await Share.share(text);
  }

  /// Premium+ 機能のトリガーボタン。
  /// - 無料ユーザー: 金色 (`0xFFB8860B`) + 鍵アイコンを追記
  /// - Premium+: colorScheme.primary の通常表示
  Widget _buildPremiumTextButton({
    required IconData icon,
    required String label,
    required ColorScheme colorScheme,
    required VoidCallback onPressed,
  }) {
    final locked = !_isPremium;
    final color = locked ? const Color(0xFFB8860B) : colorScheme.primary;
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        // ボタンの視認性向上のためうっすら背景を敷く
        backgroundColor: color.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      ),
      icon: Icon(icon, color: color, size: 18),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(color: color, fontSize: 12),
          ),
          if (locked) ...[
            const SizedBox(width: 4),
            Icon(Icons.lock, color: color, size: 12),
          ] else if (ref
              .watch(unlockBadgesProvider)
              .contains(UnlockFeature.addImage)) ...[
            // 購入で解放された直後は、鍵の位置に NEW を出す
            const SizedBox(width: 6),
            const UnlockNewBadge(),
          ],
        ],
      ),
    );
  }

  Future<void> _launchUrl() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context)!.detail_page_url_unable)),
      );
      return;
    }
    // 外部ブラウザで開く (アプリ内ブラウザは再生ボタンの長押しに移設)
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context)!.detail_page_url_unable)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context)!.detail_page_url_unable)),
        );
      }
    }
  }

  /// 再生ボタン長押し: 「元ページをアプリ内ブラウザで開きますか？」ダイアログ → 開く
  Future<void> _promptOpenInAppBrowser() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    final l = L10n.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: colorScheme.secondary,
        title: Center(
          child: Text(
            l.detail_page_open_in_app_browser_title,
            textAlign: TextAlign.center,
          ),
        ),
        content: Text(
          l.detail_page_open_in_app_browser_body,
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            style: ButtonStyle(
              elevation: MaterialStateProperty.all(0),
              backgroundColor: MaterialStateProperty.all(Colors.grey[300]),
              foregroundColor: MaterialStateProperty.all(Colors.black),
              shape: MaterialStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, true),
            style: ButtonStyle(
              elevation: MaterialStateProperty.all(0),
              backgroundColor: MaterialStateProperty.all(colorScheme.primary),
              foregroundColor: MaterialStateProperty.all(Colors.white),
              shape: MaterialStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            child: Text(l.ok),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    ref.read(browserSessionProvider.notifier).requestOpen(
          url,
          title: _titleController.text.trim(),
        );
  }

  //============
  //画像の保存機能
  //============

  //ローカル画像リストを定義
  List<String> _localImagePaths = [];

  //SharedPreferencesから画像パスを読み込み／保存
  Future<void> _loadLocalImages() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'local_images_${_urlController.text}';
    final fileNames = prefs.getStringList(key) ?? [];

    final directory = await getApplicationDocumentsDirectory();
    setState(() {
      //_localImagePaths = paths;
      _localImagePaths =
          fileNames.map((name) => path.join(directory.path, name)).toList();
      _localImageMaxIndex = _localImagePaths.length + 1;
    });
  }

  //保存処理
  Future<void> _saveLocalImages() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'local_images_${_urlController.text}';
    final fileNames = _localImagePaths.map((p) => path.basename(p)).toList();
    await prefs.setStringList(key, fileNames);
  }

  /// ローカル画像を作品サムネイルとして採用
  /// saved_metadata の image フィールドを file://<path> で置き換え、
  /// 表示中の _thumbnailUrl も更新する
  Future<void> _setAsThumbnail(String localPath) async {
    final l = L10n.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: colorScheme.secondary,
        title: Text(l.detail_page_set_as_thumbnail_title),
        content: Text(l.detail_page_set_as_thumbnail_body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, true),
            child: Text(l.ok),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    final fileUri = 'file://$localPath';

    // saved_metadata の該当エントリを更新
    // - image: 新カスタムサムネ (file://) — グリッド/リストで使う
    // - original_image: 初回のみ元 URL 由来サムネを退避 (詳細ページ 1 ページ目で使う)
    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('saved_metadata') ?? [];
    final updated = <String>[];
    for (final s in savedList) {
      try {
        final map = jsonDecode(s) as Map<String, dynamic>;
        if (map['url'] == url) {
          // 元の URL 由来サムネを退避 (既に退避済み or 現在の image が file:// なら維持)
          final existingOrig = map['original_image'];
          if (existingOrig == null ||
              (existingOrig is String && existingOrig.isEmpty)) {
            final currentImage = map['image'];
            if (currentImage is String &&
                currentImage.isNotEmpty &&
                !isLocalThumbnailPath(currentImage)) {
              map['original_image'] = currentImage;
            }
          }
          map['image'] = fileUri;
          updated.add(jsonEncode(map));
        } else {
          updated.add(s);
        }
      } catch (_) {
        updated.add(s);
      }
    }
    await prefs.setStringList('saved_metadata', updated);

    if (!mounted) return;
    setState(() {
      _thumbnailUrl = fileUri;
      // まだ _originalThumbnailUrl が未設定なら、退避した元 URL サムネを反映
      if ((_originalThumbnailUrl == null || _originalThumbnailUrl!.isEmpty) &&
          widget.image != null &&
          widget.image!.isNotEmpty &&
          !isLocalThumbnailPath(widget.image)) {
        _originalThumbnailUrl = widget.image;
      }
    });
    // グリッド / リスト画面のランダムイメージ双方を更新
    ref.read(randomImageReloadProvider.notifier).state++;
    ref.read(listReloadProvider.notifier).state++;
    // Flutter の画像キャッシュに古いエントリが残っていると再表示されないので破棄
    imageCache.clear();
    imageCache.clearLiveImages();
    _updatePalette();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.detail_page_set_as_thumbnail_done)),
      );
    }
  }

  //追加処理
  Future<void> _addLocalImage() async {
    final picker = ImagePicker();
    // 巨大な写真 (数十MB / 4000x3000) をそのまま保存すると
    // 詳細ページを開くたびに main isolate が数秒フリーズするため、
    // ピック時にリサイズ + 再エンコードして 2K 相当以下に抑える
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );

    if (pickedFile == null) return;

    // アプリ内にコピー
    final directory = await getApplicationDocumentsDirectory();
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${pickedFile.name}';
    final savedPath = path.join(directory.path, fileName);
    await File(pickedFile.path).copy(savedPath);

    setState(() {
      _localImagePaths.add(savedPath);
      _localImageMaxIndex = _localImagePaths.length + 1;
    });
  }

  //削除処理
  void _removeLocalImage(int index) async {
    final pathToRemove = _localImagePaths[index];

    // 削除対象がカスタムサムネとして設定中なら、先に元 (URL 由来 or null) に戻す
    final current = _thumbnailUrl;
    final isCurrentThumb = current != null &&
        isLocalThumbnailPath(current) &&
        stripFileScheme(current) == pathToRemove;

    setState(() {
      _localImagePaths.removeAt(index);
      _localImageMaxIndex = _localImagePaths.length + 1;
      if (_localImageCorrentIndex > _localImageMaxIndex) {
        _localImageCorrentIndex = _localImageMaxIndex;
      }
    });

    if (isCurrentThumb) {
      // 現在サムネなら壊れリンクを残さないよう自動で元に戻す
      await _revertThumbnailToDefault(showSnackBar: false);
    }

    final file = File(pathToRemove);
    if (await file.exists()) {
      await file.delete();
    }

    await _saveLocalImages();
  }

  /// saved_metadata から `original_image` を読み込んで _originalThumbnailUrl に反映。
  /// 見つからなければ widget.image が URL 由来 (非 file://) ならそれを暫定値にする。
  Future<void> _loadOriginalThumbnail() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedList = prefs.getStringList('saved_metadata') ?? [];
      String? origFromPrefs;
      for (final s in savedList) {
        try {
          final map = jsonDecode(s) as Map<String, dynamic>;
          if (map['url'] == url) {
            final v = map['original_image'];
            if (v is String && v.isNotEmpty) origFromPrefs = v;
            break;
          }
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        if (origFromPrefs != null) {
          _originalThumbnailUrl = origFromPrefs;
        } else if (widget.image != null &&
            widget.image!.isNotEmpty &&
            !isLocalThumbnailPath(widget.image)) {
          _originalThumbnailUrl = widget.image;
        }
      });
    } catch (_) {}
  }

  /// カスタムサムネ (file://<path>) を元の URL 由来サムネ (or null) に戻す。
  /// `_setAsThumbnail` の対称操作。無料ユーザーでも実行可能。
  Future<void> _revertThumbnailToDefault({bool showSnackBar = true}) async {
    final url = _urlController.text.trim();
    if (url.isEmpty) return;

    // 復帰先の優先順:
    // 1. saved_metadata の original_image (退避してあった元 URL サムネ)
    // 2. _originalThumbnailUrl (in-memory の退避値)
    // 3. widget.image が URL 由来ならそれ
    // どれも該当しない場合は null。次回起動時に URL からフェッチされる。
    String? restored;

    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('saved_metadata') ?? [];
    final updated = <String>[];
    for (final s in savedList) {
      try {
        final map = jsonDecode(s) as Map<String, dynamic>;
        if (map['url'] == url) {
          final orig = map['original_image'];
          if (orig is String && orig.isNotEmpty) {
            restored = orig;
          } else if (_originalThumbnailUrl != null &&
              _originalThumbnailUrl!.isNotEmpty) {
            restored = _originalThumbnailUrl;
          } else if (widget.image != null &&
              widget.image!.isNotEmpty &&
              !isLocalThumbnailPath(widget.image)) {
            restored = widget.image;
          }
          map['image'] = restored;
          // 元に戻したら退避も不要なので削除
          map.remove('original_image');
          updated.add(jsonEncode(map));
        } else {
          updated.add(s);
        }
      } catch (_) {
        updated.add(s);
      }
    }
    await prefs.setStringList('saved_metadata', updated);

    if (!mounted) return;
    setState(() {
      _thumbnailUrl = restored;
      _originalThumbnailUrl = null;
    });
    ref.read(randomImageReloadProvider.notifier).state++;
    ref.read(listReloadProvider.notifier).state++;
    imageCache.clear();
    imageCache.clearLiveImages();
    _updatePalette();

    if (showSnackBar && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context)!.detail_page_revert_thumbnail_done)),
      );
    }
  }

  /// サブスクリプション状態を確認
  Future<void> _checkSubscriptionStatus() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      final isPremium =
          customerInfo.entitlements.all["Premium Plan"]?.isActive ?? false;
      final isPro =
          customerInfo.entitlements.all["Pro Plan"]?.isActive ?? false;
      if (!mounted) return;
      setState(() {
        // Pro は Premium の全機能を含む
        _isPremium = isPremium || isPro;
        _isPro = isPro;
      });
    } catch (e) {
      debugPrint("Error fetching subscription status: $e");
    }
  }

  /// AI FAB の「今日は非表示」フラグ + 最終利用日を prefs から読み込む
  Future<void> _loadAiFabHiddenState() async {
    final prefs = await SharedPreferences.getInstance();
    final hiddenSaved = prefs.getString(_kPrefAiFabHiddenDate);
    final lastUsed = prefs.getString(_kPrefAiLastUsedDate);
    if (!mounted) return;
    setState(() {
      if (hiddenSaved == _todayKey()) {
        _aiFabHiddenToday = true;
      }
      _aiLastUsedDate = lastUsed;
    });
  }

  /// 今日の日付キー (yyyy-MM-dd)
  String _todayKey() {
    final n = DateTime.now();
    final m = n.month.toString().padLeft(2, '0');
    final d = n.day.toString().padLeft(2, '0');
    return '${n.year}-$m-$d';
  }

  /// FAB 右上 × タップ: 今日の日付を prefs に保存し、即座に非表示
  Future<void> _hideAiFabForToday() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefAiFabHiddenDate, _todayKey());
    if (!mounted) return;
    setState(() => _aiFabHiddenToday = true);
  }

  /*
  void _showSubscriptionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.star, color: Colors.amber),
              Text(
                'ArchiVe プレミアム',
                style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                '• 広告なし\n• 好みの傾向がわかる統計機能\n• URLからタイトルを自動入力',
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(height: 16),
              Text(
                '¥170/月',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey[200],
              ),
              onPressed: () => Navigator.pop(context),
              child: const Text('キャンセル', style: TextStyle(color: Colors.black)),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
              onPressed: () {
                Navigator.pop(context);
                _startPurchase();
              },
              child: const Text('購入する', style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  void _startPurchase() async {
    try {
      final offerings = await Purchases.getOfferings();
      final offering = offerings.current;

      if (offering != null && offering.availablePackages.isNotEmpty) {
        final package = offering.availablePackages.first;

        // 購入処理（PurchaseResultを受け取る）
        final purchaseResult = await Purchases.purchasePackage(package);

        // 最新のCustomerInfoを取得
        final customerInfo = await Purchases.getCustomerInfo();

        // RevenueCatのEntitlement IDを確認（例: "premium"）
        if (customerInfo.entitlements.all["Premium Plan"]?.isActive ?? false) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('プレミアムを購入しました！')));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('購入は完了しましたが、プレミアムが有効化されませんでした')),
          );
        }
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('購入可能なプランが見つかりません')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('購入エラー: $e')));
    }
  }
  */

  static Future<bool> _checkPremium() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      return customerInfo.entitlements.all['Premium Plan']?.isActive ?? false;
    } catch (e) {
      debugPrint('Subscription check error: $e');
      return false;
    }
  }

  //レビュー促進画面
  Future<void> showReviewPrompt(BuildContext context) async {
    final inAppReview = InAppReview.instance;
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: colorScheme.secondary,
          title: Text(L10n.of(context)!.detail_page_review_confirm01),
          // おじぎの絵柄。お願いする場面なので購入完了と同じものを使う
          content: CharaDialogContent(
            chara: Chara.thanks,
            message: L10n.of(context)!.detail_page_review_confirm02,
          ),
          actions: [
            // 不具合報告
            TextButton(
              style: ButtonStyle(
                elevation: MaterialStateProperty.all(0),
                backgroundColor: MaterialStateProperty.all(Colors.grey[300]),
                foregroundColor: MaterialStateProperty.all(Colors.black),
                shape: MaterialStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                _openSupport();
              },
              child: Text(L10n.of(context)!.detail_page_review_contact_support),
            ),

            // レビューする
            TextButton(
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all(colorScheme.primary),
                foregroundColor: MaterialStateProperty.all(Colors.white),
                shape: MaterialStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              onPressed: () async {
                Navigator.pop(context);

                if (await inAppReview.isAvailable()) {
                  await inAppReview.requestReview();
                }
              },
              child: Text(L10n.of(context)!.detail_page_review_now),
            ),

            // あとで
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(L10n.of(context)!.detail_page_review_later),
            ),
          ],
        );
      },
    );
  }

  void _openSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'walkinggoblins@gmail.com',
      query: Uri.encodeQueryComponent(
        L10n.of(context)!.detail_page_mail_subject,
      ),
    );

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _maybeShowReviewPrompt() async {
    final prefs = await SharedPreferences.getInstance();

    final alreadyReviewed = prefs.getBool('review_prompted') ?? false;
    final saveCount = prefs.getInt('save_count') ?? 0;

    await prefs.setInt('save_count', saveCount + 1);

    // 初回: 10件目で表示
    if (!alreadyReviewed && saveCount + 1 >= 10) {
      await prefs.setBool('review_prompted', true);
      await prefs.setInt('review_last_prompted_ms', DateTime.now().millisecondsSinceEpoch);
      if (!mounted) return;
      await showReviewPrompt(context);
      return;
    }

    // 2ヶ月ごとの再表示
    if (alreadyReviewed) {
      final now = DateTime.now();
      final lastMs = prefs.getInt('review_last_prompted_ms');
      if (lastMs == null) {
        // 既存ユーザー移行時: 今日を起点にセットして今回はスキップ
        await prefs.setInt('review_last_prompted_ms', now.millisecondsSinceEpoch);
        return;
      }
      final lastDate = DateTime.fromMillisecondsSinceEpoch(lastMs);
      final twoMonthsLater = DateTime(lastDate.year, lastDate.month + 2, lastDate.day);
      if (now.isAfter(twoMonthsLater)) {
        await prefs.setInt('review_last_prompted_ms', now.millisecondsSinceEpoch);
        if (!mounted) return;
        await showReviewPrompt(context);
      }
    }
  }

  //ファビコン作成
  String _getFaviconUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return "";
    return "${uri.scheme}://${uri.host}/favicon.ico";
  }

  //チュートリアル - フォーカス位置を推定
  Rect getRectFromKey(GlobalKey key, BuildContext context) {
    final box = key.currentContext!.findRenderObject() as RenderBox;
    final overlay =
        Overlay.of(context, rootOverlay: true).context.findRenderObject()
            as RenderBox;

    final pos = box.localToGlobal(Offset.zero, ancestor: overlay);
    return pos & box.size;
  }

  //チュートリアル - 説明バルーン
  Positioned _buildBalloonFromRect(
    Rect rect,
    String text, {
    double offsetX = 0,
    double offsetY = -72,
  }) {
    return Positioned(
      left: rect.left + offsetX,
      top: rect.top + offsetY,
      child: _TutorialBalloon(text: text),
    );
  }

  //チュートリアル - タイトル取得ボタンの表示処理
  Future<void> startFetchTitleTutorial() async {
    final context = _fetchTitleKey.currentContext;
    if (context == null) return;

    // ① スクロールして表示
    await Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      alignment: 0.5, // 画面中央寄せ
    );

    // ② レイアウトが安定するのを待つ
    await Future.delayed(const Duration(milliseconds: 50));

    // ③ チュートリアルステップへ
    ref.read(tutorialStepProvider.notifier).state = TutorialStep.fetchTitle;
  }

  //チュートリアル - 保存ボタンの表示処理（最上部までスクロールして AppBar を表示）
  Future<void> startSaveTutorial() async {
    // AppBar を確実に表示
    if (!_showChrome) setState(() => _showChrome = true);

    // 最上部までスクロール
    if (_detailScrollController.hasClients &&
        _detailScrollController.offset > 0) {
      await _detailScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }

    // レイアウトが安定するのを待つ
    await Future.delayed(const Duration(milliseconds: 80));

    if (!mounted) return;
    ref.read(tutorialStepProvider.notifier).state = TutorialStep.saveItem;
  }

  //サムネクリック時の処理
  Future<void> openPlayer(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList('saved_metadata') ?? [];
    final allItems = jsonList
        .map((s) {
          try {
            return Map<String, dynamic>.from(jsonDecode(s));
          } catch (_) {
            return null;
          }
        })
        .whereType<Map<String, dynamic>>()
        .toList();

    // 該当アイテムにローカル動画パスがあればオフライン再生を優先
    final currentItem = allItems.firstWhere(
      (item) => item['url'] == url,
      orElse: () => <String, dynamic>{},
    );
    final localPath = OfflineVideoPaths.resolve(currentItem['localVideoPath']);
    if (localPath != null &&
        localPath.isNotEmpty &&
        File(localPath).existsSync()) {
      if (!mounted) return;
      // GlobalPlayerLayer で再生開始 (Navigator.push 不使用)
      await ref.read(miniPlayerProvider.notifier).start(
            filePath: localPath,
            title: currentItem['title']?.toString() ?? '',
            itemUrl: url,
            // 音声のみアイテムは映像が無いので、サムネイルをアートワークとして渡す
            isAudioOnly: currentItem['isAudioOnly'] == true,
            artworkUrl: currentItem['image']?.toString(),
          );
      return;
    }

    final List<Map<String, dynamic>> queue;
    if (widget.listName != null && widget.listName!.isNotEmpty) {
      final filtered = allItems
          .where((item) => item['listName'] == widget.listName)
          .toList();
      queue = filtered.isNotEmpty ? filtered : allItems;
    } else {
      queue = allItems;
    }

    final index = queue.indexWhere((item) => item['url'] == url);
    final safeIndex = index >= 0 ? index : 0;
    if (!mounted) return;
    // オンライン動画: 既存のアプリ内ブラウザに新規タブとして開く
    ref.read(browserSessionProvider.notifier).requestOpen(
          queue[safeIndex]['url']?.toString() ?? url,
          title: queue[safeIndex]['title']?.toString() ?? '',
          playlistItems: queue,
          playlistIndex: safeIndex,
        );
  }
}

//チュートリアル - 案内コメント
class _TutorialBalloon extends StatelessWidget {
  final String text;

  const _TutorialBalloon({required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: const BoxConstraints(maxWidth: 260),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: Colors.black, height: 1.4),
        ),
      ),
    );
  }
}

class _InfoRowSpec {
  final String label;
  final String value;
  final Widget? trailing;
  /// タグ表示にする場合に指定。null の場合は [value] を Text として表示。
  final List<String>? tags;
  /// tags のカテゴリキー (`cast` / `genre` / `series` / `maker` / `label`)。
  /// タップ時に search_metadata のどのフィールドで絞り込むかを決める。
  final String? tagCategory;
  const _InfoRowSpec(
    this.label,
    this.value, {
    this.trailing,
    this.tags,
    this.tagCategory,
  });
}

/// 閲覧モードの情報カードで、出演/ジャンル/シリーズ/メーカー/レーベル値を
/// チップ表示するための小さなチップ。カードの枠デザインは変えず、
/// テキスト部分のみを置き換える用途。
class _InfoTagChip extends StatelessWidget {
  final String label;
  final bool isDark;
  final VoidCallback? onTap;
  const _InfoTagChip({
    required this.label,
    required this.isDark,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.grey.shade200;
    final fg = isDark ? Colors.white : Colors.black87;
    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '#$label',
        style: TextStyle(
          color: fg,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
      ),
    );
    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: content,
      ),
    );
  }
}

class _AiTagSection {
  /// 選択状態の一意キー。
  /// 表示名 (label) は利用者が付け替えられ、2 つのタグに同じ名前を
  /// 付けることもできるため、キーには使えない。
  final String category;
  final String label;
  /// AI が提案したタグ (現在の作品に無いもの)
  final List<String> aiSuggestions;
  /// ユーザーのライブラリ内に存在する既存タグ
  /// - 現在の作品/AI 提案タグと重複するものを除外
  /// - 現在タグ + AI 提案タグを「アンカー」とし、同じ作品に共起した回数の多い順にソート
  /// - 共起 0 のタグは非表示 (アンカーが無い場合はアルファベット順で全件)
  /// - 最大 [_maxLibrarySuggestions] 件まで
  final List<String> librarySuggestions;

  /// みんなのタグ (現在の作品・AI 提案と重複するものは除く)
  final List<CommunityTag> communitySuggestions;
  final TextEditingController controller;

  static const int _maxLibrarySuggestions = 15;

  _AiTagSection(
    this.category,
    this.label,
    List<String> ai,
    Set<String> librarySet,
    Set<String> currentTags,
    Map<String, int> coOccurCounts,
    this.controller, {
    List<CommunityTag> community = const [],
  })  : aiSuggestions = ai.where((t) => !currentTags.contains(t)).toList(),
        communitySuggestions = community
            .where((t) => !currentTags.contains(t.name) && !ai.contains(t.name))
            .toList(),
        librarySuggestions = _buildLibrarySuggestions(
          librarySet: librarySet,
          currentTags: currentTags,
          // みんなのタグに出したものはライブラリ候補に重ねて出さない
          aiTags: [...ai, ...community.map((t) => t.name)],
          coOccurCounts: coOccurCounts,
        );

  static List<String> _buildLibrarySuggestions({
    required Set<String> librarySet,
    required Set<String> currentTags,
    required List<String> aiTags,
    required Map<String, int> coOccurCounts,
  }) {
    final candidates = librarySet
        .where((t) => !currentTags.contains(t) && !aiTags.contains(t))
        .toList();
    final hasAnchor = coOccurCounts.isNotEmpty;
    if (hasAnchor) {
      // アンカーと共起したことのあるタグだけを残し、共起回数の多い順にソート
      final ranked = candidates
          .where((t) => (coOccurCounts[t] ?? 0) > 0)
          .toList()
        ..sort((a, b) {
          final ca = coOccurCounts[a] ?? 0;
          final cb = coOccurCounts[b] ?? 0;
          if (ca != cb) return cb.compareTo(ca);
          return a.compareTo(b);
        });
      return ranked.take(_maxLibrarySuggestions).toList();
    }
    // アンカーが 1 個も無い場合 (新規作品 + AI 提案空) はアルファベット順で最大件数まで
    candidates.sort();
    return candidates.take(_maxLibrarySuggestions).toList();
  }
}

class _CopyIconButton extends StatelessWidget {
  final String value;
  final Color iconColor;
  final String copiedLabel;

  const _CopyIconButton({
    required this.value,
    required this.iconColor,
    required this.copiedLabel,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: value));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(copiedLabel),
              duration: const Duration(seconds: 1),
              behavior: SnackBarBehavior.floating,
            ),
          );
      },
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(Icons.copy_rounded, size: 18, color: iconColor),
      ),
    );
  }
}
