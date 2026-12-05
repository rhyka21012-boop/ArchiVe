import 'dart:io';

import 'package:background_downloader/background_downloader.dart' as bg;
import 'package:flutter/services.dart';

/// 通知権限の状態確認と、設定画面への誘導をまとめたサービス。
///
/// なぜ必要か:
/// Android では通知が拒否されていると前景サービスの通知を掲示できず、
/// 前景サービスそのものが成立しない。すると OS からは背景アプリ扱いのままで、
/// 従量制 (モバイル) 回線ではダウンロード中のソケットが遮断される。
/// 実測では一時的な通信猶予の失効から約 20 秒後に
/// `SocketException: Software caused connection abort` で落ちていた。
///
/// iOS は通知が拒否されていても URLSession のバックグラウンド転送が継続するため、
/// 同じ警告を出す必要はない。[backgroundDownloadsNeedNotifications] で切り分ける。
class NotificationSettingsService {
  NotificationSettingsService._();

  static const _channel =
      MethodChannel('com.walkinggoblins.archive/app_settings');

  /// 通知が無いとバックグラウンドのダウンロードが止まるプラットフォームか。
  static bool get backgroundDownloadsNeedNotifications => Platform.isAndroid;

  /// 同じ起動中に OS の許可ダイアログを出したか。
  /// 続けて何度も出すと煩わしいため、要求は起動ごとに 1 回にする。
  static bool _requestedThisLaunch = false;

  /// 通知が許可されていなければ OS の許可ダイアログを出し、
  /// その後も拒否されていて設定画面へ案内すべきかを返す。
  ///
  /// 許可の要求は iOS でも行う (完了通知を出すため)。ただし iOS は
  /// 通知が無くてもダウンロードが続くので、案内が必要なのは Android だけ。
  ///
  /// Android 13 以降の status() は「まだ一度も尋ねていない」場合も denied を返す
  /// (undetermined は返らない)。そのため以前の「未決定のときだけ要求する」
  /// 作りでは許可ダイアログが一度も出ず、進捗通知が表示されていなかった。
  /// 許可されていなければまず要求する。完全に拒否済みの場合は
  /// OS がダイアログを出さずにすぐ denied を返すので、そのときだけ
  /// 呼び出し側で設定画面へ案内する。
  static Future<bool> requestIfNotGranted() async {
    try {
      final permissions = bg.FileDownloader().permissions;
      var status = await permissions.status(bg.PermissionType.notifications);
      if (status == bg.PermissionStatus.granted) return false;
      if (!_requestedThisLaunch) {
        _requestedThisLaunch = true;
        status = await permissions.request(bg.PermissionType.notifications);
      }
      return backgroundDownloadsNeedNotifications &&
          status != bg.PermissionStatus.granted;
    } catch (_) {
      // 判定できないときは警告を出さない (誤って急かさないため)
      return false;
    }
  }

  /// 通知設定画面を開く。開けたら true。
  static Future<bool> openNotificationSettings() async {
    try {
      final ok =
          await _channel.invokeMethod<bool>('openNotificationSettings');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }
}
