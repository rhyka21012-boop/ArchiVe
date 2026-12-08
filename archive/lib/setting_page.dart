import 'home_tab_index_provider.dart';
import 'list_tab_index_provider.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme_provider.dart';
import 'subscription_prompt_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'auth_service.dart';
import 'login_page.dart';
import 'purchase_page.dart';
import 'offline_video_path.dart';
import 'sync_service.dart';
import 'thumbnail_setting_provider.dart';
import 'premium_detail.dart';
import 'pro_detail.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import 'dev_stats_page.dart';
import 'package:in_app_review/in_app_review.dart';
//import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ad_badge_provider.dart';
import 'l10n/app_localizations.dart';
import 'unlock_badges.dart';
import 'community_tags_service.dart';
import 'chara.dart';
import 'download_queue_provider.dart';
import 'rating_label_provider.dart';
import 'display_names_page.dart';
import 'tutorial_page.dart';
import 'feedback_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  SettingsPageState createState() => SettingsPageState();
}

class SettingsPageState extends ConsumerState<SettingsPage> {
  bool _notificationsEnabled = true;

  /// 「みんなのタグ」への協力 (作品タグの匿名共有)。未回答はオフ扱い
  bool _communityTags = false;

  bool _isPremium = false;
  bool _isPro = false;
  PackageType? _activePackageType;

  String _appVersion = '';
  User? _currentUser;

  int currentCount = 0; // 現在の保存数
  int baseLimit = 100; // 基本上限

  static const bool isTestMode = false; //テストモード切り替え

