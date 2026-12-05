import 'dart:convert';
import 'dart:ui';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'premium_detail.dart';
import 'subscription_prompt_dialog.dart';
import 'pro_detail.dart';
import 'ai_service.dart';
import 'l10n/app_localizations.dart';
import 'unlock_badges.dart';
import 'rating_label_provider.dart';
import 'circle_app_bar_icon.dart';
import 'theme_provider.dart';

class AnalyticsPage extends ConsumerStatefulWidget {
  const AnalyticsPage({super.key});

  @override
  ConsumerState<AnalyticsPage> createState() => AnalyticsPageState();
}

class AnalyticsPageState extends ConsumerState<AnalyticsPage> {
  // ─── State ────────────────────────────────────────────────────
  Map<String, int> ratingCounts = {
    'critical': 0,
    'normal': 0,
    'maniac': 0,
    'unrated': 0,
  };
  Map<String, int> castCounts = {};
  Map<String, int> genreCounts = {};
  Map<String, int> seriesCounts = {};
  Map<String, int> labelCounts = {};
  Map<String, int> makerCounts = {};
  Map<String, int> listCounts = {};

  int totalWorks = 0;
  int totalViewCount = 0;
  List<Map<String, dynamic>> recentItems = [];

  bool _isPremium = false;
  bool _isPro = false;
  bool _isLoadingReport = false;
  String? _monthlyReport;
  bool _debugBypassPremium = false;

  // AI サマリー (直近30日) をユーザーが閉じたかどうか
  bool _monthlyReportDismissed = false;
  static const _kPrefDismissedMonth = 'monthly_report_dismissed_day';
  static const _kPrefReportMonth = 'monthly_report_cached_day';
  static const _kPrefReportText = 'monthly_report_cached_text';
  // 直近サマリーの対象期間 (日数)
  static const _kReportDays = 30;

  Map<String, int> viewingCountByRating = {
    'critical': 0,
    'normal': 0,
    'maniac': 0,
    'unrated': 0,
  };
  Map<String, String> urlToTitleMap = {};
  Map<String, String> urlToImageMap = {};
  List<MapEntry<String, int>> top5Viewings = [];

  // ─── カラー定数 ────────────────────────────────────────────────
  static const _ratingColors = <String, Color>{
    'critical': Color(0xFFE53935),
    'normal': Color(0xFFFFD600),
    'maniac': Color(0xFF8E24AA),
    'unrated': Color(0xFF9E9E9E),
  };

  /// リスト別/タグ系ランキングで使うグラデーション色。
  /// プライマリカラーを基準に、rank が下がるほど明るく (薄く) する。
  Color _topColor(int index) {
    final primary = Theme.of(context).colorScheme.primary;
    final hsl = HSLColor.fromColor(primary);
    // index 0 が最濃、以降 段階的に明るく (0.08 ずつ加算)
    final add = (index * 0.08).clamp(0.0, 0.4);
    final l = (hsl.lightness + add).clamp(0.0, 0.85);
    return hsl.withLightness(l).toColor();
  }

