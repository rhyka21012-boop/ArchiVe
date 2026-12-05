import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'chara.dart';
import 'l10n/app_localizations.dart';

/// 購入で解放されるプラン。Pro は Premium の機能も含む。
enum UnlockTier { premium, pro }

extension UnlockTierStyle on UnlockTier {
  /// 鍵マークと同じ色にして、鍵が NEW に変わったと分かるようにする
  Color get color => switch (this) {
        UnlockTier.premium => const Color(0xFFB8860B),
        UnlockTier.pro => const Color(0xFF00897B),
      };
}

/// 購入で解放された機能のうち、まだ使っていないもの。
///
/// 解放された場所に「NEW」を出し、一度使ったら消す。プランごとに次のルールで判定する:
///  1. この仕組みが入った版を初めて起動した時点で、そのプランに加入済みなら出さない
///     (既存の加入者は機能を知っているため)
///  2. 購入から 14 日たったら自動で消す
///  3. 一度見た (使った) ものは、解約・再購入しても二度と出さない
enum UnlockFeature {
  // Premium
  analytics(UnlockTier.premium),
  playerTimer(UnlockTier.premium),
  playerAudioOnly(UnlockTier.premium),
  playerAbLoop(UnlockTier.premium),
  playerBookmark(UnlockTier.premium),
  multiTag(UnlockTier.premium),
  addImage(UnlockTier.premium),
  goldTheme(UnlockTier.premium),
  // Pro
  cloudBackup(UnlockTier.pro),
  aiTagging(UnlockTier.pro),
  aiRecommend(UnlockTier.pro),
  monthlyReport(UnlockTier.pro),
  publicSharing(UnlockTier.pro),
  tealTheme(UnlockTier.pro);

  final UnlockTier tier;
  const UnlockFeature(this.tier);
}

/// プレイヤーのメニューボタンに点を出す対象
const kPlayerUnlockFeatures = {
  UnlockFeature.playerTimer,
  UnlockFeature.playerAudioOnly,
  UnlockFeature.playerAbLoop,
  UnlockFeature.playerBookmark,
};

final unlockBadgesProvider =
    StateNotifierProvider<UnlockBadgesNotifier, Set<UnlockFeature>>((ref) {
  return UnlockBadgesNotifier()..load();
});

class UnlockBadgesNotifier extends StateNotifier<Set<UnlockFeature>> {
  UnlockBadgesNotifier() : super(const {});

  static String _initializedKey(UnlockTier t) => 'unlock_${t.name}_initialized';
  static String _knownKey(UnlockTier t) => 'unlock_${t.name}_known';
  static String _startedAtKey(UnlockTier t) => 'unlock_${t.name}_started_at';
  static String _seenKey(UnlockFeature f) =>
      'unlock_${f.tier.name}_seen_${f.name}';

  static const _expiry = Duration(days: 14);

  /// 起動後に判明した加入状態。解約後に NEW が残らないよう、加入中のプランだけ出す。
  /// 判明するまでは (購入直後の再起動を含め) 加入中とみなす
  final Map<UnlockTier, bool> _active = {};

