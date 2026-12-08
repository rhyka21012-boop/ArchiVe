import 'dart:async';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';

/// 「みんなのタグ」への協力 (作品タグの匿名共有) の同意と送信。
///
/// 同意した人だけ、保存した作品の URL・タイトル・タグを Cloud Function に送る。
/// メモ・評価・リスト名は送らない。サーバー側では匿名で集計し、
/// 3 人以上が付けたタグだけを他の人のタグ提案に使う (functions/src/community_tags.ts)。
class CommunityTagsService {
  CommunityTagsService._();

  static const _kConsent = 'community_tags_consent'; // true / false / 未回答 (null)
  static const _tagKeys = ['cast', 'genre', 'series', 'label', 'maker'];

  static FirebaseFunctions get _functions =>
      FirebaseFunctions.instanceFor(region: 'asia-northeast1');

  /// 同意状態。未回答なら null
  static Future<bool?> consent() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kConsent);
  }

  /// 未回答なら同意を尋ねる (タグ提案を初めて使うときに呼ぶ)
  static Future<void> askIfNeeded(BuildContext context) async {
    if (await consent() != null) return;
    if (!context.mounted) return;
    final l = L10n.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dctx) => AlertDialog(
        backgroundColor: cs.secondary,
        title: Text(l.community_tags_consent_title),
        content: SingleChildScrollView(
          child: Text(
            l.community_tags_consent_body,
            style: const TextStyle(fontSize: 13, height: 1.6),
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: Colors.grey[300],
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dctx, false),
            child: Text(l.community_tags_consent_decline),
          ),
          TextButton(
            style: TextButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(dctx, true),
            child: Text(l.community_tags_consent_accept),
          ),
        ],
      ),
    );
    await setConsent(ok == true);
  }

  /// 同意を変更する。
  /// 同意したら保存済みの作品のタグもまとめて送り、取り消したらその人の分を集計から外す
  static Future<void> setConsent(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    final before = prefs.getBool(_kConsent);
    await prefs.setBool(_kConsent, value);
    if (value && before != true) {
      unawaited(_backfill());
    } else if (!value && before == true) {
      unawaited(_withdraw());
    }
  }

  /// 保存した作品 1 件を送る (同意済みのときだけ)。失敗しても保存は止めない
  static Future<void> contributeIfConsented(Map<String, dynamic> item) async {
    if (await consent() != true) return;
    await _send([_toPayload(item)]);
  }

  static Future<void> _backfill() async {
    final prefs = await SharedPreferences.getInstance();
    final items = <Map<String, dynamic>>[];
    for (final s in prefs.getStringList('saved_metadata') ?? const []) {
      try {
        final payload = _toPayload(jsonDecode(s) as Map<String, dynamic>);
        final tags = payload['tags'] as Map<String, List<String>>;
        if (tags.values.any((v) => v.isNotEmpty)) items.add(payload);
      } catch (_) {}
    }
    // サーバーは 1 回 50 件まで
    for (var i = 0; i < items.length; i += 50) {
      if (await consent() != true) return; // 途中で取り消されたらやめる
      final ok = await _send(items.sublist(i, (i + 50).clamp(0, items.length)));
      if (!ok) return;
    }
  }

  static Future<void> _withdraw() async {
    try {
      if (!await _ensureSignedIn()) return;
      await _functions.httpsCallable('withdrawTags').call<Map<dynamic, dynamic>>();
    } catch (e) {
      debugPrint('withdrawTags error: $e');
    }
  }

  static Future<bool> _send(List<Map<String, dynamic>> items) async {
    try {
      if (!await _ensureSignedIn()) return false;
      await _functions
          .httpsCallable('contributeTags')
          .call<Map<dynamic, dynamic>>({'items': items});
      return true;
    } catch (e) {
      debugPrint('contributeTags error: $e');
      return false;
    }
  }

  static Future<bool> _ensureSignedIn() async {
    try {
      if (FirebaseAuth.instance.currentUser == null) {
        await FirebaseAuth.instance.signInAnonymously();
      }
      return FirebaseAuth.instance.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  /// 送る内容は URL・タイトル・タグだけに絞る (メモ・評価・リスト名は送らない)
  static Map<String, dynamic> _toPayload(Map<String, dynamic> item) {
    return {
      'url': (item['url'] ?? '').toString(),
      'title': (item['title'] ?? '').toString(),
      'tags': <String, List<String>>{
        for (final k in _tagKeys) k: _parseHashtags((item[k] ?? '').toString()),
      },
    };
  }

  /// "#foo #bar" → ["foo", "bar"]
  static List<String> _parseHashtags(String raw) {
    if (raw.trim().isEmpty) return [];
    return raw
        .split(RegExp(r'\s*#\s*'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
  }
}