  // ─── Init ─────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadAll();
    // dismiss/キャッシュ状態を先に読み、その後サブスク判定 → 自動生成へ
    _initAsyncFlow();
  }

  Future<void> _initAsyncFlow() async {
    await _loadDismissedState();
    if (!mounted) return;
    await _checkSubscriptionStatus();
    if (!mounted) return;
    _maybeAutoGenerateReport();
  }

  /// Pro 加入 & 未 dismiss & 未生成 の場合のみ AI サマリーを自動生成する。
  /// Cloud Function 側で 24h キャッシュ済みなら再呼び出しコストは無視できる。
  void _maybeAutoGenerateReport() {
    if (!_isPro) return;
    if (_monthlyReportDismissed) return;
    if (_isLoadingReport) return;
    if (_monthlyReport != null && _monthlyReport!.isNotEmpty) return;
    _generateMonthlyReport();
  }

  /// レポート対象期間のキー: 「recent_30_yyyy-mm-dd」形式 (Cloud Function と合わせる)
  String _reportMonthKey() {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return 'recent_${_kReportDays}_$today';
  }

  Future<void> _loadDismissedState() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_kPrefDismissedMonth);
    if (saved == _reportMonthKey()) {
      setState(() => _monthlyReportDismissed = true);
    }

    // 対象月（前月）のキャッシュ済みレポートがあれば復元
    final cachedMonth = prefs.getString(_kPrefReportMonth);
    final cachedText = prefs.getString(_kPrefReportText);
    if (cachedMonth == _reportMonthKey() &&
        cachedText != null &&
        cachedText.isNotEmpty) {
      if (mounted) setState(() => _monthlyReport = cachedText);
    } else if (cachedMonth != null && cachedMonth != _reportMonthKey()) {
      // 対象月が変わったらローカルキャッシュを破棄
      await prefs.remove(_kPrefReportMonth);
      await prefs.remove(_kPrefReportText);
    }
  }

  Future<void> _dismissMonthlyReport() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefDismissedMonth, _reportMonthKey());
    if (mounted) setState(() => _monthlyReportDismissed = true);
  }

  void _loadAll() {
    _loadSharedPrefStats();
    _loadViewingCountByRating();
    _loadTop5ViewingStats();
  }

  Future<void> _checkSubscriptionStatus() async {
    try {
      final customerInfo = await Purchases.getCustomerInfo();
      final isPremium =
          customerInfo.entitlements.all["Premium Plan"]?.isActive ?? false;
      final isPro =
          customerInfo.entitlements.all["Pro Plan"]?.isActive ?? false;
      setState(() {
        // Pro は Premium の全機能を含む
        _isPremium = isPremium || isPro;
        _isPro = isPro;
      });
    } catch (e) {
      debugPrint("Error fetching subscription status: $e");
    }
  }

  /// Pro 未加入向けのコンパクトプレビューカード
  Widget _buildMonthlyReportLockedCard() {
    final l = L10n.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    const tealDeep = Color(0xFF00695C);
    const tealMid = Color(0xFF00897B);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _generateMonthlyReport(),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF1A1A1A)
                : tealDeep.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: tealMid.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.auto_awesome, size: 18, color: tealMid),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l.analytics_monthly_report_title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: tealMid.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock, size: 10, color: tealMid),
                              const SizedBox(width: 3),
                              Text(
                                l.pro_locked_badge,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: tealMid,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l.analytics_monthly_report_subtitle(_kReportDays),
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMonthlyReportCard() {
    // Pro 未加入はコンパクトプレビューカードでトーンダウン
    if (!_isPro) return _buildMonthlyReportLockedCard();

    final l = L10n.of(context)!;
    const tealDeep = Color(0xFF00695C);
    const tealLight = Color(0xFF26A69A);
    const gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [tealDeep, tealLight, tealDeep],
      stops: [0.0, 0.5, 1.0],
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: tealLight.withValues(alpha: 0.3),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
Row(
                      children: [
                        Flexible(
                          child: Text(
                      l.analytics_monthly_report_title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                        ),
                        // 購入で解放された直後だけ NEW を出す
                        if (ref
                            .watch(unlockBadgesProvider)
                            .contains(UnlockFeature.monthlyReport)) ...[
                          const SizedBox(width: 6),
                          const UnlockNewBadge(
                            tier: UnlockTier.pro,
                            onColored: true,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      l.analytics_monthly_report_subtitle(_kReportDays),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l.close,
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(
                  minWidth: 32,
                  minHeight: 32,
                ),
                icon: const Icon(Icons.close, color: Colors.white, size: 20),
                onPressed: _dismissMonthlyReport,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_isLoadingReport)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    l.analytics_monthly_report_loading,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            )
          else if (_monthlyReport != null)
            Text(
              _monthlyReport!,
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: Colors.white,
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.analytics_monthly_report_empty,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _generateMonthlyReport(),
                    icon: const Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: tealDeep,
                    ),
                    label: Text(
                      l.analytics_monthly_report_generate,
                      style: const TextStyle(
                        color: tealDeep,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _generateMonthlyReport({bool force = false}) async {
    if (_isLoadingReport) return;
    // Pro 未加入なら「プラン紹介 → 購入」の 2 段導線
    if (!_isPro) {
      final bought = await promptAndOpenPurchase(
        context: context,
        tier: SubscriptionTier.pro,
        featureLabel:
            L10n.of(context)!.purchase_feature_ai_monthly_report,
        imageAsset: 'assets/subscription/ai_monthly_report.png',
        icon: Icons.insights,
      );
      if (!bought) return;
      if (!mounted) return;
      setState(() => _isPro = true);
    }
    ref
        .read(unlockBadgesProvider.notifier)
        .markSeen(UnlockFeature.monthlyReport);
    setState(() => _isLoadingReport = true);
    try {
      final result = await AiService.getMonthlyReport(force: force);
      if (!mounted) return;
      setState(() => _monthlyReport = result.report);

      // ローカルキャッシュに保存（次回アプリ起動時に即時復元するため）
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kPrefReportMonth, _reportMonthKey());
      await prefs.setString(_kPrefReportText, result.report);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${L10n.of(context)!.analytics_monthly_report_error}: $e',
          ),
          duration: const Duration(seconds: 6),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoadingReport = false);
    }
  }

  Future<void> _loadSharedPrefStats() async {
    ratingCounts = {'critical': 0, 'normal': 0, 'maniac': 0, 'unrated': 0};
    castCounts.clear();
    genreCounts.clear();
    seriesCounts.clear();
    labelCounts.clear();
    makerCounts.clear();
    listCounts.clear();

    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('saved_metadata') ?? [];

    final tempRecent = <Map<String, dynamic>>[];

    for (final item in savedList) {
      final map = jsonDecode(item) as Map<String, dynamic>;

      // 評価
      final rating = map['rating'];
      final validRating =
          ['critical', 'normal', 'maniac'].contains(rating)
              ? rating as String
              : 'unrated';
      ratingCounts[validRating] = (ratingCounts[validRating] ?? 0) + 1;

      // '#' 区切りフィールドを集計するヘルパー
      void countField(String? raw, Map<String, int> target) {
        if (raw == null || raw.trim().isEmpty) return;
        for (final name
            in raw.split('#').map((e) => e.trim()).where((e) => e.isNotEmpty)) {
          target[name] = (target[name] ?? 0) + 1;
        }
      }

      countField(map['cast']?.toString(), castCounts);
      countField(map['genre']?.toString(), genreCounts);
      countField(map['series']?.toString(), seriesCounts);
      countField(map['maker']?.toString(), makerCounts);
      countField(map['label']?.toString(), labelCounts);

      final listName = map['listName']?.toString().trim();
      if (listName != null && listName.isNotEmpty) {
        listCounts[listName] = (listCounts[listName] ?? 0) + 1;
      }

      tempRecent.add(map);
    }

    setState(() {
      totalWorks = savedList.length;
      recentItems = tempRecent.reversed.toList();
    });
  }

  Future<void> _loadViewingCountByRating() async {
    final prefs = await SharedPreferences.getInstance();
    final savedList = prefs.getStringList('saved_metadata') ?? [];
    final Map<String, int> tempMap = {
      'critical': 0,
      'normal': 0,
      'maniac': 0,
      'unrated': 0,
    };

    for (final item in savedList) {
      final map = jsonDecode(item) as Map<String, dynamic>;
      final url = map['url']?.toString();
      if (url == null || url.isEmpty) continue;
      final rating = (map['rating'] ?? 'unrated').toString().toLowerCase();
      final validRating =
          ['critical', 'normal', 'maniac'].contains(rating)
              ? rating
              : 'unrated';
      final count = prefs.getInt(url) ?? 0;
      tempMap[validRating] = tempMap[validRating]! + count;
    }

    setState(() => viewingCountByRating = tempMap);
  }

  Future<void> _loadTop5ViewingStats() async {
    final prefs = await SharedPreferences.getInstance();

    // 保存済みアイテムを先に取得（削除済みのURLは除外するため）
    final savedList = prefs.getStringList('saved_metadata') ?? [];
    final savedUrls = <String>{};
    urlToTitleMap.clear();
    urlToImageMap.clear();
    for (final item in savedList) {
      final map = jsonDecode(item) as Map<String, dynamic>;
      final url = map['url']?.toString();
      final title = map['title']?.toString();
      final image = map['image']?.toString();
      if (url != null) {
        savedUrls.add(url);
        if (title != null) urlToTitleMap[url] = title;
        if (image != null) urlToImageMap[url] = image;
      }
    }

    final allKeys = prefs.getKeys();
    final viewCounts = <String, int>{};
    int total = 0;
    final orphanKeys = <String>[];

    for (final key in allKeys) {
      final raw = prefs.get(key);
      if (raw is int && raw > 0 && key.startsWith('http')) {
        // 削除済みアイテムの視聴カウントはスキップ＆クリーンアップ対象に
        if (!savedUrls.contains(key)) {
          orphanKeys.add(key);
          continue;
        }
        viewCounts[key] = raw;
        total += raw;
      }
    }

    // 孤立した視聴カウントを削除（ゴミ掃除）
    for (final k in orphanKeys) {
      await prefs.remove(k);
    }

    final sorted =
        viewCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    if (!mounted) return;
    setState(() {
      top5Viewings = sorted.take(5).toList();
      totalViewCount = total;
    });
  }

  // ─── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final pageBg = isDark ? colorScheme.surface : kHomeSurfaceLight;
    // 利用者が付け替えたタグ名 (未設定なら各既定値のまま)
    final tagLabels = ref.watch(tagLabelsProvider);

    return Scaffold(
      backgroundColor: pageBg,
      appBar: AppBar(
        backgroundColor: pageBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: Text(
          L10n.of(context)!.analytics,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (kDebugMode)
            CircleAppBarIcon(
              icon: _debugBypassPremium ? Icons.lock_open : Icons.lock,
              iconColor: _debugBypassPremium ? Colors.green : null,
              tooltip: 'Debug: Premium toggle',
              onPressed: () =>
                  setState(() => _debugBypassPremium = !_debugBypassPremium),
            ),
          // 月次レポートを閉じたあとに再表示できる導線
          if (_monthlyReportDismissed)
            CircleAppBarIcon(
              icon: Icons.auto_awesome,
              tooltip: L10n.of(context)!.analytics_monthly_report_show,
              onPressed: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.remove(_kPrefDismissedMonth);
                if (!mounted) return;
                setState(() => _monthlyReportDismissed = false);
                // 再表示ボタン → 未生成なら即生成 (キャッシュがあれば瞬時)
                _maybeAutoGenerateReport();
              },
            ),
          CircleAppBarIcon(
            icon: Icons.refresh,
            onPressed: _loadAll,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            children: [
              if (!_monthlyReportDismissed) _buildMonthlyReportCard(),
              _buildKpiRow(),
              const SizedBox(height: 20),
              _buildRecentSection(),
              _buildTop5ViewSection(),
              _buildRatingSection(),
              if (listCounts.isNotEmpty) _buildListCountSection(),
              _buildTagSection(
                title: tagLabelOr(tagLabels, kTagCast,
                    L10n.of(context)!.analytics_page_cast),
                icon: Icons.person,
                data: castCounts,
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              _buildTagSection(
                title: tagLabelOr(tagLabels, kTagGenre,
                    L10n.of(context)!.analytics_page_genre),
                icon: Icons.category,
                data: genreCounts,
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              _buildTagSection(
                title: tagLabelOr(tagLabels, kTagSeries,
                    L10n.of(context)!.analytics_page_series),
                icon: Icons.movie_filter,
                data: seriesCounts,
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              _buildTagSection(
                title: tagLabelOr(tagLabels, kTagMaker,
                    L10n.of(context)!.analytics_page_maker),
                icon: Icons.business,
                data: makerCounts,
                accentColor: Theme.of(context).colorScheme.primary,
              ),
              _buildTagSection(
                title: tagLabelOr(tagLabels, kTagLabel,
                    L10n.of(context)!.analytics_page_label),
                icon: Icons.label,
                data: labelCounts,
                accentColor: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),
          if (!_isPremium && !_debugBypassPremium) ...[
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(color: Colors.black26),
            ),
            Center(child: _buildPremiumDialog()),
          ],
        ],
      ),
    );
  }

  // ─── Section wrapper (白カード + 影 + シンプルヘッダ) ─────────
  Widget _section({
    required IconData icon,
    required String title,
    required Color accentColor,
    required Widget child,
    String? subtitle,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF2C2C2C) : Colors.white;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardBg,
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  // ─── KPI Card (アイコン無しの minimal 版 - サンプル準拠) ─────
  Widget _kpiCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── KPI Row (Summary から独立させて画面直下に配置) ─────────
  Widget _buildKpiRow() {
    final ratedCount = totalWorks - (ratingCounts['unrated'] ?? 0);
    final ratingRate = totalWorks > 0
        ? '${(ratedCount / totalWorks * 100).toStringAsFixed(0)}%'
        : '-%';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Row(
        children: [
          _kpiCard(
            L10n.of(context)!.analytics_page_kpi_saved_count,
            '$totalWorks',
            Icons.video_library,
            const Color(0xFF2196F3),
          ),
          _kpiCard(
            L10n.of(context)!.analytics_page_kpi_total_view_count,
            '$totalViewCount',
            Icons.play_circle,
            const Color(0xFF4CAF50),
          ),
          _kpiCard(
            L10n.of(context)!.analytics_page_kpi_rating_rate,
            ratingRate,
            Icons.star,
            const Color(0xFFFF9800),
          ),
        ],
      ),
    );
  }

  // ─── 最近追加した作品 セクション ────────────────────────────
  Widget _buildRecentSection() {
    if (recentItems.isEmpty) return const SizedBox.shrink();
    return _section(
      icon: Icons.history,
      title: L10n.of(context)!.analytics_page_recent_additions,
      accentColor: const Color(0xFF2196F3),
      child: _buildRecentList(),
    );
  }

  // ─── Ranked progress row ────────────────────────────────────────
  Widget _rankedRow(
    int rank,
    String name,
    int count,
    int total,
    Color barColor,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final percent = total > 0 ? count / total : 0.0;
    // 順位バッジは 1〜3 位でも色分けせず、全順位で統一
    final badgeBg = colorScheme.surfaceContainerHighest;
    final badgeFg = colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(shape: BoxShape.circle, color: badgeBg),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: badgeFg,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      L10n.of(context)!.analytics_page_ranked_row_stat((percent * 100).toStringAsFixed(1), count),
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    backgroundColor: colorScheme.onSurface.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation(barColor),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Summary section ────────────────────────────────────────────
  Widget _buildSummarySection() {
    final ratedCount = totalWorks - (ratingCounts['unrated'] ?? 0);
    final ratingRate =
        totalWorks > 0
            ? '${(ratedCount / totalWorks * 100).toStringAsFixed(0)}%'
            : '-%';

    return _section(
      icon: Icons.inventory_2,
      title: L10n.of(context)!.analytics_page_summary,
      accentColor: const Color(0xFF2196F3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _kpiCard(
                L10n.of(context)!.analytics_page_kpi_saved_count,
                '$totalWorks',
                Icons.video_library,
                const Color(0xFF2196F3),
              ),
              _kpiCard(
                L10n.of(context)!.analytics_page_kpi_total_view_count,
                '$totalViewCount',
                Icons.play_circle,
                const Color(0xFF4CAF50),
              ),
              _kpiCard(
                L10n.of(context)!.analytics_page_kpi_rating_rate,
                ratingRate,
                Icons.star,
                const Color(0xFFFF9800),
              ),
            ],
          ),
          if (top5Viewings.isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildMostWatchedCard(),
          ],
          const SizedBox(height: 20),
          Text(
            L10n.of(context)!.analytics_page_recent_additions,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          _buildRecentList(),
        ],
      ),
    );
  }

  Widget _buildMostWatchedCard() {
    final colorScheme = Theme.of(context).colorScheme;
    final top = top5Viewings.first;
    final url = top.key;
    final count = top.value;
    final title = urlToTitleMap[url] ?? L10n.of(context)!.analytics_page_no_title;
    final imageUrl = urlToImageMap[url];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF2196F3).withValues(alpha: 0.15),
            const Color(0xFF2196F3).withValues(alpha: 0.03),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF2196F3).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child:
                imageUrl != null
                    ? CachedNetworkImage(
                      imageUrl: imageUrl,
                      width: 56,
                      height: 64,
                      fit: BoxFit.cover,
                      errorWidget:
                          (_, __, ___) =>
                              const Icon(Icons.broken_image, size: 56),
                    )
                    : const Icon(Icons.image_not_supported, size: 56),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      color: Color(0xFFFFD700),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      L10n.of(context)!.analytics_page_most_watched,
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurface.withValues(alpha: 0.65),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  L10n.of(context)!.analytics_page_view_times(count),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF2196F3),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentList() {
    final top3 = recentItems.take(3).toList();
    if (top3.isEmpty) {
      return Center(child: Text(L10n.of(context)!.analytics_page_no_data));
    }

    return Column(
      children:
          top3.map((item) {
            final title = item['title'] ?? '';
            final image = item['image'];
            final rating = item['rating']?.toString();
            final ratingColor = _ratingColors[rating];

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Theme.of(context).colorScheme.brightness == Brightness.dark
                    ? Colors.grey.shade800
                    : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child:
                        image != null
                            ? CachedNetworkImage(
                              imageUrl: image,
                              width: 48,
                              height: 56,
                              fit: BoxFit.cover,
                              errorWidget:
                                  (_, __, ___) =>
                                      const Icon(Icons.broken_image, size: 48),
                            )
                            : const Icon(Icons.image_not_supported, size: 48),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 14),
                        ),
                        if (ratingColor != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: ratingColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _ratingLabel(rating),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: ratingColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  String _ratingLabel(String? rating) {
    if (rating == null || rating.isEmpty) {
      return L10n.of(context)!.unrated;
    }
    final labels = ref.read(ratingLabelsProvider);
    switch (rating) {
      case kRatingCritical:
      case kRatingNormal:
      case kRatingManiac:
        return ratingLabelOf(context, labels, rating);
      default:
        return L10n.of(context)!.unrated;
    }
  }

  // ─── Top5 view count section ────────────────────────────────────
  Widget _buildTop5ViewSection() {
    // データが無い場合は破線枠のプレースホルダーで空状態を強調
    if (top5Viewings.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Text(
                L10n.of(context)!.analytics_page_view_count_top5,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _DashedBorderBox(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 32,
                ),
                child: Column(
                  children: [
                    Text(
                      L10n.of(context)!.analytics_page_no_view_records_title,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      L10n.of(context)!.analytics_page_no_view_records_hint,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return _section(
      icon: Icons.bar_chart,
      title: L10n.of(context)!.analytics_page_view_count_top5,
      subtitle:
          L10n.of(context)!.analytics_page_total_view_subtitle(totalViewCount),
      accentColor: Theme.of(context).colorScheme.primary,
      child: SizedBox(
        height: 300,
        child: BarChart(_top5BarChartData()),
      ),
    );
  }

  BarChartData _top5BarChartData() {
    final colorScheme = Theme.of(context).colorScheme;
    final maxY =
        top5Viewings
            .map((e) => e.value)
            .reduce((a, b) => a > b ? a : b)
            .toDouble() +
        1;

    // プライマリカラーを基準に、rank が下がるほど明るくグラデーション
    final primary = Theme.of(context).colorScheme.primary;
    final hsl = HSLColor.fromColor(primary);
    Color barShade(int i) {
      final add = (i * 0.08).clamp(0.0, 0.4);
      final l = (hsl.lightness + add).clamp(0.0, 0.85);
      return hsl.withLightness(l).toColor();
    }

    return BarChartData(
      maxY: maxY,
      barGroups: List.generate(top5Viewings.length, (i) {
        final shade = barShade(i);
        return BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: top5Viewings[i].value.toDouble(),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [shade, shade.withValues(alpha: 0.5)],
              ),
              width: 32,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
              ),
            ),
          ],
        );
      }),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 80,
            getTitlesWidget: (value, _) {
              final index = value.toInt();
              if (index < 0 || index >= top5Viewings.length) {
                return const SizedBox();
              }
              final url = top5Viewings[index].key;
              final imageUrl = urlToImageMap[url];
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 44,
                    width: 44,
                    child:
                        imageUrl != null
                            ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: imageUrl,
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorWidget:
                                    (_, __, ___) => const Icon(
                                      Icons.broken_image,
                                      size: 40,
                                    ),
                              ),
                            )
                            : const Icon(
                              Icons.image_not_supported,
                              size: 40,
                            ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    width: 60,
                    child: Text(
                      _shortenTitle(
                        urlToTitleMap[url] ??
                            L10n.of(context)!.analytics_page_no_title,
                      ),
                      style: const TextStyle(fontSize: 9),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 36,
            getTitlesWidget: (value, _) {
              if (value == 0) {
                return Text(
                  L10n.of(context)!.analytics_page_count,
                  style: const TextStyle(fontSize: 11),
                );
              }
              return Text(
                '${value.toInt()}',
                style: const TextStyle(fontSize: 11),
              );
            },
          ),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: (maxY / 5).ceilToDouble(),
        getDrawingHorizontalLine:
            (value) => FlLine(
              color: colorScheme.onSurface.withValues(alpha: 0.1),
              strokeWidth: 1,
            ),
      ),
      borderData: FlBorderData(show: false),
      barTouchData: BarTouchData(
        touchTooltipData: BarTouchTooltipData(
          tooltipBgColor: Colors.black87,
          getTooltipItem: (group, groupIndex, rod, rodIndex) {
            return BarTooltipItem(
              L10n.of(context)!.analytics_page_toolchip_count(
                rod.toY.toInt(),
              ),
              const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
      ),
    );
  }

  // ─── Rating section ────────────────────────────────────────────
  Widget _buildRatingSection() {
    final total = ratingCounts.values.fold(0, (a, b) => a + b);
    final ratedCount = total - (ratingCounts['unrated'] ?? 0);

    return _section(
      icon: Icons.star,
      title: L10n.of(context)!.analytics_page_evaluation,
      subtitle: L10n.of(context)!.analytics_page_rated_subtitle(ratedCount, total),
      accentColor: const Color(0xFFFF9800),
      child:
          total == 0
              ? Center(child: Text(L10n.of(context)!.analytics_page_no_data))
              : Column(
                children: [
                  const SizedBox(height: 16),
                  SizedBox(height: 200, child: _buildRatingDonut(total)),
                  const SizedBox(height: 28),
                  _buildRatingLegend(total),
                  const SizedBox(height: 20),
                  _buildViewingByRatingRows(),
                ],
              ),
    );
  }

  Widget _buildRatingDonut(int total) {
    final colorScheme = Theme.of(context).colorScheme;
    final sections =
        ratingCounts.entries.where((e) => e.value > 0).map((entry) {
          return PieChartSectionData(
            value: entry.value.toDouble(),
            title: '',
            color: _ratingColors[entry.key],
            radius: 72,
          );
        }).toList();

    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sections: sections,
            centerSpaceRadius: 52,
            sectionsSpace: 2,
          ),
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$total',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              L10n.of(context)!.analytics_page_unit_items,
              style: TextStyle(fontSize: 12, color: colorScheme.onSurface.withValues(alpha: 0.55)),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRatingLegend(int total) {
    const keys = ['critical', 'normal', 'maniac', 'unrated'];
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children:
          keys.map((key) {
            final count = ratingCounts[key] ?? 0;
            if (count == 0) return const SizedBox.shrink();
            final percent =
                total > 0
                    ? (count / total * 100).toStringAsFixed(1)
                    : '0.0';
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _ratingColors[key],
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${_ratingLabel(key)}  $count件 ($percent%)',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            );
          }).toList(),
    );
  }

  Widget _buildViewingByRatingRows() {
    final colorScheme = Theme.of(context).colorScheme;
    final total = viewingCountByRating.values.fold(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    const keys = ['critical', 'normal', 'maniac', 'unrated'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          L10n.of(context)!.analytics_page_view_count_by_rating,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withValues(alpha: 0.65),
          ),
        ),
        const SizedBox(height: 10),
        ...keys.map((key) {
          final count = viewingCountByRating[key] ?? 0;
          final percent = total > 0 ? count / total : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _ratingColors[key],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 74,
                  child: Text(
                    _ratingLabel(key),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: percent,
                      backgroundColor: colorScheme.onSurface.withValues(alpha: 0.12),
                      valueColor: AlwaysStoppedAnimation(_ratingColors[key]!),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  L10n.of(context)!.analytics_page_times_unit(count),
                  style: TextStyle(fontSize: 11, color: colorScheme.onSurface.withValues(alpha: 0.65)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ─── List count section (新規) ──────────────────────────────────
  Widget _buildListCountSection() {
    final total = listCounts.values.fold(0, (a, b) => a + b);
    final sorted =
        listCounts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top5 = sorted.take(5).toList();

    return _section(
      icon: Icons.folder,
      title: L10n.of(context)!.analytics_page_saved_by_list,
      subtitle: L10n.of(context)!.analytics_page_list_count_subtitle(listCounts.length),
      accentColor: Theme.of(context).colorScheme.primary,
      child: Column(
        children: List.generate(
          top5.length,
          (i) => _rankedRow(
            i + 1,
            top5[i].key,
            top5[i].value,
            total,
            _topColor(i),
          ),
        ),
      ),
    );
  }

  // ─── Tag sections（出演/ジャンル/シリーズ/メーカー/レーベル）──────
  Widget _buildTagSection({
    required String title,
    required IconData icon,
    required Map<String, int> data,
    required Color accentColor,
  }) {
    if (data.isEmpty) return const SizedBox.shrink();

    final total = data.values.fold(0, (a, b) => a + b);
    final sorted =
        data.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final top5 = sorted.take(5).toList();

    return _section(
      icon: icon,
      title: title,
      subtitle: L10n.of(context)!.analytics_page_type_count_subtitle(data.length),
      accentColor: accentColor,
      child: Column(
        children: List.generate(
          top5.length,
          (i) => _rankedRow(
            i + 1,
            top5[i].key,
            top5[i].value,
            total,
            _topColor(i),
          ),
        ),
      ),
    );
  }

  // ─── Premium dialog ────────────────────────────────────────────
  Widget _buildPremiumDialog() {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              L10n.of(context)!.analytics_page_premium_title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB8860B),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              L10n.of(context)!.analytics_page_premium_description,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              style: ButtonStyle(
                elevation: WidgetStateProperty.all(0),
                backgroundColor: WidgetStateProperty.all(
                  colorScheme.brightness == Brightness.light
                      ? Colors.black
                      : Colors.white,
                ),
                shape: WidgetStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              icon: const Icon(Icons.star, color: Color(0xFFB8860B)),
              label: Text(
                L10n.of(context)!.analytics_page_premium_button,
                style: const TextStyle(
                  color: Color(0xFFB8860B),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              onPressed: () async {
                if (_isPremium) return;
                final bought = await promptAndOpenPurchase(
                  context: context,
                  tier: SubscriptionTier.premium,
                  featureLabel:
                      L10n.of(context)!.purchase_feature_analytics,
                  icon: Icons.bar_chart,
                );
                if (!bought) return;
                setState(() => _isPremium = true);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _shortenTitle(String title, {int maxLength = 7}) {
    return title.length <= maxLength
        ? title
        : '${title.substring(0, maxLength)}...';
  }
}

// 破線ボーダー付きの空状態カード
class _DashedBorderBox extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final double radius;

  const _DashedBorderBox({
    required this.child,
    this.borderColor,
    this.radius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final color = borderColor ??
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.18);
    return CustomPaint(
      painter: _DashedRRectPainter(color: color, radius: radius),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double dashLength;
  final double gapLength;
  final double strokeWidth;

  _DashedRRectPainter({
    required this.color,
    required this.radius,
    this.dashLength = 5,
    this.gapLength = 4,
    this.strokeWidth = 1.2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final end = (distance + dashLength).clamp(0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.dashLength != dashLength ||
      oldDelegate.gapLength != gapLength ||
      oldDelegate.strokeWidth != strokeWidth;
}
