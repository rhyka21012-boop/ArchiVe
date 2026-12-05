import 'package:flutter/material.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'auth_service.dart';
import 'l10n/app_localizations.dart';
import 'unlock_badges.dart';
import 'plan_texture.dart';
import 'chara.dart';
import 'login_page.dart';
import 'main.dart';
import 'purchase_success_confetti.dart';

enum PurchaseTier { free, premium, pro }

enum BillingPeriod { monthly, annual }

class PurchasePage extends StatefulWidget {
  final PurchaseTier focusedTier;
  const PurchasePage({super.key, this.focusedTier = PurchaseTier.premium});

  @override
  State<PurchasePage> createState() => _PurchasePageState();
}

class _PurchasePageState extends State<PurchasePage>
    with SingleTickerProviderStateMixin {
  static const _gold = Color(0xFFB8860B);
  static const _goldLight = Color(0xFFD4AF37);
  static const _tealDeep = Color(0xFF00695C);
  static const _tealMid = Color(0xFF00897B);
  static const _tealLight = Color(0xFF26A69A);

  // 既定は月額。
  // 年額を初期選択にすると、比較する前に高い方を選ばせる形になるため。
  BillingPeriod _period = BillingPeriod.monthly;
  Offering? _premiumOffering;
  Offering? _proOffering;
  String _currentEntitlement = '';
  BillingPeriod? _currentPeriod;
  bool _isPurchasingPremium = false;
  bool _isPurchasingPro = false;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    try {
      final offerings = await Purchases.getOfferings();
      final info = await Purchases.getCustomerInfo();
      String current = '';
      String? currentProductId;
      if (info.entitlements.all['Pro Plan']?.isActive ?? false) {
        current = 'Pro Plan';
        currentProductId = info.entitlements.all['Pro Plan']?.productIdentifier;
      } else if (info.entitlements.all['Premium Plan']?.isActive ?? false) {
        current = 'Premium Plan';
        currentProductId =
            info.entitlements.all['Premium Plan']?.productIdentifier;
      }

      final premiumOffering = offerings.current;
      final proOffering = offerings.getOffering('pro');
      final currentPeriod = _periodOfProductId(
        currentProductId,
        current == 'Pro Plan' ? proOffering : premiumOffering,
      );

      if (!mounted) return;
      setState(() {
        _premiumOffering = premiumOffering;
        _proOffering = proOffering;
        _currentEntitlement = current;
        _currentPeriod = currentPeriod;
      });
    } catch (e) {
      debugPrint('Purchase page load error: $e');
    }
  }

  BillingPeriod? _periodOfProductId(String? productId, Offering? offering) {
    if (productId == null || offering == null) return null;
    final base = productId.split(':').first;
    for (final p in offering.availablePackages) {
      final pid = p.storeProduct.identifier.split(':').first;
      if (pid == base) {
        if (p.packageType == PackageType.monthly) return BillingPeriod.monthly;
        if (p.packageType == PackageType.annual) return BillingPeriod.annual;
      }
    }
    return null;
  }

  Package? _packageOf(Offering? offering, BillingPeriod period) {
    if (offering == null) return null;
    final type =
        period == BillingPeriod.monthly
            ? PackageType.monthly
            : PackageType.annual;
    for (final p in offering.availablePackages) {
      if (p.packageType == type) return p;
    }
    return null;
  }

  /// 年額にした場合の節約率（%）。両方ある場合のみ。
  int? _annualSavingsPercent(Offering? offering) {
    if (offering == null) return null;
    Package? monthly, annual;
    for (final p in offering.availablePackages) {
      if (p.packageType == PackageType.monthly) monthly = p;
      if (p.packageType == PackageType.annual) annual = p;
    }
    if (monthly == null || annual == null) return null;
    final monthlyYear = monthly.storeProduct.price * 12;
    if (monthlyYear <= 0) return null;
    final savings = (1 - annual.storeProduct.price / monthlyYear) * 100;
    if (savings <= 0) return null;
    return savings.round();
  }

  Future<void> _purchase(PurchaseTier tier) async {
    if (tier == PurchaseTier.pro && AuthService.currentUser == null) {
      final loggedIn = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const LoginPage(),
        ),
      );
      if (loggedIn != true) return;
    }

    final offering =
        tier == PurchaseTier.premium ? _premiumOffering : _proOffering;
    final package = _packageOf(offering, _period);
    if (package == null) return;
    final entitlementId =
        tier == PurchaseTier.premium ? 'Premium Plan' : 'Pro Plan';

    setState(() {
      if (tier == PurchaseTier.premium) {
        _isPurchasingPremium = true;
      } else {
        _isPurchasingPro = true;
      }
    });

    final colorScheme = Theme.of(context).colorScheme;
    try {
      await Purchases.purchasePackage(package);
      final info = await Purchases.getCustomerInfo();
      if (info.entitlements.all[entitlementId]?.isActive ?? false) {
        // 解放された機能に NEW を出すため、再起動の前に記録する
        // (Pro も Premium の機能を含むので、どちらの購入でも記録する)
        await UnlockBadgesNotifier.recordPurchase(
          tier == PurchaseTier.pro ? UnlockTier.pro : UnlockTier.premium,
        );
        if (!mounted) return;
        showPurchaseSuccessConfetti(context, isPro: tier == PurchaseTier.pro);
        await _completeDialog(
          colorScheme,
          tier == PurchaseTier.pro,
          showUnlocked: true,
        );
        if (mounted) AppRestart.restart(context);
      }
    } catch (e) {
      debugPrint('Purchase error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isPurchasingPremium = false;
          _isPurchasingPro = false;
        });
      }
    }
  }

  /// 購入 / 復元の完了ダイアログ。
  /// この画面は Pro と Premium の両方を扱うため、文言を切り替える。
  /// 復元で両方が有効なときは上位の Pro を表示する (紙吹雪の判定と揃える)。
  /// [showUnlocked] が true (新規購入) のときは、
  /// 使えるようになった機能の一覧も見せる。復元では出さない。
  Future<void> _completeDialog(
    ColorScheme colorScheme,
    bool isPro, {
    bool showUnlocked = false,
  }) async {
    final l = L10n.of(context)!;
    final title =
        isPro
            ? l.pro_detail_purchase_complete
            : l.premium_detail_purchase_complete;
    final body =
        isPro ? l.pro_detail_restart_message : l.premium_detail_restart_message;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => AlertDialog(
            backgroundColor: colorScheme.secondary,
            title: Text(title),
            content: showUnlocked
                ? UnlockedFeaturesContent(
                    tier: isPro ? UnlockTier.pro : UnlockTier.premium,
                    message: body,
                  )
                : CharaDialogContent(chara: Chara.thanks, message: body),
            actions: [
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
                child: Text(L10n.of(context)!.ok),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
    );
  }

  Future<void> _restore() async {
    final colorScheme = Theme.of(context).colorScheme;
    try {
      final info = await Purchases.restorePurchases();
      final hasAny =
          (info.entitlements.all['Premium Plan']?.isActive ?? false) ||
          (info.entitlements.all['Pro Plan']?.isActive ?? false);
      if (!mounted) return;
      if (hasAny) {
        final restoredPro =
            info.entitlements.all['Pro Plan']?.isActive ?? false;
        showPurchaseSuccessConfetti(context, isPro: restoredPro);
        await _completeDialog(colorScheme, restoredPro);
        if (mounted) AppRestart.restart(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(L10n.of(context)!.premium_detail_restore_not_found),
          ),
        );
      }
    } catch (e) {
      debugPrint('restore error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F0D07) : const Color(0xFFFAFAFA);

    final premiumSavings = _annualSavingsPercent(_premiumOffering);
    final proSavings = _annualSavingsPercent(_proOffering);
    final maxSavings = [premiumSavings, proSavings].whereType<int>().fold<int?>(
      null,
      (max, v) => max == null ? v : (v > max ? v : max),
    );

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Stack(
          children: [
            // メイン
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 40),
              child: Column(
                children: [
                  _buildHero(l, colorScheme),
                  const SizedBox(height: 24),
                  _buildPeriodToggle(l, colorScheme, maxSavings),
                  const SizedBox(height: 24),
                  _buildFreeCard(l, colorScheme),
                  const SizedBox(height: 14),
                  _buildPremiumCard(l, colorScheme),
                  const SizedBox(height: 14),
                  _buildProCard(l, colorScheme),
                  const SizedBox(height: 20),
                  _buildFooter(l, colorScheme),
                ],
              ),
            ),
            // 閉じるボタン
            Positioned(
              top: 4,
              left: 4,
              child: IconButton(
                icon: Icon(
                  Icons.close,
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Hero
  // ============================================================
  Widget _buildHero(L10n l, ColorScheme colorScheme) {
    return Column(
      children: [
        Text(
          l.plans_page_title,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l.premium_detail_free_trial_badge,
          style: TextStyle(
            fontSize: 13,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Period toggle
  // ============================================================
  Widget _buildPeriodToggle(L10n l, ColorScheme colorScheme, int? maxSavings) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final bg =
        isDark
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.black.withValues(alpha: 0.04);

    return Center(
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _periodChip(
              label: l.premium_detail_plan_monthly,
              selected: _period == BillingPeriod.monthly,
              onTap: () => setState(() => _period = BillingPeriod.monthly),
              colorScheme: colorScheme,
            ),
            _periodChip(
              label: l.premium_detail_plan_annual,
              selected: _period == BillingPeriod.annual,
              onTap: () => setState(() => _period = BillingPeriod.annual),
              colorScheme: colorScheme,
              savingsLabel:
                  maxSavings != null
                      ? l.premium_detail_save_percent(maxSavings.toString())
                      : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _periodChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required ColorScheme colorScheme,
    String? savingsLabel,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colorScheme.onSurface : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: selected ? colorScheme.surface : colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              if (savingsLabel != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00897B),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    savingsLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// 価格ブロック: 年額プランのとき、月額 × 12 を取消線で並記して割引を訴求。
  /// 月額プランのときは従来通り単価のみ。
  Widget _buildPriceBlock({
    required Key key,
    required L10n l,
    required ColorScheme colorScheme,
    required Package package,
    required Package? monthlyPackage,
  }) {
    final priceString = package.storeProduct.priceString;
    final unitLabel =
        _period == BillingPeriod.monthly
            ? l.premium_detail_per_month
            : l.premium_detail_per_year;

    // 年額 & 月額パッケージ両方存在時のみ「月額 × 12」を計算
    String? originalPriceString;
    if (_period == BillingPeriod.annual && monthlyPackage != null) {
      final monthlyPrice = monthlyPackage.storeProduct.price;
      final annualPrice = package.storeProduct.price;
      if (monthlyPrice > 0 &&
          annualPrice > 0 &&
          annualPrice < monthlyPrice * 12) {
        final referencePrice = monthlyPrice * 12;
        // 通貨記号は月額プランの priceString から取得 (例: "¥500" → "¥")
        final currency = _extractCurrencySymbol(
          monthlyPackage.storeProduct.priceString,
          monthlyPrice,
        );
        originalPriceString = _formatPrice(currency, referencePrice);
      }
    }

    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (originalPriceString != null) ...[
          Text(
            originalPriceString,
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface.withValues(alpha: 0.5),
              fontWeight: FontWeight.w500,
              decoration: TextDecoration.lineThrough,
              decorationColor: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 2),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              priceString,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: -1,
                height: 1.0,
              ),
            ),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                unitLabel,
                style: TextStyle(
                  fontSize: 13,
                  color: colorScheme.onSurface.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 月額 priceString ("¥500" / "$4.99" 等) から通貨記号 (数字以外) を抽出
  String _extractCurrencySymbol(String priceString, double price) {
    // 数字・小数点・カンマ・スペースを削って残ったもの
    final currency = priceString.replaceAll(RegExp(r'[\d.,\s]+'), '');
    return currency.isEmpty ? '' : currency;
  }

  /// 通貨記号 + 数値を priceString の一般的なフォーマットで整形
  String _formatPrice(String currency, double value) {
    // 端数の丸め: 整数化できるなら整数、そうでなければ小数 2 桁
    final rounded = value.roundToDouble();
    final formatted =
        (value == rounded)
            ? rounded.toInt().toString()
            : value.toStringAsFixed(2);
    // カンマ区切り (日本円等の大きい数字向け)
    final withCommas = formatted.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => ',',
    );
    return currency.isEmpty ? withCommas : '$currency$withCommas';
  }

  // ============================================================
  // Free card
  // ============================================================
  Widget _buildFreeCard(L10n l, ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final isCurrent = _currentEntitlement.isEmpty;
    final cardBg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    final accentColor = colorScheme.onSurface.withValues(alpha: 0.55);

    return Container(
      decoration: BoxDecoration(
        // 枠線なしで、プランの色 (無料はグレー) を淡く塗る
        color: _tint(accentColor, cardBg, isDark),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.lock_open,
                  color: colorScheme.onSurface.withValues(alpha: 0.7),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.plans_page_free_short,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.3,
                  ),
                ),
              ),
              if (isCurrent)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.onSurface.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l.plans_page_current_badge,
                    style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.7),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            l.plans_page_free_price,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
              height: 1.0,
            ),
          ),
          const SizedBox(height: 18),
          ...[
            l.plans_page_free_item01,
            l.plans_page_free_item02,
            l.plans_page_free_item03,
            l.plans_page_free_item04,
          ].map(
            (text) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, color: accentColor, size: 12),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: colorScheme.onSurface,
                      ),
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

  // ============================================================
  // Premium card
  // ============================================================
  Widget _buildPremiumCard(L10n l, ColorScheme colorScheme) {
    final pkg = _packageOf(_premiumOffering, _period);
    final monthlyPkg = _packageOf(_premiumOffering, BillingPeriod.monthly);
    final isCurrent =
        _currentEntitlement == 'Premium Plan' && _currentPeriod == _period;
    return _buildPlanCard(
      l: l,
      colorScheme: colorScheme,
      title: l.plans_page_premium_short,
      tagline: null,
      icon: Icons.star,
      gradientColors: const [_gold, _goldLight, _gold],
      textureKind: PlanTextureKind.gold,
      accentColor: _gold,
      package: pkg,
      monthlyPackage: monthlyPkg,
      // 訴求力の強い順に並べる (広告非表示 → 保存数 → プレイヤー → 検索 → 統計)
      features: [
        (
          title: l.premium_detail_premium_item06,
          desc: l.premium_detail_premium_item06_desc,
        ),
        (
          title: l.premium_detail_premium_item01,
          desc: l.premium_detail_premium_item01_desc,
        ),
        (
          title: l.premium_detail_premium_item07,
          desc: l.premium_detail_premium_item07_desc,
        ),
        (
          title: l.premium_detail_premium_item04,
          desc: l.premium_detail_premium_item04_desc,
        ),
        (
          title: l.premium_detail_premium_item05,
          desc: l.premium_detail_premium_item05_desc,
        ),
      ],
      isCurrent: isCurrent,
      isPurchasing: _isPurchasingPremium,
      isPopular: true,
      onTap: () => _purchase(PurchaseTier.premium),
    );
  }

  // ============================================================
  // Pro card
  // ============================================================
  Widget _buildProCard(L10n l, ColorScheme colorScheme) {
    final pkg = _packageOf(_proOffering, _period);
    final monthlyPkg = _packageOf(_proOffering, BillingPeriod.monthly);
    final isCurrent =
        _currentEntitlement == 'Pro Plan' && _currentPeriod == _period;
    return _buildPlanCard(
      l: l,
      colorScheme: colorScheme,
      title: l.plans_page_pro_short,
      tagline: l.plans_page_includes_premium,
      icon: Icons.diamond,
      gradientColors: const [_tealDeep, _tealMid, _tealLight],
      textureKind: PlanTextureKind.water,
      accentColor: _tealMid,
      package: pkg,
      monthlyPackage: monthlyPkg,
      features: [
        (
          title: l.pro_detail_feature_all_premium,
          desc: l.pro_detail_feature_all_premium_desc,
        ),
        (
          title: l.pro_detail_feature_cloud_sync,
          desc: l.pro_detail_feature_cloud_sync_desc,
        ),
        (
          title: l.pro_detail_feature_ai_tagging,
          desc: l.pro_detail_feature_ai_tagging_desc,
        ),
        (
          title: l.pro_detail_feature_ai_recommend,
          desc: l.pro_detail_feature_ai_recommend_desc,
        ),
        (
          title: l.pro_detail_feature_monthly_report,
          desc: l.pro_detail_feature_monthly_report_desc,
        ),
        (
          title: l.pro_detail_feature_public_sharing,
          desc: l.pro_detail_feature_public_sharing_desc,
        ),
        (
          title: l.pro_detail_feature_theme_teal,
          desc: l.pro_detail_feature_theme_teal_desc,
        ),
      ],
      isCurrent: isCurrent,
      isPurchasing: _isPurchasingPro,
      isPopular: false,
      onTap: () => _purchase(PurchaseTier.pro),
    );
  }

  /// プランの色を、カードの地の色に淡く重ねた色。
  /// ダークモードは地が暗く色が沈むため、少し濃いめに重ねる
  Color _tint(Color accent, Color base, bool isDark) =>
      Color.alphaBlend(accent.withValues(alpha: isDark ? 0.22 : 0.15), base);

  Widget _buildPlanCard({
    required L10n l,
    required ColorScheme colorScheme,
    required String title,
    required String? tagline,
    required IconData icon,
    required List<Color> gradientColors,
    required PlanTextureKind textureKind,
    required Color accentColor,
    required Package? package,
    Package? monthlyPackage,
    required List<({String title, String desc})> features,
    required bool isCurrent,
    required bool isPurchasing,
    required bool isPopular,
    required VoidCallback onTap,
  }) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final cardBg = isDark ? const Color(0xFF1A1A1A) : Colors.white;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            // 枠線なしで、プランの色を淡く塗る
            color: _tint(accentColor, cardBg, isDark),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // タイトル行
              Row(
                children: [
                  PlanTexture(
                    kind: textureKind,
                    colors: gradientColors,
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(icon, color: Colors.white, size: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.3,
                          ),
                        ),
                        if (tagline != null)
                          Text(
                            tagline,
                            style: TextStyle(
                              fontSize: 11,
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isCurrent)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.onSurface.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        l.plans_page_current_badge,
                        style: TextStyle(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),

              // 価格 (年額の場合は「月額×12 を取消線」+ 現価格で割引訴求)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child:
                    package != null
                        ? _buildPriceBlock(
                          key: ValueKey(
                            '${package.storeProduct.priceString}_${_period.name}',
                          ),
                          l: l,
                          colorScheme: colorScheme,
                          package: package,
                          monthlyPackage: monthlyPackage,
                        )
                        : SizedBox(
                          height: 32,
                          child: Center(
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: accentColor,
                              ),
                            ),
                          ),
                        ),
              ),
              const SizedBox(height: 18),

              // 機能リスト (タイトル + 説明)
              ...features.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        margin: const EdgeInsets.only(top: 2),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.check, color: accentColor, size: 14),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              f.title,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                height: 1.3,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            if (f.desc.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                f.desc,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  height: 1.4,
                                  color: colorScheme.onSurface.withValues(
                                    alpha: 0.65,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // CTA
              // 購入できるときは動く模様を敷く。押したときの波紋が模様に
              // 隠れないよう、模様の上に透明な Material を重ねてタップを受ける
              SizedBox(
                width: double.infinity,
                child: Builder(
                  builder: (context) {
                    final active = !isCurrent && package != null;
                    final label = Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child:
                            isPurchasing
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : Text(
                                  isCurrent
                                      ? l.plans_page_current_badge
                                      : l.premium_detail_start_trial,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                      ),
                    );
                    final tappable = Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: !active || isPurchasing ? null : onTap,
                        borderRadius: BorderRadius.circular(14),
                        child: label,
                      ),
                    );
                    if (!active) {
                      return DecoratedBox(
                        decoration: BoxDecoration(
                          color: isCurrent ? Colors.grey.shade400 : null,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: tappable,
                      );
                    }
                    return DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withValues(alpha: 0.4),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: PlanTexture(
                        kind: textureKind,
                        colors: gradientColors,
                        borderRadius: BorderRadius.circular(14),
                        child: tappable,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),

        // POPULAR バッジ
        if (isPopular && !isCurrent)
          Positioned(
            top: -10,
            right: 18,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withValues(alpha: 0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: PlanTexture(
                kind: textureKind,
                colors: gradientColors,
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.white, size: 12),
                      SizedBox(width: 4),
                      Text(
                        'POPULAR',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // Footer
  // ============================================================
  Widget _buildFooter(L10n l, ColorScheme colorScheme) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 12,
              color: colorScheme.onSurface.withValues(alpha: 0.4),
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                l.premium_detail_note,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: _restore,
          style: TextButton.styleFrom(
            foregroundColor: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          child: Text(
            l.premium_detail_restore_button,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ],
    );
  }
}