  bool isNew(UnlockFeature f) => state.contains(f);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = _compute(prefs);
  }

  /// 起動時などに判明した加入状態を伝える。
  ///
  /// 初回はここで「既存の加入者か」をプランごとに決める (ルール 1)。
  /// 以後に加入していれば、どの経路で購入されたかによらず解放とみなす。
  Future<void> syncPaid({required bool isPremium, required bool isPro}) async {
    final prefs = await SharedPreferences.getInstance();
    // Pro は Premium の機能も含む
    final paid = {
      UnlockTier.premium: isPremium || isPro,
      UnlockTier.pro: isPro,
    };
    for (final tier in UnlockTier.values) {
      final isPaid = paid[tier]!;
      _active[tier] = isPaid;
      if (!(prefs.getBool(_initializedKey(tier)) ?? false)) {
        await prefs.setBool(_initializedKey(tier), true);
        if (isPaid && prefs.getString(_startedAtKey(tier)) == null) {
          await prefs.setBool(_knownKey(tier), true);
        }
      } else if (isPaid) {
        await _startIfNeeded(prefs, tier);
      }
    }
    state = _compute(prefs);
  }

  /// 購入が完了したときに呼ぶ。
  ///
  /// 購入後はアプリが再起動するため、Provider を介さず直接記録しておく
  /// (再起動後の [load] で NEW が出る)。復元は新しい購入ではないので呼ばない。
  static Future<void> recordPurchase(UnlockTier tier) async {
    final prefs = await SharedPreferences.getInstance();
    final tiers = tier == UnlockTier.pro ? UnlockTier.values : [tier];
    for (final t in tiers) {
      await prefs.setBool(_initializedKey(t), true);
      await _startIfNeeded(prefs, t);
    }
  }

  Future<void> markSeen(UnlockFeature f) async {
    if (!state.contains(f)) return;
    state = {...state}..remove(f);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenKey(f), true);
  }

  static Future<void> _startIfNeeded(
    SharedPreferences prefs,
    UnlockTier tier,
  ) async {
    if (prefs.getBool(_knownKey(tier)) ?? false) return;
    if (prefs.getString(_startedAtKey(tier)) != null) return;
    await prefs.setString(
        _startedAtKey(tier), DateTime.now().toIso8601String());
  }

  bool _tierShowing(SharedPreferences prefs, UnlockTier tier) {
    if (_active[tier] == false) return false;
    if (prefs.getBool(_knownKey(tier)) ?? false) return false;
    final started =
        DateTime.tryParse(prefs.getString(_startedAtKey(tier)) ?? '');
    if (started == null) return false;
    return DateTime.now().difference(started) <= _expiry;
  }

  Set<UnlockFeature> _compute(SharedPreferences prefs) {
    final tiers = {
      for (final t in UnlockTier.values)
        if (_tierShowing(prefs, t)) t,
    };
    return UnlockFeature.values
        .where((f) =>
            tiers.contains(f.tier) && !(prefs.getBool(_seenKey(f)) ?? false))
        .toSet();
  }
}

/// 解放された機能に付ける「NEW」(プランの色)
class UnlockNewBadge extends StatelessWidget {
  final UnlockTier tier;

  /// プランの色で塗られた面 (Pro の AI カードなど) の上に置くときは、
  /// 白地にプランの色の文字に反転して埋もれないようにする
  final bool onColored;
  const UnlockNewBadge({
    super.key,
    this.tier = UnlockTier.premium,
    this.onColored = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: onColored ? Colors.white : tier.color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'NEW',
        style: TextStyle(
          color: onColored ? tier.color : Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
          height: 1.3,
        ),
      ),
    );
  }
}

/// 中に NEW がある入口に付ける点 (プランの色)
class UnlockDot extends StatelessWidget {
  final UnlockTier tier;
  final double size;
  const UnlockDot({super.key, this.tier = UnlockTier.premium, this.size = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: tier.color, shape: BoxShape.circle),
    );
  }
}

/// 購入完了ダイアログの本文。
/// お礼に加えて、使えるようになった機能を一覧で見せ、NEW の場所へ誘導する。
/// 広告なし・保存数無制限のように画面に入口が無い機能は、ここでだけ伝わる。
class UnlockedFeaturesContent extends StatelessWidget {
  final UnlockTier tier;
  final String message;
  const UnlockedFeaturesContent({
    super.key,
    required this.tier,
    required this.message,
  });

  List<(IconData, String)> _items(L10n l) => switch (tier) {
        UnlockTier.premium => [
            (Icons.block, l.premium_detail_premium_item06),
            (Icons.all_inclusive, l.premium_detail_premium_item01),
            (Icons.smart_display, l.premium_detail_premium_item07),
            (Icons.filter_alt, l.premium_detail_premium_item04),
            (Icons.bar_chart, l.premium_detail_premium_item05),
            (Icons.add_photo_alternate, l.premium_detail_premium_item03),
            (Icons.palette, l.premium_detail_premium_item02),
          ],
        UnlockTier.pro => [
            (Icons.workspace_premium, l.pro_detail_feature_all_premium),
            (Icons.cloud_upload, l.pro_detail_feature_cloud_sync),
            (Icons.auto_awesome, l.pro_detail_feature_ai_tagging),
            (Icons.lightbulb_outline, l.pro_detail_feature_ai_recommend),
            (Icons.insights, l.pro_detail_feature_monthly_report),
            (Icons.share, l.pro_detail_feature_public_sharing),
            (Icons.palette, l.pro_detail_feature_theme_teal),
          ],
      };

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: double.maxFinite,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CharaImage(chara: Chara.thanks, size: 80),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                l.unlock_sheet_title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 8),
            for (final (icon, label) in _items(l))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: tier.color),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(label, style: const TextStyle(fontSize: 13)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: UnlockNewBadge(tier: tier),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l.unlock_sheet_hint,
                    style: TextStyle(
                      fontSize: 12,
                      color: cs.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
