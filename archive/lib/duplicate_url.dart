import 'dart:convert';

import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';

/// 保存済み作品 (saved_metadata) の URL 重複を扱う共通処理。
///
/// 同じ URL を保存しようとしたときは黙って弾いたり混ぜたりせず、
/// 「すでに保存されています。上書きしますか？」と確認する。
class DuplicateUrl {
  DuplicateUrl._();

  /// [url] が保存済みか
  static bool exists(List<String> savedList, String url) {
    final target = url.trim();
    if (target.isEmpty) return false;
    return savedList.any((item) {
      try {
        return (jsonDecode(item) as Map<String, dynamic>)['url'] == target;
      } catch (_) {
        return false;
      }
    });
  }

  /// 上書きしてよいか確認する。上書きするなら true
  static Future<bool> confirmOverwrite(BuildContext context) async {
    final l = L10n.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        backgroundColor: cs.secondary,
        title: Text(l.duplicate_url_title),
        content: Text(l.duplicate_url_message),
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
            child: Text(l.cancel),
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
            child: Text(l.duplicate_url_overwrite),
          ),
        ],
      ),
    );
    return ok == true;
  }

  /// 保存済みの同じ URL の作品に [data] を上書きした一覧を返す。
  ///
  /// 共有やブラウザからの保存はタイトル・リスト・サムネ程度しか持たないため、
  /// 空の値では上書きしない (タグ・メモ・評価・オフライン動画の情報を消さない)。
  static List<String> mergeInto(
    List<String> savedList,
    Map<String, dynamic> data,
  ) {
    final url = (data['url'] ?? '').toString().trim();
    final updates = <String, dynamic>{
      for (final e in data.entries)
        if (e.value != null && e.value.toString().isNotEmpty) e.key: e.value,
    };
    return [
      for (final item in savedList)
        () {
          try {
            final map = jsonDecode(item) as Map<String, dynamic>;
            if (map['url'] != url) return item;
            map.addAll(updates);
            return jsonEncode(map);
          } catch (_) {
            return item;
          }
        }(),
    ];
  }
}
