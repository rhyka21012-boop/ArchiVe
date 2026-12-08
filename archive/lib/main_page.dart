import 'dart:io';
import 'dart:convert';

import 'package:flutter/services.dart' show Clipboard, MethodChannel;
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:archive_app/detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'list_page.dart';
import 'search_page.dart';
import 'analitics_page.dart';
import 'setting_page.dart';
import 'my_ad_widget.dart';
import 'ad_badge_provider.dart';
import 'unlock_badges.dart';
import 'l10n/app_localizations.dart';
import 'duplicate_url.dart';
import 'thumbnail_queue_provider.dart';
import 'home_tab_index_provider.dart';
import 'save_limit_helper.dart';
import 'app_group_service.dart';
import 'random_image_reload_provider.dart';
import 'list_reload_provider.dart';
import 'my_flutter_app_icons.dart';
import 'theme_provider.dart';
import 'activity_service.dart';
import 'download_queue_provider.dart';
import 'download_ad_service.dart';
import 'mini_player_provider.dart';
import 'browser_session_provider.dart';
import 'search_result_page.dart';
import 'browser_home_page.dart';
import 'browser_scroll_top_provider.dart';
import 'main.dart' show rootScaffoldMessengerKey;

class MainPage extends ConsumerStatefulWidget {
  const MainPage({Key? key}) : super(key: key);

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  //late TabController _tabController;
  int _selectedIndex = 0;
  bool _isPremium = false; //サブスク購入状態を保持

  final GlobalKey<ListPageState> _listPageKey = GlobalKey<ListPageState>();
  final GlobalKey<SearchPageState> _SearchPageKey =
      GlobalKey<SearchPageState>();
  final GlobalKey<AnalyticsPageState> _AnalyticsPageKey =
      GlobalKey<AnalyticsPageState>();
  // ブラウザタブ内のネスト Navigator (BrowserPage → SearchResultPage を browser 内で push)
  final GlobalKey<NavigatorState> _browserNavKey =
      GlobalKey<NavigatorState>(debugLabel: 'browserNav');

  RewardedAd? _rewardedAd;
  String? _lastCheckedClipboardUrl; // Android用
  int? _lastClipboardChangeCount; // iOS用

  static const _clipboardChannel = MethodChannel(
    'com.walkinggoblins.archive/clipboard',
  );

