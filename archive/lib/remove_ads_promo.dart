import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'subscription_prompt_dialog.dart';

const _kPrefLastShownDate = 'remove_ads_promo_last_shown';

/// インターステイシャル広告表示後などに、控えめな SnackBar で
/// 「広告を非表示にするには → Premium」の導線を出す。
///
/// - 1 日 1 回まで (SharedPreferences で日付ガード)
/// - 自動で消える (Duration: 6 秒) — 操作を阻害しない
/// - Premium/Pro 加入済みや未マウント状態では出さない
/// - 文言は価格入りの 3 種類からランダムに選ぶ。毎回同じだと読まれなくなるため。
///   価格が取れない (オフライン等) ときは価格なしの従来の文言に戻す
Future<void> showRemoveAdsPromoIfNeeded(BuildContext context) async {
  if (!context.mounted) return;
  try {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastShown = prefs.getString(_kPrefLastShownDate);
    if (lastShown == today) return;
    await prefs.setString(_kPrefLastShownDate, today);
  } catch (_) {
    return;
  }
  if (!context.mounted) return;

  final price =
      await _loadMonthlyPrice(Localizations.localeOf(context).toString());
  if (!context.mounted) return;

  final l = L10n.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;

  final message = price == null
      ? l.remove_ads_promo_message
      : [
          l.remove_ads_promo_daily(price.daily),
          l.remove_ads_promo_plus(price.monthly),
          l.remove_ads_promo_simple(price.monthly),
        ][Random().nextInt(3)];

  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 6),
      // ボタン付きの SnackBar は既定では自動で消えない (persist) ため明示的に切る
      persist: false,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      backgroundColor: const Color(0xFF1E1E1E),
      content: Row(
        children: [
          const Icon(Icons.star, color: Color(0xFFB8860B), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
      action: SnackBarAction(
        label: l.remove_ads_promo_action,
        textColor: const Color(0xFFD4AF37),
        onPressed: () async {
          if (!context.mounted) return;
          await promptAndOpenPurchase(
            context: context,
            tier: SubscriptionTier.premium,
            featureLabel: l.remove_ads_promo_feature,
            icon: Icons.block,
          );
        },
      ),
    ),
  );
}

/// Premium 月額の表示用価格 (月額と、その 1 日あたり)
class _PromoPrice {
  final String monthly;
  final String daily;
  const _PromoPrice(this.monthly, this.daily);
}

/// ストアから Premium 月額の価格を取得する。
///
/// 価格はストアの表示 (国ごとの通貨) をそのまま使う。
/// 1 日あたりは月額 ÷ 30 を、その通貨の最小単位で切り上げる
/// (「約○円」と書くので、実際より安く見せないよう切り捨てない)。
/// 取得に時間がかかると広告の余韻が消えるため、3 秒で諦める。
Future<_PromoPrice?> _loadMonthlyPrice(String locale) async {
  try {
    final offerings =
        await Purchases.getOfferings().timeout(const Duration(seconds: 3));
    final packages = offerings.current?.availablePackages ?? const [];
    Package? monthly;
    for (final p in packages) {
      if (p.packageType == PackageType.monthly) {
        monthly = p;
        break;
      }
    }
    if (monthly == null) return null;
    final product = monthly.storeProduct;
    final format = NumberFormat.simpleCurrency(
      locale: locale,
      name: product.currencyCode,
    );
    final unit = pow(10, format.decimalDigits ?? 2);
    final daily = (product.price / 30 * unit).ceil() / unit;
    return _PromoPrice(product.priceString, format.format(daily));
  } catch (_) {
    return null;
  }
}
