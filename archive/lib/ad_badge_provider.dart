import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 1日に視聴可能なリワード広告の上限
const int kDailyAdWatchLimit = 5;

final adBadgeProvider = StateNotifierProvider<AdBadgeNotifier, int>((ref) {
  return AdBadgeNotifier()..load();
});

class AdBadgeNotifier extends StateNotifier<int> {
  AdBadgeNotifier() : super(0);

  bool get showBadge => state < kDailyAdWatchLimit;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    await _resetIfNeeded(prefs);
    state = prefs.getInt('watched_ads_today') ?? 0;
  }

  Future<void> increment() async {
    final prefs = await SharedPreferences.getInstance();
    state++;
    await prefs.setInt('watched_ads_today', state);
  }

  Future<void> _resetIfNeeded(SharedPreferences prefs) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString('ad_date');

    if (savedDate != today) {
      await prefs.setString('ad_date', today);
      await prefs.setInt('watched_ads_today', 0);
      state = 0;
    }
  }
}

/// ボトムナビ (設定タブ) の赤バッジを、今日はもう出さないか。
///
/// 設定タブを一度開けば「広告を見て +1」の存在は伝わるので、
/// その日はバッジを消して目障りにならないようにする。日付が変われば再び出す。
/// 設定画面内のバッジ (広告視聴の行) はこの対象外で、従来どおり表示する。
final navAdBadgeSeenTodayProvider =
    StateNotifierProvider<NavAdBadgeSeenNotifier, bool>((ref) {
  return NavAdBadgeSeenNotifier()..load();
});

class NavAdBadgeSeenNotifier extends StateNotifier<bool> {
  NavAdBadgeSeenNotifier() : super(false);

  static const _kPrefSeenDate = 'nav_ad_badge_seen_date';

  static String _today() => DateTime.now().toIso8601String().substring(0, 10);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getString(_kPrefSeenDate) == _today();
  }

  /// 設定タブを開いたときに呼ぶ
  Future<void> markSeen() async {
    if (state) return;
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kPrefSeenDate, _today());
  }
}
