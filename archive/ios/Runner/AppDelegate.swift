import Flutter
import UIKit
import google_mobile_ads

/// Scene ライフサイクル用の Delegate。
///
/// iOS 27 SDK でビルドしたアプリは UIScene を採用していないと起動時に
/// アサートで落ちる。Info.plist の UISceneDelegateClassName から参照される。
/// 中身は Flutter 既定の実装で足りるため空のままにする。
class SceneDelegate: FlutterSceneDelegate {}

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

    private let appGroupID      = "group.com.walkinggoblins.archive"
    private let pendingShareKey = "archive_pending_share"
    private let allListsKey     = "archive_all_lists"

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    /// エンジン生成時に呼ばれる。
    ///
    /// UIScene を採用すると AppDelegate は window を持たなくなるため、
    /// 以前のように window.rootViewController からメッセンジャーを取れない。
    /// エンジンの registrar から直接取得する。
    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

        // ネイティブ広告ファクトリ登録
        FLTGoogleMobileAdsPlugin.registerNativeAdFactory(
            engineBridge.pluginRegistry,
            factoryId: "listTile",
            nativeAdFactory: ListTileNativeAdFactory()
        )
        FLTGoogleMobileAdsPlugin.registerNativeAdFactory(
            engineBridge.pluginRegistry,
            factoryId: "gridCard",
            nativeAdFactory: GridCardNativeAdFactory()
        )

        do {
            let messenger = engineBridge.applicationRegistrar.messenger()
            let channel = FlutterMethodChannel(
                name: "com.walkinggoblins.archive/app_groups",
                binaryMessenger: messenger
            )
            channel.setMethodCallHandler { [weak self] call, result in
                self?.handleMethodCall(call, result: result)
            }

            // クリップボード判定（ペースト許可ダイアログを出さずにURL有無を確認）
            let clipboardChannel = FlutterMethodChannel(
                name: "com.walkinggoblins.archive/clipboard",
                binaryMessenger: messenger
            )
            clipboardChannel.setMethodCallHandler { call, result in
                if call.method == "check" {
                    let changeCount = UIPasteboard.general.changeCount
                    if #available(iOS 14.0, *) {
                        UIPasteboard.general.detectPatterns(for: [.probableWebURL]) { detectionResult in
                            let hasURL: Bool
                            switch detectionResult {
                            case .success(let patterns):
                                hasURL = patterns.contains(.probableWebURL)
                            case .failure:
                                hasURL = UIPasteboard.general.hasURLs
                            }
                            DispatchQueue.main.async {
                                result(["hasURL": hasURL, "changeCount": changeCount])
                            }
                        }
                    } else {
                        result(["hasURL": UIPasteboard.general.hasURLs, "changeCount": changeCount])
                    }
                } else {
                    result(FlutterMethodNotImplemented)
                }
            }

            // 通知設定画面を開く導線 (Android と同じチャネル名・メソッド名)。
            // iOS では個別の通知設定へ直接遷移できないため、アプリの設定画面を開く。
            let appSettingsChannel = FlutterMethodChannel(
                name: "com.walkinggoblins.archive/app_settings",
                binaryMessenger: messenger
            )
            appSettingsChannel.setMethodCallHandler { call, result in
                if call.method == "openNotificationSettings" {
                    guard let url = URL(string: UIApplication.openSettingsURLString) else {
                        result(false)
                        return
                    }
                    UIApplication.shared.open(url, options: [:]) { opened in
                        result(opened)
                    }
                } else {
                    result(FlutterMethodNotImplemented)
                }
            }

        }
    }

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let defaults = UserDefaults(suiteName: appGroupID) else {
            result(FlutterError(code: "APP_GROUPS_UNAVAILABLE", message: "App Groups が利用できません", details: nil))
            return
        }

        switch call.method {

        // pending share データを取得
        case "getPendingShare":
            result(defaults.string(forKey: pendingShareKey))

        // pending share データを削除
        case "clearPendingShare":
            defaults.removeObject(forKey: pendingShareKey)
            defaults.synchronize()
            result(nil)

        // Extension が読み取れるようにリスト一覧を App Groups に書き込む
        case "syncAllLists":
            guard let lists = call.arguments as? [String],
                  let data = try? JSONSerialization.data(withJSONObject: lists),
                  let jsonString = String(data: data, encoding: .utf8)
            else {
                result(FlutterError(code: "INVALID_ARGS", message: "引数が不正です", details: nil))
                return
            }
            defaults.set(jsonString, forKey: allListsKey)
            defaults.synchronize()
            result(nil)

        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