  //保存済みバージョン保存用キー
  static const _shownVersionKey = 'last_shown_update_version';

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

    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await AppTrackingTransparency.requestTrackingAuthorization();
      checkAppVersion(context);
      await _processPendingShare();
      await _checkClipboard();
    });
    _checkSubscriptionStatus();
    _recordAppLaunch();

    _loadAd();

    // ダウンロード完了時のインターステイシャルは廃止。
    // 開始側 (detail_page._handleOfflineDownload) の maybeShowBeforeDownload
    // に一本化し、ダウンロード中の詳細画面を開いた際に「後から」広告が
    // 表示される事故を防ぐ。

    // ダウンロード状態を監視:
    //  - 新規に downloading になったタスク → 「実際に開始した」ときのみ広告カウント + 表示
    //    (失敗して download にすら至らなかったものは広告に含めない)
    //  - 新規に failed になったタスク → SnackBar 通知
    ref.listenManual<List<DownloadTask>>(downloadQueueProvider, (prev, next) {
      final prevList = prev ?? const <DownloadTask>[];
      for (final t in next) {
        final prevStatus =
            prevList.firstWhere((p) => p.id == t.id, orElse: () => t).status;
        // ── 開始検知 (queued → downloading への遷移) ──
        if (t.status == DownloadStatus.downloading &&
            prevStatus != DownloadStatus.downloading) {
          // 一括再ダウンロード (クラウド復元) は件数ぶん数えない。
          // 利用者の操作は「復元」1 回なので、途中で何度も広告を挟まない。
          if (mounted && !t.suppressStartAd) {
            DownloadAdService().maybeShowBeforeDownload(context);
          }
        }
        // ── 失敗検知 ──
        if (t.status == DownloadStatus.failed &&
            prevStatus != DownloadStatus.failed) {
          final l = L10n.of(context)!;
          final title = t.title.isNotEmpty ? t.title : t.url;
          final reason = t.error?.isNotEmpty == true ? '\n${t.error}' : '';
          final bookmarkHint =
              t.wasFromNewSave ? '\n${l.download_failed_but_saved}' : '';
          rootScaffoldMessengerKey.currentState?.showSnackBar(
            SnackBar(
              content: Text(
                '${l.detail_page_offline_failed}: $title$bookmarkHint$reason',
              ),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 5),
            ),
          );
        }
      }
    });

    // オフライン動画プレイヤー終了を監視 → 3 回に 1 回インターステイシャル
    ref.listenManual<MiniPlayerState>(miniPlayerProvider, (prev, next) {
      final wasActive = prev?.controller != null;
      final isActive = next.controller != null;
      if (wasActive && !isActive) {
        if (!mounted) return;
        DownloadAdService().maybeShowAfterOfflinePlayback(context);
      }
    });

    // アプリ内ブラウザで URL を開くリクエスト (grid/detail からの動画再生等)
    ref.listenManual<BrowserOpenRequest?>(browserSessionProvider,
        (prev, next) {
      if (next == null) return;
      if (prev?.seq == next.seq) return;
      _handleBrowserOpen(next);
    });
  }

  /// browserSessionProvider に URL が積まれた時のハンドラ
  void _handleBrowserOpen(BrowserOpenRequest req) {
    if (!mounted) return;
    // MainPage の上に別ルート (GridPage/DetailPage 等) が push されている場合、
    // ボトムナビ (= MainPage) は下敷きなのでタブ切替しても画面が変わらない。
    // まずルート Navigator を root まで pop してから切替。
    final rootNav = Navigator.of(context, rootNavigator: true);
    if (rootNav.canPop()) {
      rootNav.popUntil((r) => r.isFirst);
    }
    // Browser タブに切替 (index 2)
    if (_selectedIndex != 2) {
      setState(() => _selectedIndex = 2);
      ref.read(homeTabIndexProvider.notifier).state = 2;
    }
    // 常時ルートにある SearchResultPage 側の listener が
    // ref.listen(browserSessionProvider) を購読しているので、
    // タブ追加はそちらに委譲する。
  }

  /// アプリ起動時のユーザー行動記録 (ActivityService へ)
  Future<void> _recordAppLaunch() async {
    try {
      // プラン判定
      String plan = 'free';
      try {
        final info = await Purchases.getCustomerInfo();
        if (info.entitlements.all['Pro Plan']?.isActive ?? false) {
          plan = 'pro';
        } else if (info.entitlements.all['Premium Plan']?.isActive ?? false) {
          plan = 'premium';
        }
      } catch (_) {}
      final pkg = await PackageInfo.fromPlatform();
      final locale = WidgetsBinding
          .instance.platformDispatcher.locale
          .toLanguageTag();
      await ActivityService.recordLaunch(
        plan: plan,
        appVersion: pkg.version,
        locale: locale,
      );
    } catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    //_tabController.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _processPendingShare().then((_) => _checkClipboard());
    }
  }

  Future<void> _checkClipboard() async {
    // アプリ内でクリップボードに URL を書き込んだ直後 (例: リスト共有URLコピー) は
    // その URL でフックを発動させたくないため、1回だけスキップする
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('suppress_next_clipboard_check') ?? false) {
      await prefs.setBool('suppress_next_clipboard_check', false);
      // 現在の状態を「既読」として保存し、後続の check も誤発火しないようにする
      if (Platform.isIOS) {
        try {
          final result =
              await _clipboardChannel.invokeMethod<Map>('check');
          final changeCount =
              (result?['changeCount'] as num?)?.toInt();
          if (changeCount != null) {
            _lastClipboardChangeCount = changeCount;
            await prefs.setInt(_kPrefClipboardChangeCount, changeCount);
          }
        } catch (_) {}
      } else {
        final data = await Clipboard.getData(Clipboard.kTextPlain);
        final text = (data?.text ?? '').trim();
        _lastCheckedClipboardUrl = text;
        await prefs.setString(_kPrefClipboardUrl, text);
      }
      return;
    }

    if (Platform.isIOS) {
      await _checkClipboardIOS();
    } else {
      await _checkClipboardAndroid();
    }
  }

  // SharedPreferences キー（永続化することでアプリ再起動後も同じURLは再表示しない）
  static const _kPrefClipboardChangeCount = 'clipboard_last_change_count_ios';
  static const _kPrefClipboardUrl = 'clipboard_last_url_android';

  /// iOS: ネイティブで「ペーストダイアログを出さずに」URL存在と変更回数をチェックし、
  /// ユーザーがOKを押した時に初めてクリップボードを読む。
  Future<void> _checkClipboardIOS() async {
    Map? result;
    try {
      result = await _clipboardChannel.invokeMethod<Map>('check');
    } catch (_) {
      return;
    }
    if (result == null) return;

    final changeCount = (result['changeCount'] as num?)?.toInt() ?? 0;
    final hasUrl = result['hasURL'] as bool? ?? false;

    // 永続化された前回値を遅延ロード
    final prefs = await SharedPreferences.getInstance();
    _lastClipboardChangeCount ??= prefs.getInt(_kPrefClipboardChangeCount);

    // 前回チェックから変化がなければスキップ（ユーザーを煩わせない）
    if (changeCount == _lastClipboardChangeCount) return;
    _lastClipboardChangeCount = changeCount;
    await prefs.setInt(_kPrefClipboardChangeCount, changeCount);

    if (!hasUrl) return;
    if (!mounted) return;

    final confirmed = await _showClipboardConfirmDialog(previewText: null);
    if (confirmed != true || !mounted) return;

    // ユーザーがOKを押した瞬間にだけ読み取る → iOSペーストダイアログが1度だけ出る
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = (data?.text ?? '').trim();
    if (!text.startsWith('http://') && !text.startsWith('https://')) return;
    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DetailPage(url: text, listName: '選択なし', autoFetchTitle: true),
      ),
    );
  }

  /// Android: 既存ロジック（権限不要なので直接読み取り）
  Future<void> _checkClipboardAndroid() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = (data?.text ?? '').trim();
    if (!text.startsWith('http://') && !text.startsWith('https://')) return;

    // 永続化された前回URLを遅延ロード
    final prefs = await SharedPreferences.getInstance();
    _lastCheckedClipboardUrl ??= prefs.getString(_kPrefClipboardUrl);

    if (text == _lastCheckedClipboardUrl) return;
    _lastCheckedClipboardUrl = text;
    await prefs.setString(_kPrefClipboardUrl, text);

    if (!mounted) return;

    final confirmed = await _showClipboardConfirmDialog(previewText: text);
    if (confirmed != true || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DetailPage(url: text, listName: '選択なし', autoFetchTitle: true),
      ),
    );
  }

  Future<bool?> _showClipboardConfirmDialog({required String? previewText}) {
    final colorScheme = Theme.of(context).colorScheme;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L10n.of(ctx)!.clipboard_dialog_title),
        content: previewText == null
            ? null
            : Text(
                previewText,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
        actions: [
          TextButton(
            style: ButtonStyle(
              elevation: WidgetStateProperty.all(0),
              backgroundColor: WidgetStateProperty.all(Colors.grey[300]),
              foregroundColor: WidgetStateProperty.all(Colors.black),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(L10n.of(ctx)!.cancel),
          ),
          TextButton(
            style: ButtonStyle(
              elevation: WidgetStateProperty.all(0),
              backgroundColor: WidgetStateProperty.all(colorScheme.primary),
              foregroundColor: WidgetStateProperty.all(Colors.white),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(L10n.of(ctx)!.ok),
          ),
        ],
      ),
    );
  }

  // Share Extension (iOS) / Share Intent (Android) からのデータを処理して saved_metadata に保存する
  Future<void> _processPendingShare() async {
    if (Platform.isAndroid) {
      await _processAndroidShare();
      return;
    }

    final pending = await AppGroupService.getPendingShare();
    if (pending == null) return;

    final url = (pending['url'] as String? ?? '').trim();
    if (url.isEmpty) return;

    await AppGroupService.clearPendingShare();

    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('saved_metadata') ?? [];

    final data = <String, dynamic>{
      'url': url,
      'title': pending['title'] ?? '',
      'listName': pending['listName'] ?? '',
      'image': pending['image'] ?? '',
      'cast': '',
      'genre': '',
      'series': '',
      'label': '',
      'maker': '',
      'memo': '',
      'rating': null,
    };

    // 保存済みの URL なら、上書きするか確認する
    if (DuplicateUrl.exists(savedList, url)) {
      if (!mounted) return;
      if (!await DuplicateUrl.confirmOverwrite(context)) return;
      await prefs.setStringList(
        'saved_metadata',
        DuplicateUrl.mergeInto(savedList, data),
      );
      ref.read(randomImageReloadProvider.notifier).state++;
      ref.read(listReloadProvider.notifier).state++;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L10n.of(context)!.duplicate_url_overwritten)),
        );
      }
      return;
    }

    savedList.add(jsonEncode(data));
    await prefs.setStringList('saved_metadata', savedList);
    _enqueueThumbnailIfMissing(data);

    ref.read(randomImageReloadProvider.notifier).state++;
    ref.read(listReloadProvider.notifier).state++;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context)!.share_saved)),
      );
    }
  }

  /// 共有で受け取った作品に画像が無ければ、バックグラウンドで取得する
  void _enqueueThumbnailIfMissing(Map<String, dynamic> data) {
    if ((data['image'] ?? '').toString().isNotEmpty) return;
    ref.read(thumbnailQueueProvider.notifier).enqueue(
          url: (data['url'] ?? '').toString(),
          title: (data['title'] ?? '').toString(),
        );
  }

  // Android: 共有インテントで受け取った URL のダイアログを表示して保存する
  Future<void> _processAndroidShare() async {
    final url = await AppGroupService.getSharedUrl();
    if (url == null || url.isEmpty) return;
    await AppGroupService.clearSharedUrl();

    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('saved_metadata') ?? [];

    // 保存済みの URL なら、先に上書きするか確認する (保存ダイアログで入れた
    // タイトルやリストで上書きする)
    final overwrite = DuplicateUrl.exists(savedList, url);
    if (overwrite) {
      if (!await DuplicateUrl.confirmOverwrite(context)) return;
      if (!mounted) return;
    }

    final allLists = prefs.getStringList('all_lists') ?? [];
    final titleController = TextEditingController();
    bool isFetchingTitle = true;
    String selectedList = '';
    bool fetchStarted = false;
    String fetchedImageUrl = '';

    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          if (!fetchStarted) {
            fetchStarted = true;
            _fetchPageMeta(url).then((meta) {
              if (meta.title != null && titleController.text.isEmpty) {
                titleController.text = meta.title!;
              }
              fetchedImageUrl = meta.image ?? '';
              setDialogState(() => isFetchingTitle = false);
            });
          }
          final cs = Theme.of(ctx).colorScheme;
          // アプリ内の他のダイアログ (ブラウザの保存ダイアログ等) と見た目を揃える
          return AlertDialog(
            backgroundColor: cs.secondary,
            title: Text(L10n.of(context)!.share_dialog_title),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'URL',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    url,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        L10n.of(ctx)!.title,
                        style: const TextStyle(fontSize: 12),
                      ),
                      if (isFetchingTitle) ...[
                        const SizedBox(width: 8),
                        const SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ],
                    ],
                  ),
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      hintText: L10n.of(ctx)!.share_title_hint,
                      hintStyle: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    L10n.of(ctx)!.share_list_section,
                    style: const TextStyle(fontSize: 12),
                  ),
                  DropdownButton<String>(
                    value: selectedList,
                    isExpanded: true,
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(L10n.of(ctx)!.no_select),
                      ),
                      ...allLists.map(
                        (l) => DropdownMenuItem(value: l, child: Text(l)),
                      ),
                    ],
                    onChanged: (v) =>
                        setDialogState(() => selectedList = v ?? ''),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                style: TextButton.styleFrom(
                  elevation: 0,
                  backgroundColor: Colors.grey[300],
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(L10n.of(ctx)!.cancel),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  elevation: 0,
                  backgroundColor: cs.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(L10n.of(ctx)!.save),
              ),
            ],
          );
        },
      ),
    );

    final titleText = titleController.text.trim();
    titleController.dispose();

    if (confirmed != true) return;

    final data = <String, dynamic>{
      'url': url,
      'title': titleText,
      'listName': selectedList,
      'image': fetchedImageUrl,
      'cast': '',
      'genre': '',
      'series': '',
      'label': '',
      'maker': '',
      'memo': '',
      'rating': null,
    };

    if (overwrite) {
      await prefs.setStringList(
        'saved_metadata',
        DuplicateUrl.mergeInto(savedList, data),
      );
    } else {
      savedList.add(jsonEncode(data));
      await prefs.setStringList('saved_metadata', savedList);
      _enqueueThumbnailIfMissing(data);
    }

    ref.read(randomImageReloadProvider.notifier).state++;
    ref.read(listReloadProvider.notifier).state++;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            overwrite
                ? L10n.of(context)!.duplicate_url_overwritten
                : L10n.of(context)!.share_saved,
          ),
        ),
      );
    }
  }

  /// ボトムナビでの設定タブの位置 (_pages の並びと一致させる)
  static const _kSettingsTabIndex = 4;
  static const _kAnalyticsTabIndex = 3;

  // BottomNavigationBarのタップイベント
  void _onItemTapped(int index) {
    // 「ブラウザ」タブを再タップした場合は、現在ページの一番上へスクロール
    if (index == 2 && _selectedIndex == 2) {
      ref.read(browserScrollToTopProvider.notifier).state++;
      return;
    }
    setState(() => _selectedIndex = index);
    ref.read(homeTabIndexProvider.notifier).state = _selectedIndex;
    if (index == _kSettingsTabIndex) {
      ref.read(navAdBadgeSeenTodayProvider.notifier).markSeen();
    }
    if (index == _kAnalyticsTabIndex) {
      ref.read(unlockBadgesProvider.notifier).markSeen(UnlockFeature.analytics);
    }
    // ホームに来たらランダム表示を引き直す
    if (index == 0) {
      ref.read(homeVisitCounterProvider.notifier).state++;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(homeTabIndexProvider, (previous, next) {
      if (_selectedIndex != next) {
        setState(() {
          _selectedIndex = next;
        });
        if (next == _kSettingsTabIndex) {
          ref.read(navAdBadgeSeenTodayProvider.notifier).markSeen();
        }
        if (next == _kAnalyticsTabIndex) {
          ref
              .read(unlockBadgesProvider.notifier)
              .markSeen(UnlockFeature.analytics);
        }
        // 設定画面など、タップ以外の経路でホームへ戻った場合も引き直す。
        // (タップ経路は _onItemTapped 側で数えており、そちらは先に
        //  _selectedIndex を更新するのでこの分岐に入らない = 二重に数えない)
        if (next == 0) {
          ref.read(homeVisitCounterProvider.notifier).state++;
        }
      }
    });

    final watchedAdToday = ref.watch(adBadgeProvider);
    // Premium（Pro含む）加入者には赤バッジ非表示。
    // その日すでに設定タブを開いていれば、もう出さない
    final navBadgeSeen = ref.watch(navAdBadgeSeenTodayProvider);
    final showAdBadge = watchedAdToday < 3 && !_isPremium && !navBadgeSeen;
    final unlockNew = ref.watch(unlockBadgesProvider);
    // 分析タブの中に解放された機能がある間は点を出す (Premium の分析は金、
    // Pro の月次レポートはティール)
    final analyticsDotTier = unlockNew.contains(UnlockFeature.analytics)
        ? UnlockTier.premium
        : unlockNew.contains(UnlockFeature.monthlyReport)
            ? UnlockTier.pro
            : null;
    final colorScheme = Theme.of(context).colorScheme;

    // ダウンロード進捗: リストアイコンをインジケータに差し替え。
    // 重要: downloadQueueProvider は進捗更新で毎チャンク発火するため、
    // MainPage 全体で watch すると Scaffold/FAB が高頻度で再ビルドされ FAB が点滅する。
    // 専用 ConsumerWidget に閉じ込めて再ビルドをアイコン内だけに絞る。
    const Widget listNavIcon = _ListNavIcon();

    // 検索タブ: アプリ内検索のみ
    final Widget searchTab = SearchPage(
      key: _SearchPageKey,
      mode: SearchPageMode.appOnly,
    );
    // ブラウザタブ: 初期表示はホームタブ (URL 未入力の SearchResultPage)。
    // ネスト Navigator は互換のため残置。
    final Widget browserTab = Navigator(
      key: _browserNavKey,
      onGenerateRoute: (settings) => MaterialPageRoute(
        settings: settings,
        builder: (_) => const SearchResultPage(initialUrl: '', title: ''),
      ),
    );

    final List<Widget> _pages = [
      ListPage(key: _listPageKey),
      searchTab,
      browserTab,
      AnalyticsPage(key: _AnalyticsPageKey),
      const SettingsPage(),
    ];

    // ブラウザタブアクティブ時は URL バーと同じグレー系にして
    // Web ページとの境目をはっきりさせる
    final navBackground = _selectedIndex == 2
        ? (colorScheme.brightness == Brightness.dark
            ? const Color(0xFF2C2C2C)
            : Colors.grey.shade200)
        : colorScheme.secondary;

    return Scaffold(
      backgroundColor: Color(0xFF121212),
      body: IndexedStack(index: _selectedIndex, children: _pages),

      // 左右の安全領域だけはナビの色で塗りつぶす。
      //
      // 以前は SafeArea が左右のインセットを透明な余白として空けていたため、
      // 横向きでステータス表示が端に来る端末 (iPhone Duo の展開時、ノッチ付き
      // iPhone の横持ち) では、ナビの横から Scaffold の黒背景が見えていた。
      // 項目は従来どおり安全領域の内側に収める。
      // 下側 (ホームインジケーター) の扱いは変えない。
      // 左右インセットが 0 の端末では描画は以前と完全に同じになる。
      //
      // 影はこの外側の Material から出す (ナビ本体は elevation: 0)。
      // ナビ本体に影を残すと、左右に足した下地の上へナビの側面の影が落ちる。
      // elevation 8.0 は BottomNavigationBar の既定値と同じなので、
      // 左右インセットが 0 の端末では影の出方も以前と変わらない。
      bottomNavigationBar: SafeArea(
        left: false,
        right: false,
        child: Material(
          elevation: 8.0,
          color: navBackground,
          child: Padding(
            padding: EdgeInsets.only(
              left: MediaQuery.paddingOf(context).left,
              right: MediaQuery.paddingOf(context).right,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min, // 重要: 最小限の高さに抑える
              children: [
                BottomNavigationBar(
                  // 影は外側の Material が出す
                  elevation: 0,
                  backgroundColor: navBackground,
                  type: BottomNavigationBarType.fixed,
                  items: [
                    BottomNavigationBarItem(
                      icon: listNavIcon,
                      label: L10n.of(context)!.main_page_lists,
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.search),
                      label: L10n.of(context)!.main_page_search,
                    ),
                    BottomNavigationBarItem(
                      icon: const Icon(Icons.public),
                      label: L10n.of(context)!.main_page_browser,
                    ),
                    BottomNavigationBarItem(
                      // 購入で解放された分析機能を、初回だけ金色の点で知らせる
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(MyFlutterApp.graph),
                          if (analyticsDotTier != null)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: UnlockDot(tier: analyticsDotTier),
                            ),
                        ],
                      ),
                      label: L10n.of(context)!.main_page_analytics,
                    ),
                    BottomNavigationBarItem(
                      icon: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(Icons.settings),
                          if (showAdBadge)
                            Positioned(
                              right: -2,
                              top: -2,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                      label: L10n.of(context)!.main_page_settings,
                    ),
                  ],
                  currentIndex: _selectedIndex,
                  //unselectedItemColor: colorScheme.onPrimary,
                  unselectedItemColor:
                      colorScheme.brightness == Brightness.dark
                          ? Colors.white
                          : Colors.grey[800],
                  selectedItemColor: colorScheme.primary,
                  onTap: _onItemTapped,
                ),
                // ← プレミアムじゃなければ広告を表示
                //if (!_isPremium) const MyAdWidget(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //サブスクリプション購入状態を確認
  Future<void> _checkSubscriptionStatus() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      final isPremium =
          customerInfo.entitlements.all["Premium Plan"]?.isActive ?? false;
      final isPro =
          customerInfo.entitlements.all["Pro Plan"]?.isActive ?? false;
      setState(() {
        // Premium または Pro のどちらでも「有料 = 広告非表示」扱い
        _isPremium = isPremium || isPro;
      });
      // 解放された機能の NEW 表示を判定する (既存加入者の判定もここで行う)
      ref
          .read(unlockBadgesProvider.notifier)
          .syncPaid(isPremium: isPremium, isPro: isPro);

      // Premium 限定（gold）解除時、または Pro 限定（teal）解除時のみ既定に戻す
      // その他のカラーは無料でも変更可能なので保持
      // Pro プランは Premium の全機能を含むので Premium 限定カラーはリセットしない
      final currentColor = ref.read(themeColorProvider);
      if (isPremiumOnlyThemeColor(currentColor) && !isPremium && !isPro) {
        await ref
            .read(themeColorProvider.notifier)
            .setColor(ThemeColorType.orange);
      } else if (isProOnlyThemeColor(currentColor) && !isPro) {
        await ref
            .read(themeColorProvider.notifier)
            .setColor(ThemeColorType.orange);
      }

    } catch (e) {
      debugPrint("Error fetching subscription status: $e");
    }
  }

  //バージョンチェック
  Future<void> checkAppVersion(BuildContext context) async {
    try {
      final response = await http.get(
        Uri.parse('https://walkinggoblins-site.web.app/version.json'),
      );

      print(response.statusCode);
      print(response.headers);
      print(response.bodyBytes.length);
      print(response.bodyBytes.take(20).toList());

      if (response.statusCode != 200) return;

      final decodedBody = utf8.decode(response.bodyBytes);
      final data = jsonDecode(decodedBody);

      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = Version.parse(packageInfo.version);

      final latestVersion = Version.parse(data["latest_version"]);
      final minRequiredVersion = Version.parse(data["min_required_version"]);

      if (!mounted) return;

      // 🔹 強制アップデートは毎回チェック
      if (currentVersion < minRequiredVersion) {
        _showUpdateDialog(context, data, force: true);
        return;
      }

      // 🔹 任意アップデート
      if (currentVersion < latestVersion) {
        final prefs = await SharedPreferences.getInstance();
        final shownVersion = prefs.getString(_shownVersionKey);

        // すでに表示済みなら出さない
        if (shownVersion == latestVersion.toString()) {
          return;
        }

        _showUpdateDialog(context, data, force: false);

        // 表示済みとして保存
        await prefs.setString(_shownVersionKey, latestVersion.toString());
      }
    } catch (e) {
      debugPrint("Version check failed: $e");
    }
  }

  /// version.json のお知らせ文を端末の言語で選ぶ。
  ///
  /// `messages` は言語ごとの文言 (キーは ARB と同じ: ja / en / zh-Hans など)。
  /// 行頭の [ios] / [android] で端末ごとに出し分ける ([_filterPlatformLines])。
  /// 該当言語が無ければ英語、それも無ければ従来の `message` を使う
  /// (`message` は messages に対応していない古いアプリ向けにも残している)。
  String _localizedUpdateMessage(
    BuildContext context,
    Map<String, dynamic> data,
  ) {
    final fallback = data["message"]?.toString() ?? '';
    final messages = data["messages"];
    if (messages is! Map) return fallback;
    final locale = Localizations.localeOf(context);
    final candidates = [
      if (locale.scriptCode != null)
        '${locale.languageCode}-${locale.scriptCode}',
      locale.languageCode,
      'en',
    ];
    for (final key in candidates) {
      final text = messages[key];
      if (text is String && text.trim().isNotEmpty) {
        return _filterPlatformLines(text);
      }
    }
    return fallback;
  }

  /// 先頭に [ios] / [android] が付いた行は、その端末のときだけ残す (印は外す)。
  /// 片方の端末だけの改修を、もう一方の利用者に見せないため。
  String _filterPlatformLines(String text) {
    final mine = Platform.isIOS ? '[ios]' : '[android]';
    final other = Platform.isIOS ? '[android]' : '[ios]';
    return text
        .split('\n')
        .where((line) => !line.startsWith(other))
        .map((line) =>
            line.startsWith(mine) ? line.substring(mine.length) : line)
        .join('\n');
  }

  //アップデートダイアログ
  void _showUpdateDialog(
    BuildContext context,
    Map<String, dynamic> data, {
    required bool force,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    showDialog(
      context: context,
      barrierDismissible: !force,
      builder:
          (_) => AlertDialog(
            title: Text(L10n.of(context)!.main_page_update_info),
            // 改修内容を載せると長くなるためスクロール可能にする
            content: SingleChildScrollView(
              child: Text(_localizedUpdateMessage(context, data)),
            ),
            actions: [
              if (!force)
                TextButton(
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
                  onPressed: () => Navigator.pop(context),
                  child: Text(L10n.of(context)!.main_page_update_later),
                ),
              TextButton(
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
                onPressed: () {
                  final url =
                      Platform.isIOS ? data["ios_url"] : data["android_url"];

                  launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  );
                },
                child: Text(L10n.of(context)!.main_page_update_now),
              ),
            ],
          ),
    );
  }
}

Future<({String? title, String? image})> _fetchPageMeta(String url) async {
  try {
    final response = await http
        .get(
          Uri.parse(url),
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 Chrome/120.0 Mobile Safari/537.36',
          },
        )
        .timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) return (title: null, image: null);

    final html = utf8.decode(response.bodyBytes, allowMalformed: true);

    // og:title (attribute order variants)
    String? title;
    for (final pattern in [
      RegExp(
        r'''<meta[^>]+property=["']og:title["'][^>]+content=["']([^"'<>]+)["']''',
        caseSensitive: false,
      ),
      RegExp(
        r'''<meta[^>]+content=["']([^"'<>]+)["'][^>]+property=["']og:title["']''',
        caseSensitive: false,
      ),
    ]) {
      final m = pattern.firstMatch(html);
      if (m != null) {
        final t = _decodeHtmlEntities(m.group(1) ?? '');
        if (t.isNotEmpty) { title = t; break; }
      }
    }
    if (title == null) {
      final m = RegExp(
        r'<title[^>]*>([^<]+)</title>',
        caseSensitive: false,
      ).firstMatch(html);
      if (m != null) {
        final t = _decodeHtmlEntities(m.group(1)?.trim() ?? '');
        if (t.isNotEmpty) title = t;
      }
    }

    // og:image (attribute order variants)
    String? image;
    for (final pattern in [
      RegExp(
        r'''<meta[^>]+property=["']og:image["'][^>]+content=["']([^"'<>]+)["']''',
        caseSensitive: false,
      ),
      RegExp(
        r'''<meta[^>]+content=["']([^"'<>]+)["'][^>]+property=["']og:image["']''',
        caseSensitive: false,
      ),
    ]) {
      final m = pattern.firstMatch(html);
      if (m != null) {
        final img = m.group(1)?.trim() ?? '';
        if (img.isNotEmpty) { image = img; break; }
      }
    }

    return (title: title, image: image);
  } catch (_) {
    return (title: null, image: null);
  }
}