  String get rewardedAdUnitId {
    if (isTestMode) {
      return 'ca-app-pub-3940256099942544/1712485313';
    }

    if (Platform.isAndroid) {
      return 'ca-app-pub-8268997781284735/8948638186';
    } else {
      return 'ca-app-pub-8268997781284735/5356923320';
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadExtraSaveLimit();
    _loadRewardedAd();
    _countSavedItems();
    ref.read(themeModeProvider.notifier).loadTheme();
    _checkSubscriptionStatus();
    _loadAppVersion();

    // 認証状態の監視
    _currentUser = AuthService.currentUser;
    AuthService.authStateChanges.listen((user) {
      if (mounted) {
        setState(() => _currentUser = user);
        if (user != null) _maybePromptMigration();
      }
    });
  }

  /// バックアップ・復元を使ったら、解放された機能の NEW を消す
  void _markCloudBackupSeen() {
    ref.read(unlockBadgesProvider.notifier).markSeen(UnlockFeature.cloudBackup);
  }

  Future<void> _confirmBackup() async {
    // Pro 未加入なら「プラン紹介 → 購入画面」の 2 段導線
    if (!_isPro) {
      final bought = await promptAndOpenPurchase(
        context: context,
        tier: SubscriptionTier.pro,
        featureLabel:
            L10n.of(context)!.purchase_feature_cloud_backup,
        imageAsset: 'assets/subscription/cloud_backup.png',
        icon: Icons.cloud_upload,
      );
      if (!bought) return;
    }
    if (!mounted) return;
    _markCloudBackupSeen();
    final ok = await _showConfirmDialog(
      title: 'クラウドにバックアップ',
      content: '現在のクラウドのデータは上書きされます。続行しますか？',
    );
    if (ok != true || !mounted) return;
    await _runWithProgress(
      label: 'バックアップ中...',
      action: () async {
        final r = await SyncService.uploadAll();
        return 'バックアップ完了\n'
            'アイテム: ${r['items']}件 / リスト: ${r['lists']}件 / '
            'ランキング: ${r['rankings']}件 / 設定: ${r['preferences']}件';
      },
    );
  }

  Future<void> _confirmRestore() async {
    if (!_isPro) {
      final bought = await promptAndOpenPurchase(
        context: context,
        tier: SubscriptionTier.pro,
        featureLabel:
            L10n.of(context)!.purchase_feature_cloud_restore,
        imageAsset: 'assets/subscription/cloud_backup.png',
        icon: Icons.cloud_download,
      );
      if (!bought) return;
    }
    if (!mounted) return;
    _markCloudBackupSeen();
    final ok = await _showConfirmDialog(
      title: 'バックアップから復元',
      content: '作品・リスト・ランキング・評価名/タグ名・保存枠が'
          '上書きされます。続行しますか？',
    );
    if (ok != true || !mounted) return;
    await _runWithProgress(
      label: '復元中...',
      action: () async {
        final r = await SyncService.downloadAll();
        // 評価名・タグ名は provider がメモリに持っているため、
        // prefs を書き換えただけでは画面に反映されない。
        await ref.read(ratingLabelsProvider.notifier).load();
        await ref.read(tagLabelsProvider.notifier).load();
        return '復元完了\n'
            'アイテム: ${r['items']}件 / リスト: ${r['lists']}件 / '
            'ランキング: ${r['rankings']}件 / 設定: ${r['preferences']}件';
      },
    );
    if (mounted) _countSavedItems();
    if (mounted) await _offerOfflineRedownload();
  }

  /// 復元後、オフライン動画の再ダウンロードを促す。
  ///
  /// 無言で始めない。件数によっては数GBの通信になるため、
  /// 従量制回線で意図せず走ると取り返しがつかない。
  Future<void> _offerOfflineRedownload() async {
    final pending = await SyncService.pendingOfflineRestores();
    if (!mounted || pending.isEmpty) return;

    final ok = await _showConfirmDialog(
      title: 'オフライン動画の再ダウンロード',
      content: 'ダウンロード済みだった ${pending.length} 件を'
          '再ダウンロードしますか？\n'
          '(通信量にご注意ください)',
    );
    if (ok != true || !mounted) return;

    final queue = ref.read(downloadQueueProvider.notifier);
    final prefs = await SharedPreferences.getInstance();
    // 作品ごとの画質が無い場合 (画質を記録する前に保存した分) は、
    // 直近に選んだ画質を使う。それも無ければ解決側の最良を使う。
    final fallbackHeight = prefs.getInt('last_offline_height');
    for (final item in pending) {
      final url = (item['url'] as String?)?.trim() ?? '';
      if (url.isEmpty) continue;
      final title = item['title']?.toString() ?? url;
      await queue.start(
        url: url,
        title: title.isEmpty ? url : title,
        itemUrl: url,
        preferredHeight:
            (item['offlineHeight'] as num?)?.toInt() ?? fallbackHeight,
        audioOnly: item['isAudioOnly'] == true,
        // 件数ぶん広告カウントを進めない (操作は「復元」の 1 回)
        suppressStartAd: true,
      );
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${pending.length} 件をダウンロードキューに追加しました')),
    );
  }

  Future<bool?> _showConfirmDialog({
    required String title,
    required String content,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            style: ButtonStyle(
              elevation: WidgetStateProperty.all(0),
              backgroundColor: WidgetStateProperty.all(Colors.grey[300]),
              foregroundColor: WidgetStateProperty.all(Colors.black),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(L10n.of(ctx)!.ok),
          ),
        ],
      ),
    );
  }

  Future<void> _runWithProgress({
    required String label,
    required Future<String> Function() action,
  }) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(label), duration: const Duration(seconds: 30)),
    );
    try {
      final msg = await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), duration: const Duration(seconds: 5)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('エラー: $e'),
          duration: const Duration(seconds: 8),
        ),
      );
    }
  }

  Future<void> _openPlansPage() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const PurchasePage(),
      ),
    );
    if (mounted) _checkSubscriptionStatus();
  }

  Future<void> _openLoginPage() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const LoginPage(),
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final colorScheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L10n.of(ctx)!.logout_confirm),
        actions: [
          TextButton(
            style: ButtonStyle(
              elevation: WidgetStateProperty.all(0),
              backgroundColor: WidgetStateProperty.all(Colors.grey[300]),
              foregroundColor: WidgetStateProperty.all(Colors.black),
              shape: WidgetStateProperty.all(
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
                RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(L10n.of(ctx)!.ok),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await AuthService.signOut();
    }
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (mounted) {
        setState(() {
          _appVersion = 'v${info.version}';
        });
      }
    } catch (e) {
      debugPrint('PackageInfo error: $e');
    }
  }

  Future<void> _checkSubscriptionStatus() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      final allEntitlements = customerInfo.entitlements.all.keys.toList();
      debugPrint('All entitlements: $allEntitlements');
      for (final key in allEntitlements) {
        final e = customerInfo.entitlements.all[key];
        debugPrint('  $key: active=${e?.isActive}, product=${e?.productIdentifier}');
      }
      final premiumEntitlement =
          customerInfo.entitlements.all['Premium Plan'];
      final proEntitlement = customerInfo.entitlements.all['Pro Plan'];
      final isPremium = premiumEntitlement?.isActive ?? false;
      final isPro = proEntitlement?.isActive ?? false;
      debugPrint('isPremium=$isPremium, isPro=$isPro');

      // 種別判定（アクティブな entitlement のパッケージから取得）
      PackageType? activeType;
      final activeEntitlement = isPro ? proEntitlement : premiumEntitlement;
      if (activeEntitlement != null && activeEntitlement.isActive) {
        final offerings = await Purchases.getOfferings();
        for (final offering in offerings.all.values) {
          for (final pkg in offering.availablePackages) {
            if (pkg.storeProduct.identifier ==
                activeEntitlement.productIdentifier) {
              activeType = pkg.packageType;
              break;
            }
          }
          if (activeType != null) break;
        }
      }

      if (mounted) {
        setState(() {
          // Pro プランは Premium の全機能を含むので、_isPremium は
          // Premium/Pro どちらの entitlement でも true として扱う
          _isPremium = isPremium || isPro;
          _isPro = isPro;
          _activePackageType = activeType;
        });
      }
      // Pro加入＆サインイン済みなら初回マイグレーションを促す
      _maybePromptMigration();
    } catch (e) {
      debugPrint('Subscription check error: $e');
    }
  }

  /// Pro加入後に1度だけ「クラウドへバックアップしませんか？」を表示
  Future<void> _maybePromptMigration() async {
    if (!_isPro || _currentUser == null) return;
    final uid = _currentUser!.uid;
    final prefs = await SharedPreferences.getInstance();
    final key = 'pro_migration_shown_$uid';
    if (prefs.getBool(key) ?? false) return;
    // フラグを先に立てて二重起動防止
    await prefs.setBool(key, true);

    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final confirmed = await _showConfirmDialog(
        title: 'クラウドにバックアップ',
        content:
            'Pro機能のご利用ありがとうございます。\n現在のデータをクラウドにバックアップしますか？\n\n（後から設定画面でいつでも実行できます）',
      );
      if (confirmed != true || !mounted) return;
      await _runWithProgress(
        label: 'バックアップ中...',
        action: () async {
          final r = await SyncService.uploadAll();
          return 'バックアップ完了\n'
              'アイテム: ${r['items']}件 / リスト: ${r['lists']}件 / '
              'ランキング: ${r['rankings']}件 / 設定: ${r['preferences']}件';
        },
      );
    });
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
    });
    final consent = await CommunityTagsService.consent();
    if (mounted) setState(() => _communityTags = consent ?? false);
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', _notificationsEnabled);
  }

  @override
  void dispose() {
    _saveSettings();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final watchedAdsToday = ref.watch(adBadgeProvider);
    final unlockNew = ref.watch(unlockBadgesProvider);
    final goldThemeNew =
        _isPremium && unlockNew.contains(UnlockFeature.goldTheme);
    final tealThemeNew = _isPro && unlockNew.contains(UnlockFeature.tealTheme);
    // Premium/Pro 加入者には赤バッジ非表示
    final showAdBadge =
        watchedAdsToday < kDailyAdWatchLimit && !_isPremium && !_isPro;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final pageBg = isDark ? colorScheme.surface : kHomeSurfaceLight;
    final themeMode = ref.watch(themeModeProvider);
    final isDarkMode = themeMode == ThemeMode.dark;
    // 設定 UI では「ユーザーが選んだ値」= saved を表示 (random 選択時は "random" のまま)
    final selectedColor = ref.watch(themeColorSavedProvider);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: pageBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          L10n.of(context)!.settings,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            child: Material(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () async {
                  await _restartTutorial(context);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    L10n.of(context)!.tutorial,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          /// チュートリアル表示テストボタン
          /*
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => IntroScreen(
                          onFinished: () {
                            Navigator.pop(context);
                          },
                        ),
                  ),
                );
              },
              child: const Text("チュートリアル表示"),
            ),
          ),
*/
          const SizedBox(height: 16),
          //サブスクリプションステータスカード
          _buildSubscriptionStatusCard(context, colorScheme),
          //サブスクリプション管理ボタン（加入者のみ表示）
          if (_isPremium || _isPro) _buildManageSubscriptionTile(context),
          //作品保存数の状態カード (白 + 影 + プログレスバー)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: _whiteCard(
              isDark: isDark,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.of(context)!.settings_page_save_status,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    // 保存数 + プログレスバー (オフライン分を色分けした 2 セグメント)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          L10n.of(context)!.settings_page_save_count,
                          style: TextStyle(
                            fontSize: 13,
                            color: colorScheme.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                        Text(
                          maxSaveLimit == 999999
                              ? '$currentCount (${L10n.of(context)!.setting_page_unlimited})'
                              : '$currentCount / $maxSaveLimit',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildSegmentedSaveBar(colorScheme),
                    const SizedBox(height: 6),
                    // バー凡例: オフライン vs 全体
                    Row(
                      children: [
                        _legendDot(Colors.green.shade600),
                        const SizedBox(width: 4),
                        Text(
                          '${L10n.of(context)!.settings_page_offline_videos} ($_offlineCount)',
                          style: TextStyle(
                            fontSize: 11,
                            color:
                                colorScheme.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _legendDot(colorScheme.primary),
                        const SizedBox(width: 4),
                        Text(
                          '${L10n.of(context)!.settings_page_save_count} (${(currentCount - _offlineCount).clamp(0, currentCount)})',
                          style: TextStyle(
                            fontSize: 11,
                            color:
                                colorScheme.onSurface.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // オフライン動画: 総容量のみ (件数はバー凡例に移動)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.download_done,
                              size: 14,
                              color: colorScheme.onSurface
                                  .withValues(alpha: 0.55),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              L10n.of(context)!
                                  .settings_page_offline_total_size,
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          _formatBytes(_offlineTotalBytes),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    // Premium / Pro ユーザーには広告視聴ボタン自体を非表示
                    // (元「本日の視聴回数」独立表示は廃止し、ボタン内に集約)
                    if (!_isPremium && !_isPro) ...[
                      const SizedBox(height: 16),
                      // 広告視聴ボタン (light grey full-width pill)
                      SizedBox(
                        width: double.infinity,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Material(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: watchedAdsToday >= kDailyAdWatchLimit
                                    ? null
                                    : () async {
                                        await _showRewardedAd();
                                      },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  child: Center(
                                    child: Text(
                                      L10n.of(context)!
                                          .settings_page_watch_ad_with_count(
                                            watchedAdsToday,
                                            kDailyAdWatchLimit,
                                          ),
                                      style: TextStyle(
                                        color:
                                            watchedAdsToday >= kDailyAdWatchLimit
                                                ? colorScheme.onSurface
                                                    .withValues(alpha: 0.4)
                                                : (isDark
                                                    ? Colors.white
                                                    : Colors.black87),
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (showAdBadge)
                              Positioned(
                                top: -4,
                                right: -4,
                                child: _AdBadge(),
                              ),
                          ],
                        ),
                      ),
                    ],
                    if (!_isPremium &&
                        !_isPro &&
                        watchedAdsToday >= kDailyAdWatchLimit) ...[
                      const SizedBox(height: 8),
                      Text(
                        L10n.of(context)!.settings_page_ad_limit_reached,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          // ===== アカウント =====
          _buildSectionHeader(
            context,
            L10n.of(context)!.settings_page_section_account,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _groupCard(
              isDark: isDark,
              colorScheme: colorScheme,
              rows: [
                if (_isPro && _currentUser == null)
                  ListTile(
                    title: Text(
                      L10n.of(context)!.login_page_title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle:
                        Text(L10n.of(context)!.settings_page_not_signed_in),
                    onTap: _openLoginPage,
                  ),
                if (_isPro && _currentUser != null)
                  ListTile(
                    title: Text(
                      _currentUser!.email ?? _currentUser!.uid,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      _currentUser!.displayName ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: TextButton.icon(
                      onPressed: _confirmSignOut,
                      icon: const Icon(Icons.logout, size: 16),
                      label: Text(L10n.of(context)!.logout),
                      style: TextButton.styleFrom(
                        foregroundColor:
                            Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                _proGatedTile(
                  title: 'クラウドにバックアップ',
                  onTap: _confirmBackup,
                ),
                _proGatedTile(
                  title: 'バックアップから復元',
                  onTap: _confirmRestore,
                ),
                // 同意の変更。オンで保存済み作品のタグを送り、オフで集計から取り除く
                SwitchListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_community_tags,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    L10n.of(context)!.settings_page_community_tags_desc,
                    style: const TextStyle(fontSize: 12),
                  ),
                  value: _communityTags,
                  onChanged: (v) {
                    setState(() => _communityTags = v);
                    CommunityTagsService.setConsent(v);
                  },
                ),
              ],
            ),
          ),

          // ===== 外観 =====
          _buildSectionHeader(
            context,
            L10n.of(context)!.settings_page_section_appearance,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _groupCard(
              isDark: isDark,
              colorScheme: colorScheme,
              rows: [
                SwitchListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_dark_mode,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  value: isDarkMode,
                  onChanged: (value) {
                    ref
                        .read(themeModeProvider.notifier)
                        .updateTheme(value);
                  },
                ),
                ListTile(
                  title: Row(
                    children: [
                      Text(
                        L10n.of(context)!.settings_page_theme_color,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      // 購入で解放されたゴールドテーマを、初回だけ金色の点で知らせる
                      if (tealThemeNew || goldThemeNew) ...[
                        const SizedBox(width: 6),
                        UnlockDot(
                          tier: tealThemeNew
                              ? UnlockTier.pro
                              : UnlockTier.premium,
                        ),
                      ],
                    ],
                  ),
                  trailing: DropdownButton<ThemeColorType>(
                    value: selectedColor,
                    underline: const SizedBox.shrink(),
                    // 一覧を開けばゴールドが選べることは伝わるので、そこで NEW を消す
                    onTap: () {
                      final notifier = ref.read(unlockBadgesProvider.notifier);
                      if (goldThemeNew) {
                        notifier.markSeen(UnlockFeature.goldTheme);
                      }
                      if (tealThemeNew) {
                        notifier.markSeen(UnlockFeature.tealTheme);
                      }
                    },
                    items: ThemeColorType.values.map((type) {
                      final isProOnly = isProOnlyThemeColor(type);
                      final isPremiumOnly = isPremiumOnlyThemeColor(type);
                      final showLock = (isProOnly && !_isPro) ||
                          (isPremiumOnly && !_isPremium);
                      final lockColor = isProOnly
                          ? const Color(0xFF00897B)
                          : const Color(0xFFB8860B);
                      final swatch = themeColorSwatch(type);
                      return DropdownMenuItem(
                        value: type,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: swatch,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              themeColorLabel(context, type),
                              style: TextStyle(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (showLock) ...[
                              const SizedBox(width: 6),
                              Icon(
                                Icons.lock,
                                size: 12,
                                color: lockColor,
                              ),
                            ] else if (isPremiumOnly && goldThemeNew) ...[
                              const SizedBox(width: 6),
                              const UnlockNewBadge(),
                            ] else if (isProOnly && tealThemeNew) ...[
                              const SizedBox(width: 6),
                              const UnlockNewBadge(tier: UnlockTier.pro),
                            ],
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      if (value == null) return;
                      if (isProOnlyThemeColor(value) && !_isPro) {
                        final bought = await promptAndOpenPurchase(
                          context: context,
                          tier: SubscriptionTier.pro,
                          featureLabel:
                              L10n.of(context)!.purchase_feature_theme_teal,
                          icon: Icons.palette,
                        );
                        if (!bought) return;
                        if (!mounted) return;
                      } else if (isPremiumOnlyThemeColor(value) &&
                          !_isPremium) {
                        final bought = await promptAndOpenPurchase(
                          context: context,
                          tier: SubscriptionTier.premium,
                          featureLabel:
                              L10n.of(context)!.purchase_feature_theme_gold,
                          icon: Icons.palette,
                        );
                        if (!bought) return;
                        if (!mounted) return;
                        setState(() => _isPremium = true);
                      }
                      ref.read(themeColorProvider.notifier).setColor(value);
                    },
                  ),
                ),
                SwitchListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_thumbnail_visibility,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  value: ref.watch(showThumbnailProvider),
                  onChanged: (value) {
                    ref.read(showThumbnailProvider.notifier).set(value);
                  },
                ),
                // 評価名 (3 つ) とタグ名 (5 つ) の付け替え
                ListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_display_names,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DisplayNamesPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ===== アプリについて =====
          _buildSectionHeader(
            context,
            L10n.of(context)!.settings_page_section_about,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _groupCard(
              isDark: isDark,
              colorScheme: colorScheme,
              rows: [
                ListTile(
                  title: Text(
                    L10n.of(context)!.detail_page_review_now,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: _requestReview,
                ),
                ListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_feedback,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FeedbackPage(
                        plan: _isPro
                            ? 'pro'
                            : (_isPremium ? 'premium' : 'free'),
                      ),
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_app_version,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(_appVersion),
                ),
              ],
            ),
          ),

          // ===== 法的情報 =====
          _buildSectionHeader(
            context,
            L10n.of(context)!.settings_page_section_legal,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _groupCard(
              isDark: isDark,
              colorScheme: colorScheme,
              rows: [
                ListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_plivacy_policy,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () async {
                    const url =
                        'https://walkinggoblins-site.web.app/privacy.html';
                    final uri = Uri.parse(url);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    } else {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              L10n.of(context)!.settings_page_disable_link),
                        ),
                      );
                    }
                  },
                ),
                ListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_terms,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () async {
                    const url =
                        'https://www.apple.com/legal/internet-services/itunes/dev/stdeula/';
                    final uri = Uri.parse(url);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    } else {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              L10n.of(context)!.settings_page_disable_link),
                        ),
                      );
                    }
                  },
                ),
                ListTile(
                  title: Text(
                    L10n.of(context)!.settings_page_ip_disclaimer,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => _showIpDisclaimerDialog(context, colorScheme),
                ),
              ],
            ),
          ),

          // ===== 開発者専用 (デバッグビルドのみ表示) =====
          if (kDebugMode) ...[
            _buildSectionHeader(context, 'Developer'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _groupCard(
                isDark: isDark,
                colorScheme: colorScheme,
                rows: [
                  ListTile(
                    title: const Text(
                      '開発者統計 (user_activity)',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text(
                      '保存数 / 起動数 / AI 利用回数などをサーバから取得',
                    ),
                    trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const DevStatsPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          // 最下部のマスコット。
          // 主張させたくないので小さめ + 半透明にし、
          // 設定を読み終えたあとの余白にだけ現れるようにする。
          const SizedBox(height: 28),
          Opacity(
            opacity: 0.5,
            child: Center(
              child: CharaImage(chara: Chara.normal, size: 84),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// 知的財産権免責事項ダイアログ
  Future<void> _showIpDisclaimerDialog(
      BuildContext context, ColorScheme colorScheme) {
    return showDialog(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: colorScheme.secondary,
        title: Text(
          L10n.of(context)!.settings_page_ip_disclaimer,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Text(
            L10n.of(context)!.settings_page_ip_disclaimer_body,
            style: const TextStyle(fontSize: 12, height: 1.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx),
            child: Text(L10n.of(context)!.ok),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String label) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface.withValues(alpha: 0.55),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // 白背景 + 影の丸角カード (グループ化用)
  Widget _whiteCard({required Widget child, required bool isDark}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: child,
    );
  }

  // 複数行を Divider 区切りで内包するグループカード
  /// Pro 限定機能用の ListTile
  /// 非 Pro ユーザーには「南京錠」+ Pro プランカラー (teal) で示す
  Widget _proGatedTile({
    required String title,
    required VoidCallback onTap,
  }) {
    const proColor = Color(0xFF00897B);
    final locked = !_isPro;
    final textColor = locked ? proColor : null;
    return ListTile(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
          if (locked) ...[
            const SizedBox(width: 6),
            const Icon(Icons.lock, size: 14, color: proColor),
          ] else if (ref
              .watch(unlockBadgesProvider)
              .contains(UnlockFeature.cloudBackup)) ...[
            // Pro 購入で解放された直後は、鍵の位置に NEW を出す
            const SizedBox(width: 6),
            const UnlockNewBadge(tier: UnlockTier.pro),
          ],
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _groupCard({
    required List<Widget> rows,
    required bool isDark,
    required ColorScheme colorScheme,
  }) {
    final dividerColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.grey.shade200;
    return _whiteCard(
      isDark: isDark,
      child: Column(
        children: [
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Divider(height: 1, color: dividerColor),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }

  String _planDisplayLabel(BuildContext context) {
    final l = L10n.of(context)!;
    final base = _isPro ? l.pro_detail_title : l.settings_page_premium;
    if (_activePackageType == PackageType.monthly) {
      return '$base（${l.settings_page_period_monthly}）';
    }
    if (_activePackageType == PackageType.annual) {
      return '$base（${l.settings_page_period_annual}）';
    }
    return base;
  }

  Widget _buildGradientPlanCard({
    required BuildContext context,
    required IconData icon,
    required LinearGradient gradient,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: gradient,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _openPlansPage,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L10n.of(context)!.settings_page_current_plan,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.white.withValues(alpha: 0.85),
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _planDisplayLabel(context),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildManageSubscriptionTile(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: _openManageSubscription,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  Icons.settings_outlined,
                  size: 16,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    L10n.of(context)!.settings_page_manage_subscription,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface.withValues(alpha: 0.75),
                    ),
                  ),
                ),
                Icon(
                  Icons.open_in_new,
                  size: 14,
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openManageSubscription() async {
    final url = Platform.isIOS
        ? 'https://apps.apple.com/account/subscriptions'
        : 'https://play.google.com/store/account/subscriptions?package=com.walkinggoblins.archive';
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(L10n.of(context)!.settings_page_disable_link)),
      );
    }
  }

  Widget _buildSubscriptionStatusCard(
    BuildContext context,
    ColorScheme colorScheme,
  ) {
    const gold = Color(0xFFB8860B);
    const goldLight = Color(0xFFD4AF37);
    const tealDeep = Color(0xFF00695C);
    const tealLight = Color(0xFF26A69A);
    final isDark = colorScheme.brightness == Brightness.dark;

    // Pro が最上位なので先に判定
    if (_isPro) {
      return _buildGradientPlanCard(
        context: context,
        icon: Icons.diamond,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tealDeep, tealLight, tealDeep],
          stops: [0.0, 0.5, 1.0],
        ),
      );
    }

    if (_isPremium) {
      return _buildGradientPlanCard(
        context: context,
        icon: Icons.star,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gold, goldLight, gold],
          stops: [0.0, 0.5, 1.0],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: _whiteCard(
        isDark: isDark,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _openPlansPage,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: gold.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.star_border,
                        color: gold,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            L10n.of(context)!.settings_page_current_plan,
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  colorScheme.onSurface.withValues(alpha: 0.55),
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            L10n.of(context)!.settings_page_free_plan,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: gold),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  L10n.of(context)!.settings_page_premium_details_link,
                  style: TextStyle(
                    fontSize: 11,
                    color: colorScheme.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  //リワード広告のロード
  int extraSaveLimit = 0; // 広告で増えた保存枠（+5ずつ）
  RewardedAd? _rewardedAd;

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          debugPrint('RewardedAd failed: $error');
          _rewardedAd = null;
        },
      ),
    );
  }

  //広告を表示して報酬付与（+5枠）
  Future<void> _showRewardedAd() async {
    if (_rewardedAd == null) {
      _loadRewardedAd();
      return;
    }

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) async {
        final prefs = await SharedPreferences.getInstance();

        setState(() {
          extraSaveLimit += 1;
        });

        await prefs.setInt('extra_save_limit', extraSaveLimit);

        ref.read(adBadgeProvider.notifier).increment();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(L10n.of(context)!.settings_page_save_count_increased),
          ),
        );
      },
    );

    _rewardedAd = null;
    _loadRewardedAd();
  }

  Future<void> _requestReview() async {
    final inAppReview = InAppReview.instance;

    if (await inAppReview.isAvailable()) {
      await inAppReview.requestReview();
    }
  }

  //保存上限の計算
  int get maxSaveLimit {
    if (_isPremium) return 999999; // 実質無制限
    return 100 + extraSaveLimit;
  }

  //保存作品数カウント + オフライン動画の数/総容量
  Future<void> _countSavedItems() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('saved_metadata') ?? [];

    int offlineCount = 0;
    int offlineTotalBytes = 0;
    for (final s in list) {
      try {
        final map = jsonDecode(s) as Map<String, dynamic>;
        if (!OfflineVideoPaths.exists(map['localVideoPath'])) continue;
        offlineCount++;
        final size = map['localVideoSize'];
        if (size is int) offlineTotalBytes += size;
      } catch (_) {}
    }

    setState(() {
      currentCount = list.length;
      _offlineCount = offlineCount;
      _offlineTotalBytes = offlineTotalBytes;
    });
  }

  int _offlineCount = 0;
  int _offlineTotalBytes = 0;

  /// オフライン + 通常保存を色分けした 2 セグメント保存数バー
  Widget _buildSegmentedSaveBar(ColorScheme cs) {
    final unlimited = maxSaveLimit == 999999;
    // 分母 (unlimited は current 全部を 100% として扱う)
    final denom = unlimited
        ? (currentCount == 0 ? 1 : currentCount)
        : (maxSaveLimit == 0 ? 1 : maxSaveLimit);
    final offlineRatio = (_offlineCount / denom).clamp(0.0, 1.0);
    final totalRatio = (currentCount / denom).clamp(0.0, 1.0);
    // オンライン (=通常保存) 分 = 全体 - オフライン
    final onlineRatio = (totalRatio - offlineRatio).clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 6,
        color: cs.onSurface.withValues(alpha: 0.08),
        child: Row(
          children: [
            Expanded(
              flex: (offlineRatio * 1000).round(),
              child: Container(color: Colors.green.shade600),
            ),
            Expanded(
              flex: (onlineRatio * 1000).round(),
              child: Container(color: cs.primary),
            ),
            // 残りの空きスペース (flex を残す)
            Expanded(
              flex: ((1.0 - totalRatio) * 1000).round(),
              child: const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendDot(Color color) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)}KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)}MB';
    }
    return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(2)}GB';
  }

  //保存枠を再読み込み
  Future<void> _loadExtraSaveLimit() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      extraSaveLimit = prefs.getInt('extra_save_limit') ?? 0;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _countSavedItems();
  }

  //チュートリアルをリセットする
  Future<void> _restartTutorial(BuildContext context) async {
    final colorScheme = Theme.of(context).colorScheme;

    final result = await showDialog<bool>(
      context: context,
      builder:
          (_) => AlertDialog(
            backgroundColor: colorScheme.secondary,
            title: Text(L10n.of(context)!.start_tutorial_dialog),
            content: Text(L10n.of(context)!.start_tutorial_dialog_description),
            actions: [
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
                onPressed: () => Navigator.pop(context, false),
                child: Text(L10n.of(context)!.cancel),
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
                onPressed: () => Navigator.pop(context, true),
                child: Text(L10n.of(context)!.ok),
              ),
            ],
          ),
    );

    if (result != true) return;

    // 1. 永続状態
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstLaunch', true);

    // 2. チュートリアル状態
    ref.read(isTutorialModeProvider.notifier).state = true;
    ref.read(tutorialStepProvider.notifier).state = TutorialStep.createList;

    // 3. 表示タブ
    ref.read(homeTabIndexProvider.notifier).state = 0;
    ref.read(listTabIndexProvider.notifier).state = 0; // ListPage 内 Tab

    // 4. 画面戻す
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class _AdBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: const BoxDecoration(
        color: Colors.red,
        shape: BoxShape.circle,
      ),
    );
  }
}
