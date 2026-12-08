// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class L10nJa extends L10n {
  L10nJa([String locale = 'ja']) : super(locale);

  @override
  String get app_title => 'ArchiVe';

  @override
  String get version => 'v2.0';

  @override
  String get critical => 'クリティカル';

  @override
  String get normal => 'ノーマル';

  @override
  String get maniac => 'マニアック';

  @override
  String get unrated => '未評価';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'キャンセル';

  @override
  String get back => '戻る';

  @override
  String get add => '追加';

  @override
  String get delete => '削除';

  @override
  String get save => '保存';

  @override
  String get reload => '再読み込み';

  @override
  String get all_item_list_name => '全てのアイテム';

  @override
  String get yes => 'はい';

  @override
  String get no => 'いいえ';

  @override
  String get clear => 'クリア';

  @override
  String get favorite => 'お気に入り';

  @override
  String get url => 'URL';

  @override
  String get title => 'タイトル';

  @override
  String get no_select => '選択なし';

  @override
  String get modify => '編集';

  @override
  String get close => '閉じる';

  @override
  String get skip => 'スキップ';

  @override
  String get save_limit_dialog_title => '保存数の上限に達しました。';

  @override
  String get save_limit_dialog_status_label => '保存済み';

  @override
  String get save_limit_dialog_premium_detail => 'プレミアムの詳細';

  @override
  String get save_limit_loading_ad => '広告を読み込み中です…';

  @override
  String get main_page_lists => 'リスト';

  @override
  String get main_page_search => '検索';

  @override
  String get main_page_browser => 'ブラウザ';

  @override
  String get browser_home_url_hint => 'URL を入力または検索';

  @override
  String get browser_home_history => '履歴';

  @override
  String get browser_home_history_empty => '履歴はまだありません';

  @override
  String get browser_home_history_clear => '履歴をクリア';

  @override
  String get browser_home_history_clear_confirm => '履歴を全て削除しますか？';

  @override
  String get browser_home_favorites => 'お気に入りサイト';

  @override
  String get browser_open_in_external => '外部ブラウザで開く';

  @override
  String get settings_page_feedback => 'ご意見・ご要望';

  @override
  String get feedback_page_description =>
      '不具合のご報告や「こんな機能がほしい」など、お気軽にお送りください。今後の改善に役立てます。';

  @override
  String get feedback_category_bug => '不具合';

  @override
  String get feedback_category_request => '要望';

  @override
  String get feedback_category_other => 'その他';

  @override
  String get feedback_message_hint => '内容を入力してください';

  @override
  String get feedback_message_label => '内容';

  @override
  String get feedback_contact_label => '返信先メールアドレス（任意）';

  @override
  String get feedback_contact_note => '返信が必要な場合のみご記入ください';

  @override
  String get feedback_info_note => 'アプリのバージョン・端末の種類（OS）・ご利用中のプランも一緒に送信されます。';

  @override
  String get feedback_send => '送信する';

  @override
  String get feedback_sent => 'ご意見ありがとうございました！いただいた内容はすべて開発者が確認します。';

  @override
  String get feedback_failed => '送信できませんでした。通信環境を確認して、もう一度お試しください。';

  @override
  String get feedback_too_many => '短時間に送信が続いたため、しばらくしてからお試しください。';

  @override
  String get browser_block_hijack => '外部サイトへの勝手な移動をブロック';

  @override
  String get browser_block_hijack_desc =>
      '透明な広告などをタップしたときに、別タブが開いたり別サイトへ飛ばされたりするのを防ぎます';

  @override
  String get browser_hijack_blocked => '外部サイトへの移動をブロックしました';

  @override
  String get browser_hijack_open => '開く';

  @override
  String get remove_ads_promo_message => '広告を非表示にするには？';

  @override
  String get remove_ads_promo_action => 'Premium';

  @override
  String get remove_ads_promo_feature => '広告を全て非表示にする';

  @override
  String remove_ads_promo_daily(String daily) {
    return '1日あたり約$dailyで、広告ゼロに';
  }

  @override
  String remove_ads_promo_plus(String price) {
    return '月$priceで広告なし＋保存数も無制限に';
  }

  @override
  String remove_ads_promo_simple(String price) {
    return '月$priceで、すべての広告を非表示に';
  }

  @override
  String get browser_open_in_external_failed => '外部ブラウザで開けませんでした';

  @override
  String get main_page_analytics => '統計';

  @override
  String get main_page_settings => '設定';

  @override
  String get main_page_update_info => 'アップデートのお知らせ';

  @override
  String get main_page_update_later => 'あとで';

  @override
  String get main_page_update_now => 'アップデート';

  @override
  String get list_page_home => 'ホーム';

  @override
  String get list_page_my_list => 'マイリスト';

  @override
  String get list_page_my_ranking => 'マイランキング';

  @override
  String get list_page_make_list => 'リストを作成';

  @override
  String get list_page_add_list => 'リストを追加';

  @override
  String get list_page_input_list_name => 'リスト名を入力';

  @override
  String get reset => 'リセット';

  @override
  String get list_page_rating_rename_title => '評価名を変更';

  @override
  String get list_page_reorder => '並べ替え';

  @override
  String get list_page_customize => 'ホームをカスタマイズ';

  @override
  String get home_widget_add_title => 'ウィジェットを追加';

  @override
  String get home_widget_open_tabs => '閲覧中のサイト';

  @override
  String get home_widget_open_tabs_desc => 'ブラウザで開いているページから1件を表示します';

  @override
  String get home_widget_open_tabs_empty => '開いているサイトはありません';

  @override
  String get home_widget_continue => '続きから見る';

  @override
  String get home_widget_continue_desc => '途中まで見た動画を続きから再生します';

  @override
  String get home_widget_continue_empty => '続きから見られる作品はありません';

  @override
  String get home_widget_random => 'ランダム1件';

  @override
  String get home_widget_random_desc => '保存済みアイテムから無作為に1件を表示します';

  @override
  String get home_widget_random_empty => '保存済みのアイテムがありません';

  @override
  String get home_widget_download => 'ダウンロード状況';

  @override
  String get home_widget_download_desc => '進行中のダウンロードの進捗を表示します';

  @override
  String get list_page_reorder_done => '完了';

  @override
  String get list_page_reorder_hint => 'ドラッグして順番を変更できます';

  @override
  String get list_page_all_item_fixed => '「全てのアイテム」は並べ替えできません';

  @override
  String list_page_save_count(int count, int limit) {
    return '保存 $count / $limit';
  }

  @override
  String get list_page_item_unit => '件';

  @override
  String list_page_item_count(int count) {
    return '$count件';
  }

  @override
  String get ranking_page_dragable => 'ドラッグして順番を変更できます';

  @override
  String get ranking_page_no_title => '（タイトルなし）';

  @override
  String get ranking_page_search_title => 'タイトルを検索';

  @override
  String get ranking_page_no_grid_item => '保存されたアイテムがありません';

  @override
  String get ranking_page_limit_error => '最大10個までしか追加できません';

  @override
  String get ranking_page_no_ranking_item => 'ランキングに作品がありません';

  @override
  String get ranking_page_no_ranking_item_description => '下の一覧から追加してください';

  @override
  String grid_page_item_count(Object length) {
    return '$length件';
  }

  @override
  String get grid_page_no_item => 'アイテムがありません';

  @override
  String get grid_page_add_item => '追加方法を選択してください';

  @override
  String get grid_page_by_web => 'Web検索で追加';

  @override
  String get grid_page_by_manual => 'URLから追加';

  @override
  String get grid_page_cant_load_image => '画像を読み込めません';

  @override
  String get grid_page_no_title => '（タイトルなし）';

  @override
  String get grid_page_url_unable => '有効なURLではありません';

  @override
  String get grid_page_sort_title => 'タイトル順';

  @override
  String get grid_page_sort_new => '追加が新しい順';

  @override
  String get grid_page_sort_old => '追加が古い順';

  @override
  String get grid_page_sort_count_asc => '視聴回数が多い順';

  @override
  String get grid_page_sort_count_desc => '視聴回数が少ない順';

  @override
  String get grid_page_sort_rating => '評価順';

  @override
  String get grid_page_sort_offline_first => 'オフライン優先';

  @override
  String get grid_page_sort_list_name => 'リスト名順';

  @override
  String get grid_page_sort_random => 'ランダム';

  @override
  String get grid_page_sort_by_cast => 'キャスト別';

  @override
  String get grid_page_sort_by_date => '追加日順';

  @override
  String grid_page_search_result_title(String query) {
    return '「$query」の検索結果';
  }

  @override
  String grid_page_sort_current(String label) {
    return '並び: $label';
  }

  @override
  String grid_page_items_selected_delete(Object count) {
    return '選択した$count件を削除しますか？';
  }

  @override
  String get grid_page_rating_guidance => '作品を評価するとここに表示されます';

  @override
  String get detail_page_url_empty => 'URLが未入力です。';

  @override
  String get detail_page_input_url => 'URLを入力してください。';

  @override
  String get detail_page_url_changed => 'URLが変更されました。';

  @override
  String get detail_page_url_changed_note =>
      'URLを変更すると別のアイテムとして保存されます。\n続行しますか？';

  @override
  String get detail_page_no_selected => '選択なし';

  @override
  String get detail_page_item_detail => '作品詳細';

  @override
  String get detail_page_delete => '削除';

  @override
  String get detail_page_access => 'ブラウザ';

  @override
  String get detail_page_modify => '編集';

  @override
  String get detail_page_share => '共有';

  @override
  String get detail_page_copied => 'コピーしました';

  @override
  String detail_page_saved_to(String listName) {
    return '$listName に保存';
  }

  @override
  String get detail_page_save => '保存';

  @override
  String get detail_page_thumbnail_placeholder => '保存するとサムネイルが表示されます';

  @override
  String get detail_page_add_image => 'サムネイル画像を追加★';

  @override
  String get detail_page_use_as_thumbnail => 'サムネにする';

  @override
  String get detail_page_thumbnail_active => 'サムネ設定中';

  @override
  String get detail_page_revert_thumbnail => '元に戻す';

  @override
  String get detail_page_revert_thumbnail_done => 'サムネイルを元に戻しました';

  @override
  String get detail_page_field_cleared => '入力を消去しました';

  @override
  String get detail_page_unsaved_title => '保存されていない変更があります';

  @override
  String get detail_page_unsaved_body => '編集した内容は保存されていません。破棄してこの画面を閉じますか？';

  @override
  String get detail_page_unsaved_discard => '破棄して閉じる';

  @override
  String get detail_page_open_in_app_browser_title => '元ページを開きますか？';

  @override
  String get detail_page_open_in_app_browser_body =>
      'この作品の元 URL をアプリ内ブラウザで開きます。';

  @override
  String get detail_page_set_as_thumbnail_title => 'この画像をサムネイルにしますか？';

  @override
  String get detail_page_set_as_thumbnail_body => '作品一覧やグリッド表示のサムネイルとして使われます。';

  @override
  String get detail_page_set_as_thumbnail_done => 'サムネイルを更新しました';

  @override
  String get detail_page_offline => 'オフライン';

  @override
  String get detail_page_offline_downloaded => 'オフライン保存済み';

  @override
  String get detail_page_offline_confirm_title => 'この作品をオフラインに保存しますか？';

  @override
  String get detail_page_offline_confirm_body =>
      '動画データをこの端末にダウンロードします。\n※あなたが権利を保有するか、権利者から許諾を得た動画のみ保存してください。';

  @override
  String get detail_page_offline_no_url => 'URL が入力されていません';

  @override
  String get detail_page_offline_started => 'ダウンロードを開始しました';

  @override
  String get detail_page_offline_probing => '利用可能な解像度を確認中…';

  @override
  String get detail_page_delete_offline_confirm =>
      'この作品のオフラインデータを削除しますか？\n（オンライン再生には影響しません）';

  @override
  String get detail_page_offline_deleted => 'オフラインデータを削除しました';

  @override
  String get consent_page_title => 'ご利用にあたって';

  @override
  String get consent_page_subtitle => '本アプリのご利用前に、以下をご確認の上ご同意ください。';

  @override
  String get consent_page_privacy_title => 'プライバシーポリシー';

  @override
  String get consent_page_privacy_body =>
      '本アプリは個人情報の適切な取り扱いに努めます。詳細は下記のポリシーをご確認ください。';

  @override
  String get consent_page_terms_title => '利用規約';

  @override
  String get consent_page_terms_body => '本アプリの利用に関する規約を必ずお読みください。';

  @override
  String get consent_page_ip_summary =>
      '本アプリはユーザーが入力したURLからのダウンロード・オフライン再生を提供する汎用ツールです。著作権および配信元の利用規約はユーザーの責任で遵守してください。';

  @override
  String get consent_page_agree_checkbox => '上記の内容をすべて理解し、同意します';

  @override
  String get consent_page_agree => '同意して開始';

  @override
  String get consent_page_read_more => '全文を読む';

  @override
  String get settings_page_ip_disclaimer => '知的財産権に関する免責事項';

  @override
  String get settings_page_ip_disclaimer_body =>
      '本アプリは、ユーザーが自身の判断で入力した動画URLからのダウンロードとオフライン再生機能を提供する汎用ツールです。特定のウェブサイトのコンテンツを取得することを目的としたものではありません。\n\nユーザーは、以下について自身の責任を負うものとします:\n・保存する動画コンテンツの著作権および配信元サイトの利用規約を遵守すること\n・保存したコンテンツを、私的使用の範囲 (著作権法第30条) を超えて複製・配布・公開・商用利用しないこと\n・第三者の著作権、肖像権、パブリシティ権、その他の権利を侵害しないこと\n・ダウンロード対象サイトの技術的保護手段を回避しないこと (著作権法第30条の2)\n\n本アプリの提供者は、ユーザーによる本アプリの利用に起因または関連して生じた著作権侵害、利用規約違反、その他一切の法的責任を負いません。\n\n疑義がある場合は、動画の著作権者または配信元にご確認の上、ご利用をお控えください。なお、本アプリはユーザーの入力に基づき動作するものであり、特定のサービスの推奨・提携を意味するものではありません。';

  @override
  String get detail_page_offline_not_direct_video =>
      'このURLは動画ファイルの直リンクではないため、オフライン保存できません。\n（YouTube等のページURLは対応していません。mp4/m4v/mov/webm/mkv 形式の直リンクをお使いください）';

  @override
  String get detail_page_offline_failed => 'ダウンロードに失敗しました';

  @override
  String get download_failed_but_saved => 'URLはブックマークに保存されました（動画本体は未ダウンロード）';

  @override
  String get download_cancel_confirm_title => 'ダウンロードを中断しますか？';

  @override
  String get download_cancel_confirm_body =>
      '進行中のダウンロードを中断してこのタスクを削除します。よろしいですか？';

  @override
  String get detail_page_offline_hls_not_supported =>
      'この動画はHLS形式(.m3u8)のためオフライン保存に対応していません。';

  @override
  String get browser_video_detected_chip => '動画を検出';

  @override
  String get browser_video_detected_sheet_title => '検出された動画';

  @override
  String get browser_video_detected_sheet_desc => 'ダウンロードしたい動画を選択してください。';

  @override
  String get browser_video_download => 'この動画をダウンロード';

  @override
  String get browser_video_download_started => 'ダウンロードを開始しました';

  @override
  String get browser_video_download_saved_first => '先に作品として保存してからダウンロードします';

  @override
  String get search_result_page_offline => 'オフライン保存';

  @override
  String get search_result_page_offline_desc =>
      'この作品を端末にダウンロードして、通信なしで再生できるようにします。';

  @override
  String get download_queue_title => 'ダウンロード';

  @override
  String get download_clear_finished => '完了分を消去';

  @override
  String get download_empty => '現在ダウンロードはありません';

  @override
  String get download_status_queued => '待機中';

  @override
  String get download_status_completed => '完了';

  @override
  String get download_status_failed => '失敗';

  @override
  String get download_cancel_all_confirm => '全てのダウンロードをキャンセルしますか？';

  @override
  String get download_status_canceled => 'キャンセル';

  @override
  String get download_premium_required_title => 'Premium 限定機能';

  @override
  String get download_premium_required_body =>
      'オフラインダウンロードは Premium 以上のプランでご利用いただけます。';

  @override
  String get detail_page_rate => '評価';

  @override
  String get detail_page_title => 'タイトル';

  @override
  String get detail_page_title_placeholder => 'タイトル';

  @override
  String get detail_page_cast_short => '出演';

  @override
  String get detail_page_genre_short => 'ジャンル';

  @override
  String get detail_page_series_short => 'シリーズ';

  @override
  String get detail_page_maker_short => 'メーカー';

  @override
  String get detail_page_label_short => 'レーベル';

  @override
  String get detail_page_cast => '出演 (#で複数入力)';

  @override
  String get detail_page_cast_placeholder => '#出演1 #出演2 ...';

  @override
  String get detail_page_genre => 'ジャンル (#で複数入力)';

  @override
  String get detail_page_genre_placeholder => '#ジャンル1 #ジャンル2 ...';

  @override
  String get detail_page_series => 'シリーズ (#で複数入力)';

  @override
  String get detail_page_series_placeholder => '#シリーズ1 #シリーズ2 ...';

  @override
  String get detail_page_label => 'レーベル (#で複数入力)';

  @override
  String get detail_page_label_placeholder => '#レーベル1 #レーベル2 ...';

  @override
  String get detail_page_maker => 'メーカー (#で複数入力)';

  @override
  String get detail_page_maker_placeholder => '#メーカー1 #メーカー2 ...';

  @override
  String get detail_page_paste_url => 'URLをペースト';

  @override
  String get detail_page_fetch_title => 'URLからタイトルを取得';

  @override
  String get detail_page_list => 'リスト';

  @override
  String get detail_page_memo => 'メモ';

  @override
  String get detail_page_fetch_title_fail => 'タイトルが見つかりませんでした。';

  @override
  String get detail_page_fetch_page_fail => 'ページ取得に失敗しました。';

  @override
  String get detail_page_ex => 'エラーが発生しました。';

  @override
  String get detail_page_delete_confirm01 => '削除しますか？';

  @override
  String get detail_page_delete_confirm02 => '削除後は復元できません。';

  @override
  String get detail_page_url_unable => '有効なURLではありません';

  @override
  String get detail_page_review_confirm01 => 'ArchiVeを気に入っていただけましたか？';

  @override
  String get detail_page_review_confirm02 => 'レビューでの応援が励みになります。';

  @override
  String get detail_page_review_contact_support => 'ご意見・不具合を報告';

  @override
  String get detail_page_review_later => 'あとで';

  @override
  String get detail_page_review_now => 'レビューを書く';

  @override
  String get detail_page_mail_subject => 'subject=ArchiVe ご意見・ご要望';

  @override
  String get detail_page_fetching_thumbnail => 'サムネイルを取得中...';

  @override
  String get search_page_cast => '出演';

  @override
  String get search_page_genre => 'ジャンル';

  @override
  String get search_page_series => 'シリーズ';

  @override
  String get search_page_label => 'レーベル';

  @override
  String get search_page_maker => 'メーカー';

  @override
  String get search_page_search => '検索';

  @override
  String get search_page_select_category => 'カテゴリを選択';

  @override
  String get search_page_more => 'もっと見る';

  @override
  String get search_page_fold => '折りたたむ';

  @override
  String get search_page_search_title => 'タイトルを検索';

  @override
  String get search_page_premium_title => '複数のタグを選択★';

  @override
  String get search_page_premium_description =>
      '複数のカテゴリを組み合わせた検索は\nプレミアムプラン限定の機能です。';

  @override
  String get search_page_segment_button_app => 'アプリ内';

  @override
  String get search_page_segment_button_web => 'Web';

  @override
  String get search_page_text_empty => '検索ワードを入力してください';

  @override
  String get search_page_web_title => 'Web検索';

  @override
  String get search_page_search_word => 'Web検索';

  @override
  String get search_page_hint_web_1 => '広告ブロック付きで快適に検索';

  @override
  String get search_page_hint_web_2 => '例: アニメ OP';

  @override
  String get search_page_hint_web_3 => 'アプリ内ブラウザでサクサク動画収集';

  @override
  String get search_page_hint_web_4 => '例: ライブ映像 2026';

  @override
  String get search_page_hint_web_5 => 'お気に入りサイトで深掘り';

  @override
  String get search_page_hint_web_6 => '例: 料理 簡単 レシピ';

  @override
  String get search_page_select_site => 'お気に入りサイト';

  @override
  String get search_page_select_site_help_title => 'サイトで絞る';

  @override
  String get search_page_select_site_help_description =>
      'サイトを絞って動画検索ができます。お気に入りの動画サイトを登録しておくと、そのサイト内のコンテンツだけを横断的に検索できます。下のリストからサイトを選択して検索ボタンをタップしてください。';

  @override
  String get search_page_open_site => 'サイトを開く';

  @override
  String get search_page_modify_favorite => 'お気に入りを編集';

  @override
  String get search_page_site_name => 'サイト名';

  @override
  String get search_page_input_all => 'すべて入力してください';

  @override
  String get search_page_add_favorite => 'お気に入りサイトを追加';

  @override
  String get search_page_random_loading => '今日のおすすめを選んでいます…';

  @override
  String get search_page_random_this => '今日のおすすめはこれ！';

  @override
  String get search_page_random_again => 'もう一度回す';

  @override
  String get search_result_page_site_saved => 'サイトを保存しました';

  @override
  String get search_result_page_saving_as_item => '作品を保存';

  @override
  String get search_result_page_saving_list => '保存先リスト';

  @override
  String get search_result_page_url_already_saved => 'このURLはすでに保存されています';

  @override
  String get search_result_page_url_already_saved_offline_prompt =>
      'この作品をオフライン用にダウンロードしますか？';

  @override
  String get search_result_page_url_already_saved_and_downloaded =>
      'この作品はすでに保存＆ダウンロード済みです';

  @override
  String get download_retry => 'リトライ';

  @override
  String get player_minimize => 'ミニプレイヤーに切り替え';

  @override
  String get player_close => '閉じる';

  @override
  String get player_speed => '再生速度';

  @override
  String player_speed_x(String v) {
    return '$v倍速';
  }

  @override
  String get player_speed_custom => 'カスタム';

  @override
  String get player_bookmarks => 'ブックマーク';

  @override
  String get player_bookmarks_empty => 'ブックマークはまだありません';

  @override
  String get browser_video_size => 'サイズ';

  @override
  String get browser_video_size_unknown => 'サイズ不明';

  @override
  String get browser_video_quality => '画質';

  @override
  String get browser_tab_max_reached => 'タブの上限に達しました。既存のタブを閉じてから新規タブを開いてください。';

  @override
  String get browser_tabs_title => 'タブ';

  @override
  String get browser_new_tab => '新しいタブ';

  @override
  String get offline_quality_title => 'オフライン画質';

  @override
  String get offline_quality_desc => 'ダウンロードする動画の画質を選択してください';

  @override
  String get offline_quality_none => 'オフラインダウンロードなし';

  @override
  String get offline_quality_audio_only => '音声のみ';

  @override
  String get download_notification_running => 'ダウンロード中';

  @override
  String get download_notification_complete => 'ダウンロード完了';

  @override
  String get download_notification_error => 'ダウンロードに失敗しました';

  @override
  String get download_notification_paused => '一時停止中';

  @override
  String get download_notification_permission_title => 'バックグラウンド継続に通知が必要です';

  @override
  String get download_notification_permission_body =>
      '通知が許可されていないため、アプリを離れるとダウンロードが中断されます（特にモバイル通信時）。設定で通知を有効にしてください。';

  @override
  String get search_result_page_has_saved => '作品を保存しました';

  @override
  String search_result_page_delete_site(Object siteName) {
    return '「$siteName」をお気に入りから削除しますか？';
  }

  @override
  String get search_result_page_new_list => '新規リスト';

  @override
  String get search_result_page_input_list_name => 'リスト名を入力';

  @override
  String get search_result_page_list_already_exists => '同じ名前のリストが既にあります';

  @override
  String get search_result_page_history => '履歴';

  @override
  String get search_result_page_ad_remainder01 => '次の保存後に広告が表示されます';

  @override
  String get search_result_page_ad_remainder02 => '広告を表示します';

  @override
  String get analytics => '統計';

  @override
  String get analytics_page_summary => '概要';

  @override
  String analytics_page_item_count(Object totalWorks) {
    return '保存数: $totalWorks';
  }

  @override
  String get analytics_page_recent_additions => '最近追加した作品';

  @override
  String analytics_page_piechart_others(Object percent) {
    return 'その他\n$percent%';
  }

  @override
  String get analytics_page_view_count_top5 => '視聴回数 TOP5';

  @override
  String get analytics_page_no_view_records_title => 'まだ視聴記録がありません';

  @override
  String get analytics_page_no_view_records_hint => '作品詳細で視聴回数を記録すると表示されます';

  @override
  String get analytics_page_no_data => 'データがありません';

  @override
  String get analytics_page_evaluation => '評価';

  @override
  String get analytics_page_cast => '出演';

  @override
  String get analytics_page_genre => 'ジャンル';

  @override
  String get analytics_page_series => 'シリーズ';

  @override
  String get analytics_page_label => 'レーベル';

  @override
  String get analytics_page_maker => 'メーカー';

  @override
  String get analytics_page_premium_title => '統計機能★';

  @override
  String get analytics_page_premium_description =>
      'ArchiVeプレミアムでは統計機能を利用できます。\n機能を使うにはアップグレードしてください。';

  @override
  String get analytics_page_premium_button => 'プレミアムの詳細をみる';

  @override
  String analytics_page_list_value(Object entry, Object percent) {
    return '$percent% ($entry件)';
  }

  @override
  String get analytics_page_count => '(回)';

  @override
  String analytics_page_toolchip_count(Object rod) {
    return '$rod回';
  }

  @override
  String get analytics_page_no_title => 'タイトルなし';

  @override
  String get analytics_page_item_count_top5 => 'アイテム数 TOP5';

  @override
  String get analytics_page_kpi_saved_count => '保存数';

  @override
  String get analytics_page_kpi_total_view_count => '総視聴回数';

  @override
  String get analytics_page_kpi_rating_rate => '評価率';

  @override
  String get analytics_page_most_watched => '最多視聴';

  @override
  String analytics_page_view_times(Object count) {
    return '$count回 視聴';
  }

  @override
  String analytics_page_total_view_subtitle(Object count) {
    return '総視聴回数: $count回';
  }

  @override
  String analytics_page_rated_subtitle(Object ratedCount, Object total) {
    return '評価済み $ratedCount / $total件';
  }

  @override
  String get analytics_page_unit_items => '件';

  @override
  String analytics_page_ranked_row_stat(Object count, Object percent) {
    return '$percent%  $count件';
  }

  @override
  String analytics_page_times_unit(Object count) {
    return '$count回';
  }

  @override
  String get analytics_page_view_count_by_rating => '評価別 視聴回数';

  @override
  String get analytics_page_saved_by_list => 'リスト別保存数';

  @override
  String analytics_page_list_count_subtitle(Object count) {
    return '$countリスト';
  }

  @override
  String analytics_page_type_count_subtitle(Object count) {
    return '$count種類';
  }

  @override
  String get settings => '設定';

  @override
  String get settings_page_dark_mode => 'ダークモード';

  @override
  String get settings_page_theme_color => 'テーマカラー';

  @override
  String get settings_page_theme_color_orange => 'オレンジ';

  @override
  String get settings_page_theme_color_random => 'ランダム';

  @override
  String get settings_page_theme_color_green => 'グリーン';

  @override
  String get settings_page_theme_color_blue => 'ブルー';

  @override
  String get settings_page_theme_color_white => 'ホワイト';

  @override
  String get settings_page_theme_color_red => 'レッド';

  @override
  String get settings_page_theme_color_yellow => 'イエロー';

  @override
  String get settings_page_thumbnail_visibility => 'リスト画像の表示/非表示';

  @override
  String get settings_page_save_status => 'アイテム数';

  @override
  String get settings_page_offline_videos => 'オフライン動画';

  @override
  String get settings_page_offline_total_size => 'オフライン動画の総容量';

  @override
  String get settings_page_save_count => 'ブックマーク';

  @override
  String get settings_page_watch_count => '本日の視聴回数';

  @override
  String settings_page_watch_ad_today(Object watchedAdsToday) {
    return '$watchedAdsToday / 5 回';
  }

  @override
  String get settings_page_watch_ad => '広告を見て +1 枠';

  @override
  String settings_page_watch_ad_with_count(int watched, int limit) {
    return '広告を見て +1 枠 (本日: $watched / $limit 回)';
  }

  @override
  String get settings_page_ad_limit_reached => '本日の広告視聴上限に達しました';

  @override
  String get settings_page_already_purchased => '既に購入済みです。';

  @override
  String get settings_page_premium => 'ArchiVe プレミアム';

  @override
  String get settings_page_app_version => 'アプリバージョン';

  @override
  String get settings_page_plivacy_policy => 'プライバシーポリシー';

  @override
  String get settings_page_disable_link => 'リンクを開けませんでした';

  @override
  String get settings_page_terms => '利用規約（Apple標準EULA）';

  @override
  String get settings_page_save_count_increased => '保存枠が +1 されました';

  @override
  String get setting_page_unlimited => '無制限';

  @override
  String view_counter_view_count(Object viewCount) {
    return '視聴 $viewCount';
  }

  @override
  String get random_image_no_image => '画像を読み込めません';

  @override
  String get random_image_change_list_name => 'リスト名を変更';

  @override
  String get random_image_change_list_name_dialog => 'リスト名を変更';

  @override
  String get random_image_change_list_name_hint => 'リスト名を入力';

  @override
  String get random_image_change_list_name_confirm => '変更';

  @override
  String get random_image_delete_list => 'リストを削除';

  @override
  String get random_image_delete_list_dialog => 'このリストを削除しますか？';

  @override
  String get random_image_delete_list_dialog_description => 'リスト内のアイテムも削除されます。';

  @override
  String get random_image_delete_list_confirm => '削除';

  @override
  String get premium_detail_premium_title => 'ArchiVe Premium';

  @override
  String get premium_detail_premium_item01 => '保存数無制限';

  @override
  String get premium_detail_premium_item01_desc =>
      '無料プランの上限を撤廃。数千件のコレクションも快適に管理できます';

  @override
  String get premium_detail_premium_item02 => 'ゴールドテーマ';

  @override
  String get premium_detail_premium_item02_desc =>
      '通常のカラーに加え、Premium限定のゴールド系配色をアプリ全体に適用';

  @override
  String get premium_detail_premium_item03 => '画像を自由に追加・サムネ変更';

  @override
  String get premium_detail_premium_item03_desc =>
      '作品ごとに参考画像を追加し、任意の画像をグリッドのサムネイルに設定可能';

  @override
  String get premium_detail_premium_item04 => '複数タグで素早く検索';

  @override
  String get premium_detail_premium_item04_desc =>
      '出演者・ジャンル・シリーズ等を組み合わせて絞り込み検索';

  @override
  String get premium_detail_premium_item05 => '統計・分析機能';

  @override
  String get premium_detail_premium_item05_desc =>
      '評価分布、視聴回数TOP5、出演者/タグ別ランキングをグラフで可視化';

  @override
  String get premium_detail_premium_item06 => '広告を完全に非表示';

  @override
  String get premium_detail_premium_item06_desc =>
      '動画保存時や視聴中に表示される広告を全て非表示にして、集中できるUXに';

  @override
  String get premium_detail_premium_item07 => '高度な動画プレイヤー';

  @override
  String get premium_detail_premium_item07_desc =>
      'A-Bループ・ブックマーク・音声のみ再生・スリープタイマーで、見たい場面を快適に';

  @override
  String get unlock_sheet_title => '使えるようになった機能';

  @override
  String get unlock_sheet_hint => 'マークの付いた場所から、さっそく試せます';

  @override
  String get premium_detail_note => '3日間の無料トライアル後、自動的に課金されます。\nいつでもキャンセルできます。';

  @override
  String get premium_detail_restore_not_found => '購入履歴が見つかりませんでした';

  @override
  String get premium_detail_free_trial_badge => '3日間無料';

  @override
  String get premium_detail_start_trial => '3日間無料で開始';

  @override
  String premium_detail_price_after_trial(Object price) {
    return 'その後 $price / 月';
  }

  @override
  String get premium_detail_restore_button => '購入を復元';

  @override
  String get premium_detail_purchase_complete => 'プレミアムを購入しました！';

  @override
  String get premium_detail_restart_message => 'プレミアム機能が有効になりました。\nアプリを再起動します。';

  @override
  String get tutorial => 'チュートリアル';

  @override
  String get tutorial_01 => 'まずはリストを作成しましょう。';

  @override
  String get tutorial_02 => '作ったリストを開きましょう。';

  @override
  String get tutorial_03 => '＋ボタンから作品を追加しましょう';

  @override
  String get tutorial_04 => 'まずは動画や作品のURLを入力します。';

  @override
  String get tutorial_05 => 'このボタンでタイトルを自動取得できます。';

  @override
  String get tutorial_06 => '最後に保存してリストに追加しましょう。';

  @override
  String get start_tutorial_dialog => 'チュートリアルを\n再表示しますか？';

  @override
  String get start_tutorial_dialog_description => 'リスト作成からの手順をもう一度表示します。';

  @override
  String get completed_tutorial => 'チュートリアル完了！\nお疲れ様でした。';

  @override
  String get tutorial_list_name => 'あとで見る';

  @override
  String get tutorial_slide_title_01 => 'ダウンロード不要の\n動画管理アプリ';

  @override
  String get tutorial_slide_dict_01 => '容量を使わず好きなだけ動画を収集';

  @override
  String get tutorial_slide_image_01 => 'assets/tutorial/japanese01.png';

  @override
  String get tutorial_slide_title_02 => '【簡単2ステップ】\n①URLをコピー';

  @override
  String get tutorial_slide_dict_02 => '動画サイトの共有リンクやブラウザのURLをコピー';

  @override
  String get tutorial_slide_image_02 => 'assets/tutorial/japanese02.png';

  @override
  String get tutorial_slide_title_03 => '【簡単2ステップ】\n②コピーしたURLを保存';

  @override
  String get tutorial_slide_dict_03 => '貼るだけで登録\n評価・タグ・メモも追加可能';

  @override
  String get tutorial_slide_image_03 => 'assets/tutorial/japanese03.png';

  @override
  String get tutorial_slide_title_04 => 'アプリ内検索';

  @override
  String get tutorial_slide_dict_04 => '保存した動画がタイトル・タグですぐ見つかる。';

  @override
  String get tutorial_slide_image_04 => 'assets/tutorial/japanese04.png';

  @override
  String get tutorial_slide_title_05 => 'ウェブ検索';

  @override
  String get tutorial_slide_dict_05 => 'アプリ内ブラウザで、探してすぐに保存';

  @override
  String get tutorial_slide_image_05 => 'assets/tutorial/japanese05.png';

  @override
  String get tutorial_slide_title_06 => '可能性は無限大';

  @override
  String get tutorial_slide_dict_06 => '自分だけの動画コレクションを作ろう！';

  @override
  String get tutorial_slide_image_06 => 'assets/tutorial/japanese06.png';

  @override
  String get tutorial_slide_next => '次へ';

  @override
  String get tutorial_slide_start => '開始する';

  @override
  String get share_saved => '共有から保存しました';

  @override
  String get share_already_saved => 'このURLはすでに保存されています';

  @override
  String get community_tags_consent_title => '「みんなのタグ」に協力しますか？';

  @override
  String get community_tags_consent_body =>
      '保存した作品の URL・タイトル・タグ（出演者・ジャンル・シリーズ・レーベル・メーカー）を匿名で集計し、タグ提案に役立てます。あなたにも、他の人が同じ作品や似た作品に付けたタグが提案されるようになります。\n\n・メモ・評価・リスト名は送りません\n・3人以上が付けたタグだけが提案に使われます\n・設定からいつでもやめられます（やめると、送ったタグは集計から取り除きます）';

  @override
  String get community_tags_consent_accept => '協力する';

  @override
  String get community_tags_consent_decline => '協力しない';

  @override
  String get settings_page_community_tags => '「みんなのタグ」に協力';

  @override
  String get settings_page_community_tags_desc => '作品のタグを匿名で共有して、タグ提案の精度を上げます';

  @override
  String get detail_page_ai_from_community => 'みんなのタグ';

  @override
  String get duplicate_url_title => 'すでに保存されています';

  @override
  String get duplicate_url_message => 'このURLの作品はすでに保存されています。上書きしますか？';

  @override
  String get duplicate_url_overwrite => '上書きする';

  @override
  String get duplicate_url_overwritten => '上書きしました';

  @override
  String get share_dialog_title => 'ArchiVe に保存';

  @override
  String get share_list_section => '保存先リスト';

  @override
  String get share_title_hint => 'タイトルを入力';

  @override
  String get clipboard_dialog_title => 'クリップボードのURLを追加しますか？';

  @override
  String get ranking_page_add_item => 'アイテムを追加';

  @override
  String get search_page_url_cant_open => 'このURLは開けません';

  @override
  String get premium_detail_plan_monthly => '月額プラン';

  @override
  String get premium_detail_plan_annual => '年額プラン';

  @override
  String get premium_detail_best_value => 'お得';

  @override
  String premium_detail_save_percent(String percent) {
    return '$percent% OFF';
  }

  @override
  String get premium_detail_per_month => '/月';

  @override
  String get premium_detail_per_year => '/年';

  @override
  String premium_detail_price_after_trial_yearly(String price) {
    return 'その後 $price / 年';
  }

  @override
  String get settings_page_free_plan => '無料プラン';

  @override
  String get settings_page_current_plan => '現在のプラン';

  @override
  String get settings_page_premium_details_link => '保存数上限の解放、その他の詳細はこちら';

  @override
  String get settings_page_section_appearance => '外観';

  @override
  String get settings_page_section_about => 'アプリについて';

  @override
  String get settings_page_section_legal => '法的情報';

  @override
  String get settings_page_period_monthly => '月額';

  @override
  String get settings_page_period_annual => '年額';

  @override
  String get settings_page_theme_color_pink => 'ピンク';

  @override
  String get settings_page_theme_color_purple => 'パープル';

  @override
  String get settings_page_theme_color_teal => 'ティール';

  @override
  String get login_page_title => 'サインイン';

  @override
  String get login_page_description => 'ArchiVe Pro の機能を使うには、サインインしてください。';

  @override
  String get login_with_apple => 'Appleでサインイン';

  @override
  String get login_with_google => 'Googleでサインイン';

  @override
  String get login_failed => 'サインインに失敗しました';

  @override
  String get logout => 'サインアウト';

  @override
  String get logout_confirm => 'サインアウトしますか？';

  @override
  String get settings_page_section_account => 'アカウント';

  @override
  String get settings_page_not_signed_in => 'サインインしていません';

  @override
  String get pro_detail_title => 'ArchiVe Pro';

  @override
  String get pro_detail_subtitle => 'プレミアム全機能に加えて、以下が利用可能';

  @override
  String get pro_detail_feature_all_premium => 'プレミアムプランの全機能';

  @override
  String get pro_detail_feature_all_premium_desc =>
      'プレミアムの機能 (保存数無制限、統計、複数タグ検索、広告非表示、ゴールドテーマ 等) をすべて含みます';

  @override
  String get pro_detail_feature_cloud_sync => 'クラウド同期';

  @override
  String get pro_detail_feature_cloud_sync_desc =>
      'クラウド経由で複数端末間のコレクションを自動同期。機種変更もそのまま';

  @override
  String get pro_detail_feature_ai_tagging => 'タグ提案';

  @override
  String get pro_detail_feature_ai_tagging_desc =>
      'URL・タイトルから AI がジャンル・出演者・シリーズ等を提案。みんなのタグも参考にします（回数無制限）';

  @override
  String get pro_detail_feature_ai_recommend => 'AIおすすめキーワード';

  @override
  String get pro_detail_feature_ai_recommend_desc =>
      'あなたのライブラリ傾向から次に探すべきキーワードをAIがレコメンド';

  @override
  String get pro_detail_feature_monthly_report => 'AI月次レポート';

  @override
  String get pro_detail_feature_monthly_report_desc =>
      '前月の視聴傾向・お気に入り傾向をAIが要約したレポートを毎月生成';

  @override
  String get pro_detail_feature_public_sharing => '公開リスト共有';

  @override
  String get pro_detail_feature_public_sharing_desc =>
      'お気に入りリストをURLで他ユーザーに共有できる機能';

  @override
  String get pro_detail_feature_theme_teal => 'ティールテーマ';

  @override
  String get pro_detail_feature_theme_teal_desc =>
      'Pro限定のティール系カラースキームをアプリ全体に適用';

  @override
  String get plans_page_title => 'プラン';

  @override
  String get plans_page_current_badge => '現在';

  @override
  String get plans_page_includes_premium => 'Premium全機能を含む';

  @override
  String get detail_page_ai_suggest => 'タグ提案';

  @override
  String get detail_page_ai_suggest_dialog_title => 'タグ提案';

  @override
  String get detail_page_ai_suggest_dialog_hint =>
      'おすすめのタグはこちらです！適用するタグを選択してください。';

  @override
  String get detail_page_ai_apply => '適用';

  @override
  String get detail_page_ai_no_suggestions => '提案タグはありませんでした';

  @override
  String get detail_page_ai_from_library => '既存のタグから';

  @override
  String get detail_page_ai_daily_limit_title => '本日のタグ提案の上限に達しました';

  @override
  String get detail_page_ai_daily_limit_body =>
      'タグ提案は無料版 / Premium プランで 1 日 1 回までご利用いただけます。\nPro プランなら無制限に使えます。';

  @override
  String get detail_page_ai_upgrade_pro => 'Pro プランを見る';

  @override
  String get detail_page_ai_loading => 'タグを提案中...';

  @override
  String get detail_page_ai_error => 'タグ提案エラー';

  @override
  String get share_title => 'リストを共有';

  @override
  String get share_loading => '共有中...';

  @override
  String get share_url_label => '共有URL';

  @override
  String get share_copy => 'コピー';

  @override
  String get share_copied => 'コピーしました';

  @override
  String get share_unshare => '共有を解除';

  @override
  String get share_unshare_confirm => 'このリストの共有を解除しますか？';

  @override
  String get share_create_action => 'このリストを共有する';

  @override
  String get share_error => '共有エラー';

  @override
  String get share_open_url => '共有URLを開く';

  @override
  String get share_description => '共有URLをこのリストの内容を誰でも閲覧できます（読み取り専用）';

  @override
  String get share_limit_notice => '最大200件まで共有されます';

  @override
  String get analytics_monthly_report_title => 'AIサマリー';

  @override
  String get analytics_monthly_report_show => 'AI月次レポートを表示';

  @override
  String analytics_monthly_report_subtitle(int days) {
    return '直近$days日のまとめ';
  }

  @override
  String get analytics_monthly_report_generate => 'まとめを生成';

  @override
  String get analytics_monthly_report_regenerate => '再生成';

  @override
  String get analytics_monthly_report_loading => 'AIが分析しています...';

  @override
  String get analytics_monthly_report_empty => 'ボタンを押すと、今月のアーカイブ活動を AI が要約します。';

  @override
  String get analytics_monthly_report_error => 'レポート生成エラー';

  @override
  String get analytics_monthly_report_cached => 'キャッシュから表示';

  @override
  String get search_result_loading => '読み込み中';

  @override
  String get grid_page_move_action => '移動';

  @override
  String get grid_page_move_to_list_title => '移動先のリストを選択';

  @override
  String get grid_page_move_done => '件を移動しました';

  @override
  String get undo => '取り消し';

  @override
  String get settings_page_theme_color_gold => 'ゴールド';

  @override
  String get plans_page_premium_short => 'プレミアム';

  @override
  String get plans_page_pro_short => 'Pro';

  @override
  String subscription_prompt_body(String planName, String feature) {
    return '$planNameプランでは$featureができます。';
  }

  @override
  String subscription_prompt_question(String planName) {
    return '$planNameプランの詳細を確認しますか？';
  }

  @override
  String subscription_prompt_confirm(String planName) {
    return '$planNameの詳細を見る';
  }

  @override
  String get purchase_feature_custom_thumbnail => 'サムネイル画像の追加・変更';

  @override
  String get purchase_feature_analytics => '統計・分析機能の利用';

  @override
  String get purchase_feature_player_extras => '動画プレイヤーの音量調整・スリープタイマー利用';

  @override
  String get purchase_feature_save_limit => '保存数上限の解除';

  @override
  String get purchase_feature_theme_gold => 'ゴールドテーマカラーの適用';

  @override
  String get purchase_feature_theme_teal => 'ティールテーマカラーの適用';

  @override
  String get purchase_feature_cloud_backup => 'クラウドへのバックアップ';

  @override
  String get purchase_feature_cloud_restore => 'バックアップからの復元';

  @override
  String get purchase_feature_public_sharing => '作品リストの共有・公開';

  @override
  String get purchase_feature_ai_monthly_report => 'AI月次レポートの生成';

  @override
  String get purchase_feature_ai_recommend => 'AIおすすめキーワードの生成';

  @override
  String get purchase_feature_ai_tagging_unlimited => 'タグ提案の回数無制限利用';

  @override
  String get purchase_feature_multi_tag_search => '複数タグを組み合わせた絞り込み検索';

  @override
  String get plans_page_free_short => '無料';

  @override
  String get plans_page_free_price => '¥0';

  @override
  String get plans_page_free_item01 => '100件まで保存可能';

  @override
  String get plans_page_free_item02 => '広告視聴で5枠/日 拡張可能';

  @override
  String get plans_page_free_item03 => '単一のタグで検索';

  @override
  String get plans_page_free_item04 => '広告表示';

  @override
  String get share_pro_required_title => 'Pro プラン限定機能';

  @override
  String get share_pro_required_description => '公開リスト共有はProプランの購入が必要です。';

  @override
  String get share_pro_required_action => 'Proプランを見る';

  @override
  String get pro_locked_badge => 'Pro限定';

  @override
  String get pro_locked_unlock => 'Proで解除';

  @override
  String get apple_signin_warning_title => 'Apple アカウントでサインインしますか？';

  @override
  String get apple_signin_warning_description =>
      'Apple アカウントは Android 端末ではサインインできず、データを共有できません。複数端末で共有する場合は Google アカウントをお勧めします。';

  @override
  String get apple_signin_warning_continue => 'Apple で続行';

  @override
  String get login_page_android_migration_note =>
      'iPhone から Android へ機種変更する予定がある場合は、Google でサインインしてください。Apple アカウントは Android ではサインインできず、バックアップを復元できません。';

  @override
  String get settings_page_manage_subscription => 'サブスクリプションを管理';

  @override
  String get search_page_ai_recommend_title => 'AIおすすめ';

  @override
  String get search_page_ai_recommend_subtitle => 'ライブラリ傾向から関連キーワードを提案';

  @override
  String get search_page_ai_recommend_generate => 'おすすめを取得';

  @override
  String get search_page_ai_recommend_refresh => '再生成';

  @override
  String get search_page_ai_recommend_loading => 'AIが分析しています...';

  @override
  String get search_page_ai_recommend_error => 'おすすめ取得エラー';

  @override
  String get search_page_ai_recommend_empty =>
      '保存したアイテムが少ないため提案できません。アイテムを追加してから再度お試しください。';

  @override
  String get search_page_ai_recommend_intro =>
      'ボタンを押すと、保存ライブラリの傾向から関連キーワードをAIが提案します。';

  @override
  String get tutorial_tips_title => '作品を追加する方法は他にもあります';

  @override
  String get tutorial_tips_share_title => '端末の共有機能から追加';

  @override
  String get tutorial_tips_share_desc =>
      '他のアプリの共有メニューから ArchiVe を選ぶと、見ているページをそのまま保存できます。（端末により使用できない場合があります）';

  @override
  String get tutorial_tips_browser_title => 'ブラウザの保存ボタンから追加';

  @override
  String get tutorial_tips_browser_desc =>
      'アプリ内のブラウザで見つけた動画は、保存ボタンを押すだけでリストに集められます。';

  @override
  String get tutorial_tips_footer => 'ぜひ活用してみてください！';

  @override
  String get tutorial_tips_start => 'はじめる';

  @override
  String get settings_page_display_names => '評価名・タグ名の変更';

  @override
  String get settings_page_display_names_desc => '空欄にすると既定の名前に戻ります。';

  @override
  String settings_page_rating_name_n(int n) {
    return '評価$n';
  }

  @override
  String settings_page_tag_name_n(int n) {
    return 'タグ$n';
  }

  @override
  String get settings_page_display_names_saved => '表示名を保存しました';

  @override
  String detail_page_tag_multi(String name) {
    return '$name (#で複数入力)';
  }

  @override
  String detail_page_tag_placeholder(String name) {
    return '#${name}1 #${name}2 ...';
  }

  @override
  String get home_widget_remove => '取り外す';

  @override
  String get pro_detail_purchase_complete => 'Pro を購入しました！';

  @override
  String get pro_detail_restart_message => 'Pro の機能が有効になりました。\nアプリを再起動します。';
}