String _decodeHtmlEntities(String s) => s
    .replaceAll('&amp;', '&')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&nbsp;', ' ');

/// ボトムナビの「リスト」アイコン。
/// タスクが 0 の間は通常のフォルダアイコン、DL 中はダウンロード矢印 + 円形プログレス。
/// 独立した ConsumerWidget にすることで、DL 進捗の高頻度更新による
/// MainPage 全体の再ビルドを防止 (FAB の点滅対策)。
class _ListNavIcon extends ConsumerWidget {
  const _ListNavIcon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(downloadQueueProvider);
    final active = tasks
        .where((t) =>
            t.status == DownloadStatus.downloading ||
            t.status == DownloadStatus.queued)
        .toList();
    // 保存後のサムネ取得中も、進行中の作業として同じ表示にする
    final thumbPending = ref.watch(thumbnailQueueProvider).isNotEmpty;
    if (active.isEmpty && !thumbPending) return const Icon(Icons.folder);
    final overall = active.isEmpty
        ? 0.0
        : active.fold<double>(0.0, (a, t) => a + t.progress) / active.length;
    final color = Theme.of(context).colorScheme.primary;
    return SizedBox(
      width: 26,
      height: 26,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CircularProgressIndicator(
              value: overall > 0 ? overall : null,
              strokeWidth: 2.4,
              color: color,
              backgroundColor: color.withValues(alpha: 0.18),
            ),
          ),
          Icon(
            active.isEmpty ? Icons.image_outlined : Icons.arrow_downward,
            size: 14,
            color: color,
          ),
        ],
      ),
    );
  }
}
