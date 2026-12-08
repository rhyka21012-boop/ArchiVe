// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class L10nEn extends L10n {
  L10nEn([String locale = 'en']) : super(locale);

  @override
  String get app_title => 'ArchiVe';

  @override
  String get version => 'v2.0';

  @override
  String get critical => 'Critical';

  @override
  String get normal => 'Normal';

  @override
  String get maniac => 'Maniac';

  @override
  String get unrated => 'Unrated';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get back => 'Back';

  @override
  String get add => 'Add';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get reload => 'Reload';

  @override
  String get all_item_list_name => 'All Items';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get clear => 'Clear';

  @override
  String get favorite => 'Favorite';

  @override
  String get url => 'URL';

  @override
  String get title => 'Title';

  @override
  String get no_select => 'None';

  @override
  String get modify => 'Modify';

  @override
  String get close => 'Close';

  @override
  String get skip => 'Skip';

  @override
  String get save_limit_dialog_title => 'Save limit reached';

  @override
  String get save_limit_dialog_status_label => 'Saved';

  @override
  String get save_limit_dialog_premium_detail => 'View Premium details';

  @override
  String get save_limit_loading_ad => 'Loading ad...';

  @override
  String get main_page_lists => 'Lists';

  @override
  String get main_page_search => 'Search';

  @override
  String get main_page_browser => 'Browser';

  @override
  String get browser_home_url_hint => 'Enter URL or search';

  @override
  String get browser_home_history => 'History';

  @override
  String get browser_home_history_empty => 'No history yet';

  @override
  String get browser_home_history_clear => 'Clear';

  @override
  String get browser_home_history_clear_confirm =>
      'Clear all browsing history?';

  @override
  String get browser_home_favorites => 'Favorite sites';

  @override
  String get browser_open_in_external => 'Open in external browser';

  @override
  String get settings_page_feedback => 'Feedback & Requests';

  @override
  String get feedback_page_description =>
      'Report a bug or tell us about a feature you\'d like. We read everything and use it to improve the app.';

  @override
  String get feedback_category_bug => 'Bug';

  @override
  String get feedback_category_request => 'Request';

  @override
  String get feedback_category_other => 'Other';

  @override
  String get feedback_message_hint => 'Write your message';

  @override
  String get feedback_message_label => 'Message';

  @override
  String get feedback_contact_label => 'Reply email (optional)';

  @override
  String get feedback_contact_note => 'Only needed if you\'d like a reply';

  @override
  String get feedback_info_note =>
      'Your app version, device OS and current plan are sent along with your message.';

  @override
  String get feedback_send => 'Send';

  @override
  String get feedback_sent =>
      'Thank you for your feedback! The developer reads every message.';

  @override
  String get feedback_failed =>
      'Couldn\'t send. Please check your connection and try again.';

  @override
  String get feedback_too_many =>
      'You\'ve sent several messages in a short time. Please try again later.';

  @override
  String get browser_block_hijack => 'Block unwanted redirects';

  @override
  String get browser_block_hijack_desc =>
      'Stops invisible ads from opening new tabs or sending you to other sites when you tap';

  @override
  String get browser_hijack_blocked => 'Blocked a redirect to an external site';

  @override
  String get browser_hijack_open => 'Open';

  @override
  String get remove_ads_promo_message => 'Want to remove ads?';

  @override
  String get remove_ads_promo_action => 'Premium';

  @override
  String get remove_ads_promo_feature => 'hide all ads';

  @override
  String remove_ads_promo_daily(String daily) {
    return 'Go ad-free for about $daily a day';
  }

  @override
  String remove_ads_promo_plus(String price) {
    return 'No ads + unlimited saves for $price/month';
  }

  @override
  String remove_ads_promo_simple(String price) {
    return 'Hide all ads for $price/month';
  }

  @override
  String get browser_open_in_external_failed =>
      'Could not open in external browser';

  @override
  String get main_page_analytics => 'Analytics';

  @override
  String get main_page_settings => 'Settings';

  @override
  String get main_page_update_info => 'Update Notice';

  @override
  String get main_page_update_later => 'Later';

  @override
  String get main_page_update_now => 'Update';

  @override
  String get list_page_home => 'Home';

  @override
  String get list_page_my_list => 'My Lists';

  @override
  String get list_page_my_ranking => 'My Rankings';

  @override
  String get list_page_make_list => 'Create List';

  @override
  String get list_page_add_list => 'Add List';

  @override
  String get list_page_input_list_name => 'Enter list name';

  @override
  String get reset => 'Reset';

  @override
  String get list_page_rating_rename_title => 'Rename rating';

  @override
  String get list_page_reorder => 'Reorder';

  @override
  String get list_page_customize => 'Customize home';

  @override
  String get home_widget_add_title => 'Add widget';

  @override
  String get home_widget_open_tabs => 'Sites you\'re browsing';

  @override
  String get home_widget_open_tabs_desc =>
      'Shows one of the pages open in your browser';

  @override
  String get home_widget_open_tabs_empty => 'No open sites';

  @override
  String get home_widget_continue => 'Continue watching';

  @override
  String get home_widget_continue_desc => 'Resume a video you partly watched';

  @override
  String get home_widget_continue_empty => 'Nothing to continue watching';

  @override
  String get home_widget_random => 'Random pick';

  @override
  String get home_widget_random_desc => 'Shows one saved item at random';

  @override
  String get home_widget_random_empty => 'No saved items yet';

  @override
  String get home_widget_download => 'Downloads';

  @override
  String get home_widget_download_desc => 'Shows progress of ongoing downloads';

  @override
  String get list_page_reorder_done => 'Done';

  @override
  String get list_page_reorder_hint => 'Drag to change the order';

  @override
  String get list_page_all_item_fixed => '\"All items\" cannot be reordered';

  @override
  String list_page_save_count(int count, int limit) {
    return 'Saved $count / $limit';
  }

  @override
  String get list_page_item_unit => ' items';

  @override
  String list_page_item_count(int count) {
    return '$count items';
  }

  @override
  String get ranking_page_dragable => 'Drag to reorder';

  @override
  String get ranking_page_no_title => '(No title)';

  @override
  String get ranking_page_search_title => 'Search title';

  @override
  String get ranking_page_no_grid_item => 'No saved items';

  @override
  String get ranking_page_limit_error => 'You can add up to 10 items only';

  @override
  String get ranking_page_no_ranking_item => 'No items in ranking';

  @override
  String get ranking_page_no_ranking_item_description =>
      'Please add items from the list below';

  @override
  String grid_page_item_count(Object length) {
    return '$length items';
  }

  @override
  String get grid_page_no_item => 'No items';

  @override
  String get grid_page_add_item => 'Choose how to add an item';

  @override
  String get grid_page_by_web => 'Add via web search';

  @override
  String get grid_page_by_manual => 'Add from URL';

  @override
  String get grid_page_cant_load_image => 'Unable to load image';

  @override
  String get grid_page_no_title => '(No title)';

  @override
  String get grid_page_url_unable => 'Invalid URL';

  @override
  String get grid_page_sort_title => 'Title';

  @override
  String get grid_page_sort_new => 'Newest first';

  @override
  String get grid_page_sort_old => 'Oldest first';

  @override
  String get grid_page_sort_count_asc => 'Most viewed';

  @override
  String get grid_page_sort_count_desc => 'Least viewed';

  @override
  String get grid_page_sort_rating => 'By rating';

  @override
  String get grid_page_sort_offline_first => 'Offline first';

  @override
  String get grid_page_sort_list_name => 'By list name';

  @override
  String get grid_page_sort_random => 'Random';

  @override
  String get grid_page_sort_by_cast => 'By cast';

  @override
  String get grid_page_sort_by_date => 'By date added';

  @override
  String grid_page_search_result_title(String query) {
    return 'Search results for \"$query\"';
  }

  @override
  String grid_page_sort_current(String label) {
    return 'Sort: $label';
  }

  @override
  String grid_page_items_selected_delete(Object count) {
    return 'Delete $count selected items?';
  }

  @override
  String get grid_page_rating_guidance => 'Items you rate will appear here';

  @override
  String get detail_page_url_empty => 'URL is empty.';

  @override
  String get detail_page_input_url => 'Please enter a URL.';

  @override
  String get detail_page_url_changed => 'URL has been changed.';

  @override
  String get detail_page_url_changed_note =>
      'Changing the URL will save this as a new item.\nDo you want to continue?';

  @override
  String get detail_page_no_selected => 'Not selected';

  @override
  String get detail_page_item_detail => 'Item details';

  @override
  String get detail_page_delete => 'Delete';

  @override
  String get detail_page_access => 'Browser';

  @override
  String get detail_page_modify => 'Edit';

  @override
  String get detail_page_share => 'Share';

  @override
  String get detail_page_copied => 'Copied';

  @override
  String detail_page_saved_to(String listName) {
    return 'Saved to $listName';
  }

  @override
  String get detail_page_save => 'Save';

  @override
  String get detail_page_thumbnail_placeholder =>
      'Thumbnail will appear after saving';

  @override
  String get detail_page_add_image => 'Add thumbnail image ★';

  @override
  String get detail_page_use_as_thumbnail => 'Use as thumbnail';

  @override
  String get detail_page_thumbnail_active => 'Current thumbnail';

  @override
  String get detail_page_revert_thumbnail => 'Revert';

  @override
  String get detail_page_revert_thumbnail_done => 'Thumbnail reverted';

  @override
  String get detail_page_field_cleared => 'Field cleared';

  @override
  String get detail_page_unsaved_title => 'You have unsaved changes';

  @override
  String get detail_page_unsaved_body =>
      'Your edits have not been saved. Discard and close?';

  @override
  String get detail_page_unsaved_discard => 'Discard and close';

  @override
  String get detail_page_open_in_app_browser_title => 'Open the source page?';

  @override
  String get detail_page_open_in_app_browser_body =>
      'Open this work\'s URL in the in-app browser.';

  @override
  String get detail_page_set_as_thumbnail_title =>
      'Use this image as thumbnail?';

  @override
  String get detail_page_set_as_thumbnail_body =>
      'It will be shown in list and grid views.';

  @override
  String get detail_page_set_as_thumbnail_done => 'Thumbnail updated';

  @override
  String get detail_page_offline => 'Offline';

  @override
  String get detail_page_offline_downloaded => 'Saved offline';

  @override
  String get detail_page_offline_confirm_title => 'Save this item for offline?';

  @override
  String get detail_page_offline_confirm_body =>
      'The video will be downloaded to this device.\n※Only download videos you own or have permission to save.';

  @override
  String get detail_page_offline_no_url => 'URL is empty';

  @override
  String get detail_page_offline_started => 'Download started';

  @override
  String get detail_page_offline_probing => 'Checking available resolutions…';

  @override
  String get detail_page_delete_offline_confirm =>
      'Delete the offline copy of this item?\n(Online playback is not affected)';

  @override
  String get detail_page_offline_deleted => 'Offline data deleted';

  @override
  String get consent_page_title => 'Before you begin';

  @override
  String get consent_page_subtitle =>
      'Please review and agree to the following before using this app.';

  @override
  String get consent_page_privacy_title => 'Privacy Policy';

  @override
  String get consent_page_privacy_body =>
      'This app handles personal data responsibly. Please review the full policy below.';

  @override
  String get consent_page_terms_title => 'Terms of Use';

  @override
  String get consent_page_terms_body =>
      'Please read the terms that govern your use of this app.';

  @override
  String get consent_page_ip_summary =>
      'This app is a general-purpose tool for downloading and offline playback of URLs you enter. You are responsible for complying with copyright and the terms of the source site.';

  @override
  String get consent_page_agree_checkbox =>
      'I have read and agree to all of the above';

  @override
  String get consent_page_agree => 'Agree and start';

  @override
  String get consent_page_read_more => 'Read full text';

  @override
  String get settings_page_ip_disclaimer => 'Intellectual property disclaimer';

  @override
  String get settings_page_ip_disclaimer_body =>
      'This app is a general-purpose tool that provides download and offline playback for video URLs the user chooses to enter. It is not designed to obtain content from any specific website.\n\nThe user is solely responsible for:\n・Complying with the copyright of the video content and the terms of service of its source\n・Not copying, distributing, publishing, or using the saved content commercially beyond personal use permitted by copyright law\n・Not infringing on third-party copyright, portrait rights, publicity rights, or any other rights\n・Not circumventing technical protection measures on the source site\n\nThe app provider assumes no legal responsibility for any copyright infringement, terms-of-service violation, or other legal issues arising from the user\'s use of this app.\n\nIf in doubt, please refrain from use and check with the copyright holder or content provider. This app operates purely based on user input and does not imply endorsement or affiliation with any particular service.';

  @override
  String get detail_page_offline_not_direct_video =>
      'This URL is not a direct link to a video file, so it cannot be saved offline.\n(Page URLs like YouTube are not supported. Please use direct links to mp4/m4v/mov/webm/mkv files.)';

  @override
  String get detail_page_offline_failed => 'Download failed';

  @override
  String get download_failed_but_saved =>
      'URL bookmarked (video file not downloaded)';

  @override
  String get download_cancel_confirm_title => 'Cancel this download?';

  @override
  String get download_cancel_confirm_body =>
      'The in-progress download will be canceled and this task removed. Continue?';

  @override
  String get detail_page_offline_hls_not_supported =>
      'This video uses HLS format (.m3u8), which is not supported for offline saving.';

  @override
  String get browser_video_detected_chip => 'Video detected';

  @override
  String get browser_video_detected_sheet_title => 'Detected videos';

  @override
  String get browser_video_detected_sheet_desc => 'Select a video to download.';

  @override
  String get browser_video_download => 'Download this video';

  @override
  String get browser_video_download_started => 'Download started';

  @override
  String get browser_video_download_saved_first =>
      'Saving the page first, then starting the download';

  @override
  String get search_result_page_offline => 'Save offline';

  @override
  String get search_result_page_offline_desc =>
      'Download this item so you can play it without a network connection.';

  @override
  String get download_queue_title => 'Downloads';

  @override
  String get download_clear_finished => 'Clear finished';

  @override
  String get download_empty => 'No active downloads';

  @override
  String get download_status_queued => 'Queued';

  @override
  String get download_status_completed => 'Completed';

  @override
  String get download_status_failed => 'Failed';

  @override
  String get download_cancel_all_confirm => 'Cancel all downloads?';

  @override
  String get download_status_canceled => 'Canceled';

  @override
  String get download_premium_required_title => 'Premium feature';

  @override
  String get download_premium_required_body =>
      'Offline download is available on Premium and Pro plans.';

  @override
  String get detail_page_rate => 'Rating';

  @override
  String get detail_page_title => 'Title';

  @override
  String get detail_page_title_placeholder => 'Title';

  @override
  String get detail_page_cast_short => 'Cast';

  @override
  String get detail_page_genre_short => 'Genre';

  @override
  String get detail_page_series_short => 'Series';

  @override
  String get detail_page_maker_short => 'Maker';

  @override
  String get detail_page_label_short => 'Label';

  @override
  String get detail_page_cast => 'Cast (# multiple)';

  @override
  String get detail_page_cast_placeholder => '#Cast1 #Cast2 ...';

  @override
  String get detail_page_genre => 'Genre (# multiple)';

  @override
  String get detail_page_genre_placeholder => '#Genre1 #Genre2 ...';

  @override
  String get detail_page_series => 'Series (# multiple)';

  @override
  String get detail_page_series_placeholder => '#Series1 #Series2 ...';

  @override
  String get detail_page_label => 'Label (# multiple)';

  @override
  String get detail_page_label_placeholder => '#Label1 #Label2 ...';

  @override
  String get detail_page_maker => 'Maker (# multiple)';

  @override
  String get detail_page_maker_placeholder => '#Maker1 #Maker2 ...';

  @override
  String get detail_page_paste_url => 'Paste URL';

  @override
  String get detail_page_fetch_title => 'Fetch title from URL';

  @override
  String get detail_page_list => 'List';

  @override
  String get detail_page_memo => 'Memo';

  @override
  String get detail_page_fetch_title_fail => 'Title not found.';

  @override
  String get detail_page_fetch_page_fail => 'Failed to load page.';

  @override
  String get detail_page_ex => 'An error occurred.';

  @override
  String get detail_page_delete_confirm01 => 'Delete this item?';

  @override
  String get detail_page_delete_confirm02 => 'This action cannot be undone.';

  @override
  String get detail_page_url_unable => 'Invalid URL';

  @override
  String get detail_page_review_confirm01 => 'Enjoying ArchiVe?';

  @override
  String get detail_page_review_confirm02 => 'A quick review would mean a lot!';

  @override
  String get detail_page_review_contact_support => 'Report feedback or a bug';

  @override
  String get detail_page_review_later => 'Later';

  @override
  String get detail_page_review_now => 'Leave a review';

  @override
  String get detail_page_mail_subject => 'subject=ArchiVe Feedback';

  @override
  String get detail_page_fetching_thumbnail => 'Fetching thumbnail...';

  @override
  String get search_page_cast => 'Cast';

  @override
  String get search_page_genre => 'Genre';

  @override
  String get search_page_series => 'Series';

  @override
  String get search_page_label => 'Label';

  @override
  String get search_page_maker => 'Maker';

  @override
  String get search_page_search => 'Search';

  @override
  String get search_page_select_category => 'Select a category';

  @override
  String get search_page_more => 'Show more';

  @override
  String get search_page_fold => 'Show less';

  @override
  String get search_page_search_title => 'Search by title';

  @override
  String get search_page_premium_title => 'Select multiple tags ★';

  @override
  String get search_page_premium_description =>
      'Searching with multiple categories\nis available for Premium users only.';

  @override
  String get search_page_segment_button_app => 'In App';

  @override
  String get search_page_segment_button_web => 'Web';

  @override
  String get search_page_text_empty => 'Please enter a search term';

  @override
  String get search_page_web_title => 'Web Search';

  @override
  String get search_page_search_word => 'Web search';

  @override
  String get search_page_hint_web_1 => 'Search with built-in ad blocker';

  @override
  String get search_page_hint_web_2 => 'e.g., anime OP';

  @override
  String get search_page_hint_web_3 =>
      'Collect videos fast in the in-app browser';

  @override
  String get search_page_hint_web_4 => 'e.g., live 2026';

  @override
  String get search_page_hint_web_5 => 'Dig deeper on favorite sites';

  @override
  String get search_page_hint_web_6 => 'e.g., easy dinner recipes';

  @override
  String get search_page_select_site => 'Favorite Sites';

  @override
  String get search_page_select_site_help_title => 'Filter by Site';

  @override
  String get search_page_select_site_help_description =>
      'You can narrow your video search to specific sites. Register your favorite video sites and search across that site only. Select a site from the list below and tap the search button.';

  @override
  String get search_page_open_site => 'Open site';

  @override
  String get search_page_modify_favorite => 'Edit favorites';

  @override
  String get search_page_site_name => 'Site name';

  @override
  String get search_page_input_all => 'Please fill in all fields';

  @override
  String get search_page_add_favorite => 'Add favorite site';

  @override
  String get search_page_random_loading => 'Picking today\'s recommendation…';

  @override
  String get search_page_random_this => 'Today\'s recommendation!';

  @override
  String get search_page_random_again => 'Spin again';

  @override
  String get search_result_page_site_saved => 'Site has been saved';

  @override
  String get search_result_page_saving_as_item => 'Save item';

  @override
  String get search_result_page_saving_list => 'Destination list';

  @override
  String get search_result_page_url_already_saved =>
      'This URL has already been saved';

  @override
  String get search_result_page_url_already_saved_offline_prompt =>
      'Do you want to download this item for offline use?';

  @override
  String get search_result_page_url_already_saved_and_downloaded =>
      'This item is already saved and downloaded';

  @override
  String get download_retry => 'Retry';

  @override
  String get player_minimize => 'Switch to mini player';

  @override
  String get player_close => 'Close';

  @override
  String get player_speed => 'Playback speed';

  @override
  String player_speed_x(String v) {
    return '${v}x';
  }

  @override
  String get player_speed_custom => 'Custom';

  @override
  String get player_bookmarks => 'Bookmarks';

  @override
  String get player_bookmarks_empty => 'No bookmarks yet';

  @override
  String get browser_video_size => 'Size';

  @override
  String get browser_video_size_unknown => 'Size unknown';

  @override
  String get browser_video_quality => 'Quality';

  @override
  String get browser_tab_max_reached =>
      'Tab limit reached. Close a tab to open a new one.';

  @override
  String get browser_tabs_title => 'Tabs';

  @override
  String get browser_new_tab => 'New tab';

  @override
  String get offline_quality_title => 'Offline quality';

  @override
  String get offline_quality_desc => 'Choose the video quality to download';

  @override
  String get offline_quality_none => 'No offline download';

  @override
  String get offline_quality_audio_only => 'Audio only';

  @override
  String get download_notification_running => 'Downloading';

  @override
  String get download_notification_complete => 'Download complete';

  @override
  String get download_notification_error => 'Download failed';

  @override
  String get download_notification_paused => 'Paused';

  @override
  String get download_notification_permission_title =>
      'Notifications are required to keep downloading';

  @override
  String get download_notification_permission_body =>
      'Without notification permission, downloads stop when you leave the app — especially on mobile data. Please enable notifications in Settings.';

  @override
  String get search_result_page_has_saved => 'Item has been saved';

  @override
  String search_result_page_delete_site(Object siteName) {
    return 'Remove \"$siteName\" from favorites?';
  }

  @override
  String get search_result_page_new_list => 'New List';

  @override
  String get search_result_page_input_list_name => 'Enter list name';

  @override
  String get search_result_page_list_already_exists =>
      'A list with the same name already exists';

  @override
  String get search_result_page_history => 'History';

  @override
  String get search_result_page_ad_remainder01 =>
      'An ad will be shown after the next save';

  @override
  String get search_result_page_ad_remainder02 => 'Show Ad';

  @override
  String get analytics => 'Analytics';

  @override
  String get analytics_page_summary => 'Summary';

  @override
  String analytics_page_item_count(Object totalWorks) {
    return 'Saved items: $totalWorks';
  }

  @override
  String get analytics_page_recent_additions => 'Recently Added Items';

  @override
  String analytics_page_piechart_others(Object percent) {
    return 'Others\n$percent%';
  }

  @override
  String get analytics_page_view_count_top5 => 'Top 5 View Counts';

  @override
  String get analytics_page_no_view_records_title => 'No view records yet';

  @override
  String get analytics_page_no_view_records_hint =>
      'Records will appear once you log views in item details';

  @override
  String get analytics_page_no_data => 'No data available';

  @override
  String get analytics_page_evaluation => 'Rating';

  @override
  String get analytics_page_cast => 'Cast';

  @override
  String get analytics_page_genre => 'Genre';

  @override
  String get analytics_page_series => 'Series';

  @override
  String get analytics_page_label => 'Label';

  @override
  String get analytics_page_maker => 'Maker';

  @override
  String get analytics_page_premium_title => 'Analytics ★';

  @override
  String get analytics_page_premium_description =>
      'Analytics features are available in ArchiVe Premium.\nPlease upgrade to use them.';

  @override
  String get analytics_page_premium_button => 'View Premium details';

  @override
  String analytics_page_list_value(Object entry, Object percent) {
    return '$percent% ($entry items)';
  }

  @override
  String get analytics_page_count => '(views)';

  @override
  String analytics_page_toolchip_count(Object rod) {
    return '$rod views';
  }

  @override
  String get analytics_page_no_title => 'No title';

  @override
  String get analytics_page_item_count_top5 => 'Top 5 Item Counts';

  @override
  String get analytics_page_kpi_saved_count => 'Saved Items';

  @override
  String get analytics_page_kpi_total_view_count => 'Total Views';

  @override
  String get analytics_page_kpi_rating_rate => 'Rating Rate';

  @override
  String get analytics_page_most_watched => 'Most Watched';

  @override
  String analytics_page_view_times(Object count) {
    return 'Watched $count times';
  }

  @override
  String analytics_page_total_view_subtitle(Object count) {
    return 'Total views: $count';
  }

  @override
  String analytics_page_rated_subtitle(Object ratedCount, Object total) {
    return 'Rated $ratedCount / $total items';
  }

  @override
  String get analytics_page_unit_items => 'items';

  @override
  String analytics_page_ranked_row_stat(Object count, Object percent) {
    return '$percent%  $count items';
  }

  @override
  String analytics_page_times_unit(Object count) {
    return '$count views';
  }

  @override
  String get analytics_page_view_count_by_rating => 'Views by Rating';

  @override
  String get analytics_page_saved_by_list => 'Saved by List';

  @override
  String analytics_page_list_count_subtitle(Object count) {
    return '$count lists';
  }

  @override
  String analytics_page_type_count_subtitle(Object count) {
    return '$count types';
  }

  @override
  String get settings => 'Settings';

  @override
  String get settings_page_dark_mode => 'Dark mode';

  @override
  String get settings_page_theme_color => 'Theme color';

  @override
  String get settings_page_theme_color_orange => 'Orange';

  @override
  String get settings_page_theme_color_random => 'Random';

  @override
  String get settings_page_theme_color_green => 'Green';

  @override
  String get settings_page_theme_color_blue => 'Blue';

  @override
  String get settings_page_theme_color_white => 'White';

  @override
  String get settings_page_theme_color_red => 'Red';

  @override
  String get settings_page_theme_color_yellow => 'Yellow';

  @override
  String get settings_page_thumbnail_visibility => 'Show list thumbnails';

  @override
  String get settings_page_save_status => 'Items';

  @override
  String get settings_page_offline_videos => 'Offline videos';

  @override
  String get settings_page_offline_total_size => 'Offline total size';

  @override
  String get settings_page_save_count => 'Bookmarks';

  @override
  String get settings_page_watch_count => 'Today\'s views';

  @override
  String settings_page_watch_ad_today(Object watchedAdsToday) {
    return '$watchedAdsToday / 5';
  }

  @override
  String get settings_page_watch_ad => 'Watch ad (+1 slot)';

  @override
  String settings_page_watch_ad_with_count(int watched, int limit) {
    return 'Watch ad +1 slot (Today: $watched/$limit)';
  }

  @override
  String get settings_page_ad_limit_reached => 'Daily ad limit reached';

  @override
  String get settings_page_already_purchased => 'Already purchased.';

  @override
  String get settings_page_premium => 'ArchiVe Premium';

  @override
  String get settings_page_app_version => 'App version';

  @override
  String get settings_page_plivacy_policy => 'Privacy policy';

  @override
  String get settings_page_disable_link => 'Unable to open link';

  @override
  String get settings_page_terms => 'Terms of Service (Apple Standard EULA)';

  @override
  String get settings_page_save_count_increased => 'Save limit increased by +1';

  @override
  String get setting_page_unlimited => 'Unlimited';

  @override
  String view_counter_view_count(Object viewCount) {
    return 'Views $viewCount';
  }

  @override
  String get random_image_no_image => 'Unable to load image';

  @override
  String get random_image_change_list_name => 'Change list name';

  @override
  String get random_image_change_list_name_dialog => 'Change list name';

  @override
  String get random_image_change_list_name_hint => 'Enter list name';

  @override
  String get random_image_change_list_name_confirm => 'Change';

  @override
  String get random_image_delete_list => 'Delete list';

  @override
  String get random_image_delete_list_dialog => 'Delete this list?';

  @override
  String get random_image_delete_list_dialog_description =>
      'Items in this list will also be deleted.';

  @override
  String get random_image_delete_list_confirm => 'Delete';

  @override
  String get premium_detail_premium_title => 'ArchiVe Premium';

  @override
  String get premium_detail_premium_item01 => 'Unlimited saves';

  @override
  String get premium_detail_premium_item01_desc =>
      'Lift the free-plan cap and comfortably manage collections of thousands of items';

  @override
  String get premium_detail_premium_item02 => 'Gold theme';

  @override
  String get premium_detail_premium_item02_desc =>
      'Apply a Premium-exclusive gold color scheme across the entire app';

  @override
  String get premium_detail_premium_item03 => 'Add images & custom thumbnails';

  @override
  String get premium_detail_premium_item03_desc =>
      'Attach reference images to each item and set any of them as the grid thumbnail';

  @override
  String get premium_detail_premium_item04 => 'Quick multi-tag search';

  @override
  String get premium_detail_premium_item04_desc =>
      'Filter by combining cast, genre, series and more';

  @override
  String get premium_detail_premium_item05 => 'Statistics & analytics';

  @override
  String get premium_detail_premium_item05_desc =>
      'Visualize rating distribution, TOP 5 view counts, and cast/tag rankings in charts';

  @override
  String get premium_detail_premium_item06 => 'Ad-free experience';

  @override
  String get premium_detail_premium_item06_desc =>
      'Hide all ads shown while saving or watching videos, for a focused UX';

  @override
  String get premium_detail_premium_item07 => 'Advanced video player';

  @override
  String get premium_detail_premium_item07_desc =>
      'A-B loop, bookmarks, audio-only playback and sleep timer for watching just the way you like';

  @override
  String get unlock_sheet_title => 'Now available to you';

  @override
  String get unlock_sheet_hint => 'Look for this mark to try the new features';

  @override
  String get premium_detail_note =>
      'After the 3-day free trial, the subscription will renew automatically.\nCancel anytime.';

  @override
  String get premium_detail_restore_not_found => 'No purchase history found';

  @override
  String get premium_detail_free_trial_badge => '3-day free';

  @override
  String get premium_detail_start_trial => 'Start 3-day free trial';

  @override
  String premium_detail_price_after_trial(Object price) {
    return 'Then $price / month';
  }

  @override
  String get premium_detail_restore_button => 'Restore purchases';

  @override
  String get premium_detail_purchase_complete =>
      'Premium purchased successfully!';

  @override
  String get premium_detail_restart_message =>
      'Premium features have been activated.\nThe app will restart.';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get tutorial_01 => 'First, let’s create a list.';

  @override
  String get tutorial_02 => 'Open the list you just created.';

  @override
  String get tutorial_03 => 'Tap the + button to add an item.';

  @override
  String get tutorial_04 => 'Enter the URL of the video or content.';

  @override
  String get tutorial_05 => 'Tap this button to automatically fetch the title.';

  @override
  String get tutorial_06 => 'Finally, save it to add it to the list.';

  @override
  String get start_tutorial_dialog => 'Restart the tutorial?';

  @override
  String get start_tutorial_dialog_description =>
      'This will show the steps from creating a list again.';

  @override
  String get completed_tutorial => 'Tutorial complete!\nGreat job!';

  @override
  String get tutorial_list_name => 'Watch Later';

  @override
  String get tutorial_slide_title_01 => 'A Video Manager\nNo Downloads Needed';

  @override
  String get tutorial_slide_dict_01 =>
      'Collect unlimited videos without using storage';

  @override
  String get tutorial_slide_image_01 => 'assets/tutorial/english01.png';

  @override
  String get tutorial_slide_title_02 => '[2 Easy Steps]\n1. Copy the URL';

  @override
  String get tutorial_slide_dict_02 =>
      'Copy the share link or browser URL from any video site';

  @override
  String get tutorial_slide_image_02 => 'assets/tutorial/english02.png';

  @override
  String get tutorial_slide_title_03 => '[2 Easy Steps]\n2. Save the URL';

  @override
  String get tutorial_slide_dict_03 =>
      'Just paste to save\nAdd ratings, tags, and notes';

  @override
  String get tutorial_slide_image_03 => 'assets/tutorial/english03.png';

  @override
  String get tutorial_slide_title_04 => 'Search Inside the App';

  @override
  String get tutorial_slide_dict_04 =>
      'Find saved videos instantly by title or tags';

  @override
  String get tutorial_slide_image_04 => 'assets/tutorial/english04.png';

  @override
  String get tutorial_slide_title_05 => 'Web Search';

  @override
  String get tutorial_slide_dict_05 =>
      'Browse and save videos instantly with the in-app browser';

  @override
  String get tutorial_slide_image_05 => 'assets/tutorial/english05.png';

  @override
  String get tutorial_slide_title_06 => 'Unlimited Possibilities';

  @override
  String get tutorial_slide_dict_06 =>
      'Build your own personal video collection!';

  @override
  String get tutorial_slide_image_06 => 'assets/tutorial/english06.png';

  @override
  String get tutorial_slide_next => 'Next';

  @override
  String get tutorial_slide_start => 'Get Started';

  @override
  String get share_saved => 'Saved from share';

  @override
  String get share_already_saved => 'This URL is already saved';

  @override
  String get community_tags_consent_title => 'Help improve \"Community Tags\"?';

  @override
  String get community_tags_consent_body =>
      'We\'ll anonymously aggregate the URL, title and tags (cast, genre, series, label, maker) of items you save to improve tag suggestions. You\'ll also get tags that others added to the same or similar items.\n\n- Memos, ratings and list names are never sent\n- Only tags added by 3 or more people are suggested\n- You can stop anytime in Settings (your tags will be removed from the totals)';

  @override
  String get community_tags_consent_accept => 'Join';

  @override
  String get community_tags_consent_decline => 'Not now';

  @override
  String get settings_page_community_tags => 'Contribute to \"Community Tags\"';

  @override
  String get settings_page_community_tags_desc =>
      'Share your item tags anonymously to improve tag suggestions';

  @override
  String get detail_page_ai_from_community => 'Community tags';

  @override
  String get duplicate_url_title => 'Already saved';

  @override
  String get duplicate_url_message =>
      'An item with this URL is already saved. Overwrite it?';

  @override
  String get duplicate_url_overwrite => 'Overwrite';

  @override
  String get duplicate_url_overwritten => 'Overwritten';

  @override
  String get share_dialog_title => 'Save to ArchiVe';

  @override
  String get share_list_section => 'List';

  @override
  String get share_title_hint => 'Enter title';

  @override
  String get clipboard_dialog_title => 'Add URL from clipboard?';

  @override
  String get ranking_page_add_item => 'Add Item';

  @override
  String get search_page_url_cant_open => 'Cannot open this URL';

  @override
  String get premium_detail_plan_monthly => 'Monthly';

  @override
  String get premium_detail_plan_annual => 'Annual';

  @override
  String get premium_detail_best_value => 'BEST VALUE';

  @override
  String premium_detail_save_percent(String percent) {
    return 'Save $percent%';
  }

  @override
  String get premium_detail_per_month => '/ month';

  @override
  String get premium_detail_per_year => '/ year';

  @override
  String premium_detail_price_after_trial_yearly(String price) {
    return 'Then $price / year';
  }

  @override
  String get settings_page_free_plan => 'Free Plan';

  @override
  String get settings_page_current_plan => 'Current Plan';

  @override
  String get settings_page_premium_details_link =>
      'Unlock save limit and see more details';

  @override
  String get settings_page_section_appearance => 'Appearance';

  @override
  String get settings_page_section_about => 'About';

  @override
  String get settings_page_section_legal => 'Legal';

  @override
  String get settings_page_period_monthly => 'Monthly';

  @override
  String get settings_page_period_annual => 'Yearly';

  @override
  String get settings_page_theme_color_pink => 'Pink';

  @override
  String get settings_page_theme_color_purple => 'Purple';

  @override
  String get settings_page_theme_color_teal => 'Teal';

  @override
  String get login_page_title => 'Sign In';

  @override
  String get login_page_description => 'Sign in to use ArchiVe Pro features.';

  @override
  String get login_with_apple => 'Sign in with Apple';

  @override
  String get login_with_google => 'Sign in with Google';

  @override
  String get login_failed => 'Sign in failed';

  @override
  String get logout => 'Sign Out';

  @override
  String get logout_confirm => 'Sign out?';

  @override
  String get settings_page_section_account => 'Account';

  @override
  String get settings_page_not_signed_in => 'Not signed in';

  @override
  String get pro_detail_title => 'ArchiVe Pro';

  @override
  String get pro_detail_subtitle => 'All Premium features plus the following';

  @override
  String get pro_detail_feature_all_premium => 'All Premium plan features';

  @override
  String get pro_detail_feature_all_premium_desc =>
      'Includes every Premium feature (unlimited saves, statistics, multi-tag search, ad-free, Gold theme, etc.)';

  @override
  String get pro_detail_feature_cloud_sync => 'Cloud sync';

  @override
  String get pro_detail_feature_cloud_sync_desc =>
      'Auto-sync your collection across devices via the cloud — survives device switches';

  @override
  String get pro_detail_feature_ai_tagging => 'Tag suggestions';

  @override
  String get pro_detail_feature_ai_tagging_desc =>
      'AI suggests genre, cast, series and more from the URL and title, also using community tags (unlimited)';

  @override
  String get pro_detail_feature_ai_recommend => 'AI keyword recommendations';

  @override
  String get pro_detail_feature_ai_recommend_desc =>
      'AI recommends what to search next based on your library trends';

  @override
  String get pro_detail_feature_monthly_report => 'AI monthly report';

  @override
  String get pro_detail_feature_monthly_report_desc =>
      'Get a monthly AI-generated summary of last month\'s viewing and favoriting trends';

  @override
  String get pro_detail_feature_public_sharing => 'Public list sharing';

  @override
  String get pro_detail_feature_public_sharing_desc =>
      'Share your favorite lists with other users via URL';

  @override
  String get pro_detail_feature_theme_teal => 'Teal theme';

  @override
  String get pro_detail_feature_theme_teal_desc =>
      'Apply a Pro-exclusive teal color scheme across the entire app';

  @override
  String get plans_page_title => 'Plans';

  @override
  String get plans_page_current_badge => 'Current';

  @override
  String get plans_page_includes_premium => 'Includes all Premium features';

  @override
  String get detail_page_ai_suggest => 'Suggest tags';

  @override
  String get detail_page_ai_suggest_dialog_title => 'Tag suggestions';

  @override
  String get detail_page_ai_suggest_dialog_hint =>
      'Here are the recommended tags! Please select the ones you want to apply.';

  @override
  String get detail_page_ai_apply => 'Apply';

  @override
  String get detail_page_ai_no_suggestions => 'No tag suggestions';

  @override
  String get detail_page_ai_from_library => 'From existing tags';

  @override
  String get detail_page_ai_daily_limit_title =>
      'Today\'s tag suggestion limit reached';

  @override
  String get detail_page_ai_daily_limit_body =>
      'Tag suggestions are available once per day on Free / Premium plans.\nUpgrade to Pro for unlimited access.';

  @override
  String get detail_page_ai_upgrade_pro => 'View Pro plan';

  @override
  String get detail_page_ai_loading => 'Suggesting tags...';

  @override
  String get detail_page_ai_error => 'Tag suggestion error';

  @override
  String get share_title => 'Share List';

  @override
  String get share_loading => 'Sharing...';

  @override
  String get share_url_label => 'Share URL';

  @override
  String get share_copy => 'Copy';

  @override
  String get share_copied => 'Copied';

  @override
  String get share_unshare => 'Stop sharing';

  @override
  String get share_unshare_confirm => 'Stop sharing this list?';

  @override
  String get share_create_action => 'Share this list';

  @override
  String get share_error => 'Share error';

  @override
  String get share_open_url => 'Open share URL';

  @override
  String get share_description =>
      'Anyone with the URL can view this list (read-only)';

  @override
  String get share_limit_notice => 'Up to 200 items will be shared';

  @override
  String get analytics_monthly_report_title => 'AI Summary';

  @override
  String get analytics_monthly_report_show => 'Show AI monthly report';

  @override
  String analytics_monthly_report_subtitle(int days) {
    return 'Summary of the last $days days';
  }

  @override
  String get analytics_monthly_report_generate => 'Generate Summary';

  @override
  String get analytics_monthly_report_regenerate => 'Regenerate';

  @override
  String get analytics_monthly_report_loading => 'AI is analyzing...';

  @override
  String get analytics_monthly_report_empty =>
      'Tap to have AI summarize this month\'s archive activity.';

  @override
  String get analytics_monthly_report_error => 'Report error';

  @override
  String get analytics_monthly_report_cached => 'From cache';

  @override
  String get search_result_loading => 'Loading';

  @override
  String get grid_page_move_action => 'Move';

  @override
  String get grid_page_move_to_list_title => 'Select destination list';

  @override
  String get grid_page_move_done => 'items moved';

  @override
  String get undo => 'Undo';

  @override
  String get settings_page_theme_color_gold => 'Gold';

  @override
  String get plans_page_premium_short => 'Premium';

  @override
  String get plans_page_pro_short => 'Pro';

  @override
  String subscription_prompt_body(String planName, String feature) {
    return 'With the $planName plan you can $feature.';
  }

  @override
  String subscription_prompt_question(String planName) {
    return 'See details of the $planName plan?';
  }

  @override
  String subscription_prompt_confirm(String planName) {
    return 'See $planName details';
  }

  @override
  String get purchase_feature_custom_thumbnail =>
      'add and customize thumbnails';

  @override
  String get purchase_feature_analytics => 'use statistics & analytics';

  @override
  String get purchase_feature_player_extras =>
      'use the player volume slider and sleep timer';

  @override
  String get purchase_feature_save_limit => 'remove the save-count limit';

  @override
  String get purchase_feature_theme_gold => 'apply the Gold theme color';

  @override
  String get purchase_feature_theme_teal => 'apply the Teal theme color';

  @override
  String get purchase_feature_cloud_backup => 'back up to the cloud';

  @override
  String get purchase_feature_cloud_restore => 'restore from a cloud backup';

  @override
  String get purchase_feature_public_sharing => 'share and publish lists';

  @override
  String get purchase_feature_ai_monthly_report =>
      'generate the AI monthly report';

  @override
  String get purchase_feature_ai_recommend =>
      'generate AI keyword recommendations';

  @override
  String get purchase_feature_ai_tagging_unlimited =>
      'use tag suggestions unlimited times';

  @override
  String get purchase_feature_multi_tag_search =>
      'filter by combining multiple tags';

  @override
  String get plans_page_free_short => 'Free';

  @override
  String get plans_page_free_price => '\$0';

  @override
  String get plans_page_free_item01 => 'Save up to 100 items';

  @override
  String get plans_page_free_item02 => 'Watch ads: extend +5 slots/day';

  @override
  String get plans_page_free_item03 => 'Search by single tag';

  @override
  String get plans_page_free_item04 => 'Ads shown';

  @override
  String get share_pro_required_title => 'Pro plan feature';

  @override
  String get share_pro_required_description =>
      'Public list sharing requires a Pro plan purchase.';

  @override
  String get share_pro_required_action => 'View Pro plan';

  @override
  String get pro_locked_badge => 'Pro only';

  @override
  String get pro_locked_unlock => 'Unlock with Pro';

  @override
  String get apple_signin_warning_title => 'Sign in with Apple?';

  @override
  String get apple_signin_warning_description =>
      'Apple accounts cannot sign in on Android devices, so data won\'t be shareable across platforms. We recommend Google if you plan to use multiple devices.';

  @override
  String get apple_signin_warning_continue => 'Continue with Apple';

  @override
  String get login_page_android_migration_note =>
      'If you plan to switch from iPhone to Android, please sign in with Google. Apple accounts cannot sign in on Android, so your backup could not be restored there.';

  @override
  String get settings_page_manage_subscription => 'Manage Subscription';

  @override
  String get search_page_ai_recommend_title => 'AI Suggestions';

  @override
  String get search_page_ai_recommend_subtitle =>
      'Keyword ideas based on your library';

  @override
  String get search_page_ai_recommend_generate => 'Get suggestions';

  @override
  String get search_page_ai_recommend_refresh => 'Regenerate';

  @override
  String get search_page_ai_recommend_loading => 'AI is analyzing...';

  @override
  String get search_page_ai_recommend_error => 'Failed to fetch suggestions';

  @override
  String get search_page_ai_recommend_empty =>
      'Not enough saved items to suggest keywords. Add more items and try again.';

  @override
  String get search_page_ai_recommend_intro =>
      'Tap the button to let AI suggest related search keywords from your saved library.';

  @override
  String get tutorial_tips_title => 'There are more ways to add items';

  @override
  String get tutorial_tips_share_title => 'Add from your device\'s share menu';

  @override
  String get tutorial_tips_share_desc =>
      'Pick ArchiVe from another app\'s share menu to save the page you are viewing right away. (Not available on some devices.)';

  @override
  String get tutorial_tips_browser_title =>
      'Add with the browser\'s save button';

  @override
  String get tutorial_tips_browser_desc =>
      'Found a video in the in-app browser? Just tap the save button to collect it into your list.';

  @override
  String get tutorial_tips_footer => 'Give them a try!';

  @override
  String get tutorial_tips_start => 'Get started';

  @override
  String get settings_page_display_names => 'Rename ratings and tags';

  @override
  String get settings_page_display_names_desc =>
      'Leave a field empty to restore its default name.';

  @override
  String settings_page_rating_name_n(int n) {
    return 'Rating $n';
  }

  @override
  String settings_page_tag_name_n(int n) {
    return 'Tag $n';
  }

  @override
  String get settings_page_display_names_saved => 'Display names saved';

  @override
  String detail_page_tag_multi(String name) {
    return '$name (# multiple)';
  }

  @override
  String detail_page_tag_placeholder(String name) {
    return '#${name}1 #${name}2 ...';
  }

  @override
  String get home_widget_remove => 'Remove';

  @override
  String get pro_detail_purchase_complete => 'Pro purchased successfully!';

  @override
  String get pro_detail_restart_message =>
      'Pro features have been activated.\nThe app will restart.';
}
