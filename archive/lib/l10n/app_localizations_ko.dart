// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class L10nKo extends L10n {
  L10nKo([String locale = 'ko']) : super(locale);

  @override
  String get app_title => 'ArchiVe';

  @override
  String get version => 'v2.0';

  @override
  String get critical => '크리티컬';

  @override
  String get normal => '노멀';

  @override
  String get maniac => '매니악';

  @override
  String get unrated => '평가 없음';

  @override
  String get ok => '확인';

  @override
  String get cancel => '취소';

  @override
  String get back => '뒤로';

  @override
  String get add => '추가';

  @override
  String get delete => '삭제';

  @override
  String get save => '저장';

  @override
  String get reload => '새로고침';

  @override
  String get all_item_list_name => '전체 항목';

  @override
  String get yes => '예';

  @override
  String get no => '아니요';

  @override
  String get clear => '지우기';

  @override
  String get favorite => '즐겨찾기';

  @override
  String get url => 'URL';

  @override
  String get title => '제목';

  @override
  String get no_select => '선택 없음';

  @override
  String get modify => '수정';

  @override
  String get close => '닫기';

  @override
  String get skip => '건너뛰기';

  @override
  String get save_limit_dialog_title => '저장 한도에 도달했습니다';

  @override
  String get save_limit_dialog_status_label => '저장됨';

  @override
  String get save_limit_dialog_premium_detail => '프리미엄 상세 보기';

  @override
  String get save_limit_loading_ad => '광고 로딩 중...';

  @override
  String get main_page_lists => '리스트';

  @override
  String get main_page_search => '검색';

  @override
  String get main_page_browser => '브라우저';

  @override
  String get browser_home_url_hint => 'URL 입력 또는 검색';

  @override
  String get browser_home_history => '방문 기록';

  @override
  String get browser_home_history_empty => '방문 기록이 없습니다';

  @override
  String get browser_home_history_clear => '지우기';

  @override
  String get browser_home_history_clear_confirm => '모든 방문 기록을 삭제하시겠습니까?';

  @override
  String get browser_home_favorites => '즐겨찾는 사이트';

  @override
  String get browser_open_in_external => '외부 브라우저에서 열기';

  @override
  String get settings_page_feedback => '의견·요청';

  @override
  String get feedback_page_description =>
      '버그 신고나 원하는 기능 등을 편하게 보내 주세요. 앱 개선에 활용하겠습니다.';

  @override
  String get feedback_category_bug => '버그';

  @override
  String get feedback_category_request => '요청';

  @override
  String get feedback_category_other => '기타';

  @override
  String get feedback_message_hint => '내용을 입력해 주세요';

  @override
  String get feedback_message_label => '내용';

  @override
  String get feedback_contact_label => '답변받을 이메일 (선택)';

  @override
  String get feedback_contact_note => '답변이 필요한 경우에만 입력해 주세요';

  @override
  String get feedback_info_note => '앱 버전, 기기 OS, 이용 중인 플랜도 함께 전송됩니다.';

  @override
  String get feedback_send => '보내기';

  @override
  String get feedback_sent => '의견 감사합니다! 보내 주신 내용은 개발자가 모두 확인합니다.';

  @override
  String get feedback_failed => '전송하지 못했습니다. 네트워크 상태를 확인하고 다시 시도해 주세요.';

  @override
  String get feedback_too_many => '짧은 시간에 여러 번 전송했습니다. 잠시 후 다시 시도해 주세요.';

  @override
  String get browser_block_hijack => '원치 않는 리디렉션 차단';

  @override
  String get browser_block_hijack_desc =>
      '투명한 광고 등을 탭했을 때 새 탭이 열리거나 다른 사이트로 이동하는 것을 막습니다';

  @override
  String get browser_hijack_blocked => '외부 사이트로의 이동을 차단했습니다';

  @override
  String get browser_hijack_open => '열기';

  @override
  String get remove_ads_promo_message => '광고를 제거하시겠어요?';

  @override
  String get remove_ads_promo_action => 'Premium';

  @override
  String get remove_ads_promo_feature => '모든 광고 숨기기';

  @override
  String remove_ads_promo_daily(String daily) {
    return '하루 약 $daily로 광고 제로';
  }

  @override
  String remove_ads_promo_plus(String price) {
    return '월 $price로 광고 없음 + 저장 무제한';
  }

  @override
  String remove_ads_promo_simple(String price) {
    return '월 $price로 모든 광고 숨기기';
  }

  @override
  String get browser_open_in_external_failed => '외부 브라우저에서 열 수 없습니다';

  @override
  String get main_page_analytics => '통계';

  @override
  String get main_page_settings => '설정';

  @override
  String get main_page_update_info => '업데이트 안내';

  @override
  String get main_page_update_later => '나중에';

  @override
  String get main_page_update_now => '업데이트';

  @override
  String get list_page_home => '홈';

  @override
  String get list_page_my_list => '내 리스트';

  @override
  String get list_page_my_ranking => '내 랭킹';

  @override
  String get list_page_make_list => '리스트 만들기';

  @override
  String get list_page_add_list => '리스트 추가';

  @override
  String get list_page_input_list_name => '리스트 이름 입력';

  @override
  String get reset => '초기화';

  @override
  String get list_page_rating_rename_title => '평가 이름 변경';

  @override
  String get list_page_reorder => '정렬';

  @override
  String get list_page_customize => '홈 맞춤설정';

  @override
  String get home_widget_add_title => '위젯 추가';

  @override
  String get home_widget_open_tabs => '보고 있는 사이트';

  @override
  String get home_widget_open_tabs_desc => '브라우저에서 열어 둔 페이지 중 하나를 표시합니다';

  @override
  String get home_widget_open_tabs_empty => '열려 있는 사이트가 없습니다';

  @override
  String get home_widget_continue => '이어서 보기';

  @override
  String get home_widget_continue_desc => '보던 동영상을 이어서 재생합니다';

  @override
  String get home_widget_continue_empty => '이어서 볼 항목이 없습니다';

  @override
  String get home_widget_random => '랜덤 1개';

  @override
  String get home_widget_random_desc => '저장된 항목 중 하나를 무작위로 표시합니다';

  @override
  String get home_widget_random_empty => '저장된 항목이 없습니다';

  @override
  String get home_widget_download => '다운로드 상태';

  @override
  String get home_widget_download_desc => '진행 중인 다운로드 상황을 표시합니다';

  @override
  String get list_page_reorder_done => '완료';

  @override
  String get list_page_reorder_hint => '드래그하여 순서를 변경할 수 있습니다';

  @override
  String get list_page_all_item_fixed => '「모든 항목」은 순서를 변경할 수 없습니다';

  @override
  String list_page_save_count(int count, int limit) {
    return '저장 $count / $limit';
  }

  @override
  String get list_page_item_unit => '개';

  @override
  String list_page_item_count(int count) {
    return '$count개';
  }

  @override
  String get ranking_page_dragable => '드래그하여 순서 변경';

  @override
  String get ranking_page_no_title => '(제목 없음)';

  @override
  String get ranking_page_search_title => '제목 검색';

  @override
  String get ranking_page_no_grid_item => '저장된 항목 없음';

  @override
  String get ranking_page_limit_error => '최대 10개까지 추가할 수 있습니다';

  @override
  String get ranking_page_no_ranking_item => '랭킹에 항목이 없습니다';

  @override
  String get ranking_page_no_ranking_item_description => '아래 리스트에서 항목을 추가하세요';

  @override
  String grid_page_item_count(Object length) {
    return '$length개 항목';
  }

  @override
  String get grid_page_no_item => '항목 없음';

  @override
  String get grid_page_add_item => '항목 추가 방법 선택';

  @override
  String get grid_page_by_web => '웹 검색으로 추가';

  @override
  String get grid_page_by_manual => 'URL로 추가';

  @override
  String get grid_page_cant_load_image => '이미지를 불러올 수 없습니다';

  @override
  String get grid_page_no_title => '(제목 없음)';

  @override
  String get grid_page_url_unable => '잘못된 URL';

  @override
  String get grid_page_sort_title => '제목순';

  @override
  String get grid_page_sort_new => '최신순';

  @override
  String get grid_page_sort_old => '오래된순';

  @override
  String get grid_page_sort_count_asc => '조회수 많은순';

  @override
  String get grid_page_sort_count_desc => '조회수 적은순';

  @override
  String get grid_page_sort_rating => '평가순';

  @override
  String get grid_page_sort_offline_first => '오프라인 우선';

  @override
  String get grid_page_sort_list_name => '리스트명순';

  @override
  String get grid_page_sort_random => '랜덤';

  @override
  String get grid_page_sort_by_cast => '출연자별';

  @override
  String get grid_page_sort_by_date => '추가일순';

  @override
  String grid_page_search_result_title(String query) {
    return '\"$query\" 검색 결과';
  }

  @override
  String grid_page_sort_current(String label) {
    return '정렬: $label';
  }

  @override
  String grid_page_items_selected_delete(Object count) {
    return '선택한 $count개 항목을 삭제하시겠습니까?';
  }

  @override
  String get grid_page_rating_guidance => '평가한 항목이 여기에 표시됩니다';

  @override
  String get detail_page_url_empty => 'URL이 비어 있습니다.';

  @override
  String get detail_page_input_url => 'URL을 입력하세요.';

  @override
  String get detail_page_url_changed => 'URL이 변경되었습니다.';

  @override
  String get detail_page_url_changed_note =>
      'URL을 변경하면 새 항목으로 저장됩니다.\n계속하시겠습니까?';

  @override
  String get detail_page_no_selected => '선택되지 않음';

  @override
  String get detail_page_item_detail => '항목 상세';

  @override
  String get detail_page_delete => '삭제';

  @override
  String get detail_page_access => '브라우저';

  @override
  String get detail_page_modify => '수정';

  @override
  String get detail_page_share => '공유';

  @override
  String get detail_page_copied => '복사됨';

  @override
  String detail_page_saved_to(String listName) {
    return '$listName에 저장';
  }

  @override
  String get detail_page_save => '저장';

  @override
  String get detail_page_thumbnail_placeholder => '저장 후 썸네일이 표시됩니다';

  @override
  String get detail_page_add_image => '썸네일 이미지 추가 ★';

  @override
  String get detail_page_use_as_thumbnail => '썸네일로';

  @override
  String get detail_page_thumbnail_active => '현재 썸네일';

  @override
  String get detail_page_revert_thumbnail => '되돌리기';

  @override
  String get detail_page_revert_thumbnail_done => '썸네일을 되돌렸습니다';

  @override
  String get detail_page_field_cleared => '입력을 지웠습니다';

  @override
  String get detail_page_unsaved_title => '저장되지 않은 변경 사항이 있습니다';

  @override
  String get detail_page_unsaved_body => '편집 내용이 저장되지 않았습니다. 폐기하고 닫을까요?';

  @override
  String get detail_page_unsaved_discard => '폐기하고 닫기';

  @override
  String get detail_page_open_in_app_browser_title => '원본 페이지를 열까요?';

  @override
  String get detail_page_open_in_app_browser_body =>
      '이 작품의 원본 URL을 앱 내 브라우저에서 엽니다.';

  @override
  String get detail_page_set_as_thumbnail_title => '이 이미지를 썸네일로 설정할까요?';

  @override
  String get detail_page_set_as_thumbnail_body => '목록 및 그리드 화면의 썸네일로 표시됩니다.';

  @override
  String get detail_page_set_as_thumbnail_done => '썸네일을 업데이트했습니다';

  @override
  String get detail_page_offline => '오프라인';

  @override
  String get detail_page_offline_downloaded => '오프라인 저장 완료';

  @override
  String get detail_page_offline_confirm_title => '이 작품을 오프라인으로 저장하시겠습니까?';

  @override
  String get detail_page_offline_confirm_body =>
      '이 기기에 동영상을 다운로드합니다.\n※권리를 보유하거나 허가받은 동영상만 저장하세요.';

  @override
  String get detail_page_offline_no_url => 'URL이 입력되지 않았습니다';

  @override
  String get detail_page_offline_started => '다운로드를 시작했습니다';

  @override
  String get detail_page_offline_probing => '사용 가능한 해상도 확인 중…';

  @override
  String get detail_page_delete_offline_confirm =>
      '이 작품의 오프라인 데이터를 삭제하시겠습니까?\n(온라인 재생에는 영향 없음)';

  @override
  String get detail_page_offline_deleted => '오프라인 데이터를 삭제했습니다';

  @override
  String get consent_page_title => '시작하기 전에';

  @override
  String get consent_page_subtitle => '본 앱을 이용하기 전에 아래 내용을 확인하고 동의해 주세요.';

  @override
  String get consent_page_privacy_title => '개인정보 처리방침';

  @override
  String get consent_page_privacy_body =>
      '본 앱은 개인정보를 적절히 취급합니다. 아래 정책 전문을 확인해 주세요.';

  @override
  String get consent_page_terms_title => '이용 약관';

  @override
  String get consent_page_terms_body => '본 앱 이용에 관한 약관을 반드시 읽어주세요.';

  @override
  String get consent_page_ip_summary =>
      '본 앱은 사용자가 입력한 URL의 다운로드 및 오프라인 재생을 제공하는 범용 도구입니다. 저작권 및 배포처 이용 약관 준수는 사용자 책임입니다.';

  @override
  String get consent_page_agree_checkbox => '위 내용을 모두 이해했으며 동의합니다';

  @override
  String get consent_page_agree => '동의하고 시작';

  @override
  String get consent_page_read_more => '전문 보기';

  @override
  String get settings_page_ip_disclaimer => '지적 재산권 면책 조항';

  @override
  String get settings_page_ip_disclaimer_body =>
      '본 앱은 사용자가 스스로 입력한 동영상 URL의 다운로드 및 오프라인 재생 기능을 제공하는 범용 도구입니다. 특정 웹사이트의 콘텐츠를 취득하는 것을 목적으로 하지 않습니다.\n\n사용자는 다음에 대해 스스로 책임을 집니다:\n・저장한 동영상의 저작권 및 배포 사이트 이용 약관 준수\n・저장한 콘텐츠를 사적 이용 범위를 넘어 복제·배포·공개·상업적 이용하지 않음\n・제3자의 저작권, 초상권, 퍼블리시티권 등 권리 침해 금지\n・배포 사이트의 기술적 보호 조치를 회피하지 않음\n\n본 앱 제공자는 사용자의 앱 이용으로 인한 저작권 침해, 약관 위반 등에 대해 일체 법적 책임을 지지 않습니다.\n\n의문이 있는 경우 저작권자 또는 배포사에 확인 후 이용을 삼가시기 바랍니다. 본 앱은 사용자의 입력에 따라 작동하며 특정 서비스의 추천이나 제휴를 의미하지 않습니다.';

  @override
  String get detail_page_offline_not_direct_video =>
      '이 URL은 동영상 파일의 직접 링크가 아니므로 오프라인 저장할 수 없습니다.\n(YouTube 등의 페이지 URL은 지원되지 않습니다. mp4/m4v/mov/webm/mkv 형식의 직접 링크를 사용해 주세요.)';

  @override
  String get detail_page_offline_failed => '다운로드에 실패했습니다';

  @override
  String get download_failed_but_saved => 'URL은 북마크에 저장되었습니다 (동영상 파일은 미다운로드)';

  @override
  String get download_cancel_confirm_title => '다운로드를 중단하시겠습니까？';

  @override
  String get download_cancel_confirm_body =>
      '진행 중인 다운로드를 중단하고 이 항목을 삭제합니다. 계속하시겠습니까?';

  @override
  String get detail_page_offline_hls_not_supported =>
      '이 동영상은 HLS 형식(.m3u8)이므로 오프라인 저장을 지원하지 않습니다.';

  @override
  String get browser_video_detected_chip => '동영상 감지';

  @override
  String get browser_video_detected_sheet_title => '감지된 동영상';

  @override
  String get browser_video_detected_sheet_desc => '다운로드할 동영상을 선택하세요.';

  @override
  String get browser_video_download => '이 동영상 다운로드';

  @override
  String get browser_video_download_started => '다운로드를 시작했습니다';

  @override
  String get browser_video_download_saved_first => '먼저 작품으로 저장한 후 다운로드합니다';

  @override
  String get search_result_page_offline => '오프라인 저장';

  @override
  String get search_result_page_offline_desc =>
      '이 작품을 기기에 다운로드하여 통신 없이 재생할 수 있게 합니다.';

  @override
  String get download_queue_title => '다운로드';

  @override
  String get download_clear_finished => '완료 항목 지우기';

  @override
  String get download_empty => '진행 중인 다운로드가 없습니다';

  @override
  String get download_status_queued => '대기 중';

  @override
  String get download_status_completed => '완료';

  @override
  String get download_status_failed => '실패';

  @override
  String get download_cancel_all_confirm => '모든 다운로드를 취소하시겠습니까?';

  @override
  String get download_status_canceled => '취소';

  @override
  String get download_premium_required_title => 'Premium 전용 기능';

  @override
  String get download_premium_required_body =>
      '오프라인 다운로드는 Premium 이상 요금제에서 이용할 수 있습니다.';

  @override
  String get detail_page_rate => '평가';

  @override
  String get detail_page_title => '제목';

  @override
  String get detail_page_title_placeholder => '제목';

  @override
  String get detail_page_cast_short => '출연';

  @override
  String get detail_page_genre_short => '장르';

  @override
  String get detail_page_series_short => '시리즈';

  @override
  String get detail_page_maker_short => '제작사';

  @override
  String get detail_page_label_short => '레이블';

  @override
  String get detail_page_cast => '출연 (# 여러 개)';

  @override
  String get detail_page_cast_placeholder => '#출연1 #출연2 ...';

  @override
  String get detail_page_genre => '장르 (# 여러 개)';

  @override
  String get detail_page_genre_placeholder => '#장르1 #장르2 ...';

  @override
  String get detail_page_series => '시리즈 (# 여러 개)';

  @override
  String get detail_page_series_placeholder => '#시리즈1 #시리즈2 ...';

  @override
  String get detail_page_label => '레이블 (# 여러 개)';

  @override
  String get detail_page_label_placeholder => '#레이블1 #레이블2 ...';

  @override
  String get detail_page_maker => '제작사 (# 여러 개)';

  @override
  String get detail_page_maker_placeholder => '#제작사1 #제작사2 ...';

  @override
  String get detail_page_paste_url => 'URL 붙여넣기';

  @override
  String get detail_page_fetch_title => 'URL에서 제목 가져오기';

  @override
  String get detail_page_list => '리스트';

  @override
  String get detail_page_memo => '메모';

  @override
  String get detail_page_fetch_title_fail => '제목을 찾을 수 없습니다.';

  @override
  String get detail_page_fetch_page_fail => '페이지를 불러오지 못했습니다.';

  @override
  String get detail_page_ex => '오류가 발생했습니다.';

  @override
  String get detail_page_delete_confirm01 => '이 항목을 삭제하시겠습니까?';

  @override
  String get detail_page_delete_confirm02 => '이 작업은 되돌릴 수 없습니다.';

  @override
  String get detail_page_url_unable => '잘못된 URL';

  @override
  String get detail_page_review_confirm01 => 'ArchiVe가 마음에 드시나요?';

  @override
  String get detail_page_review_confirm02 => '리뷰로 응원해 주시면 큰 힘이 됩니다.';

  @override
  String get detail_page_review_contact_support => '의견/버그 신고';

  @override
  String get detail_page_review_later => '나중에';

  @override
  String get detail_page_review_now => '리뷰 작성';

  @override
  String get detail_page_mail_subject => 'subject=ArchiVe Feedback';

  @override
  String get detail_page_fetching_thumbnail => '썸네일을 가져오는 중...';

  @override
  String get search_page_cast => '출연';

  @override
  String get search_page_genre => '장르';

  @override
  String get search_page_series => '시리즈';

  @override
  String get search_page_label => '레이블';

  @override
  String get search_page_maker => '제작사';

  @override
  String get search_page_search => '검색';

  @override
  String get search_page_select_category => '카테고리 선택';

  @override
  String get search_page_more => '더보기';

  @override
  String get search_page_fold => '접기';

  @override
  String get search_page_search_title => '제목으로 검색';

  @override
  String get search_page_premium_title => '태그 여러 개 선택 ★';

  @override
  String get search_page_premium_description =>
      '여러 카테고리로 검색 기능은\n프리미엄 사용자만 이용할 수 있습니다.';

  @override
  String get search_page_segment_button_app => '앱 내';

  @override
  String get search_page_segment_button_web => '웹';

  @override
  String get search_page_text_empty => '검색어를 입력하세요';

  @override
  String get search_page_web_title => '웹 검색';

  @override
  String get search_page_search_word => '웹 검색';

  @override
  String get search_page_hint_web_1 => '광고 차단 기능으로 쾌적 검색';

  @override
  String get search_page_hint_web_2 => '예: 애니메이션 OP';

  @override
  String get search_page_hint_web_3 => '앱 내 브라우저로 빠른 동영상 수집';

  @override
  String get search_page_hint_web_4 => '예: 라이브 2026';

  @override
  String get search_page_hint_web_5 => '즐겨찾는 사이트 깊게 탐색';

  @override
  String get search_page_hint_web_6 => '예: 간단 레시피';

  @override
  String get search_page_select_site => '즐겨찾는 사이트';

  @override
  String get search_page_select_site_help_title => '사이트 필터';

  @override
  String get search_page_select_site_help_description =>
      '특정 사이트로 동영상 검색을 좁힐 수 있습니다. 즐겨찾는 동영상 사이트를 등록하면 해당 사이트 내에서만 검색이 가능합니다. 아래 목록에서 사이트를 선택하고 검색 버튼을 누르세요.';

  @override
  String get search_page_open_site => '사이트 열기';

  @override
  String get search_page_modify_favorite => '즐겨찾기 수정';

  @override
  String get search_page_site_name => '사이트 이름';

  @override
  String get search_page_input_all => '모든 항목을 입력하세요';

  @override
  String get search_page_add_favorite => '즐겨찾기 사이트 추가';

  @override
  String get search_page_random_loading => '오늘의 추천을 선택하는 중…';

  @override
  String get search_page_random_this => '오늘의 추천!';

  @override
  String get search_page_random_again => '다시 돌리기';

  @override
  String get search_result_page_site_saved => '사이트가 저장되었습니다';

  @override
  String get search_result_page_saving_as_item => '항목 저장';

  @override
  String get search_result_page_saving_list => '저장할 리스트';

  @override
  String get search_result_page_url_already_saved => '이미 저장된 URL입니다';

  @override
  String get search_result_page_url_already_saved_offline_prompt =>
      '이 작품을 오프라인용으로 다운로드하시겠습니까?';

  @override
  String get search_result_page_url_already_saved_and_downloaded =>
      '이 작품은 이미 저장 & 다운로드되었습니다';

  @override
  String get download_retry => '다시 시도';

  @override
  String get player_minimize => '미니 플레이어로 전환';

  @override
  String get player_close => '닫기';

  @override
  String get player_speed => '재생 속도';

  @override
  String player_speed_x(String v) {
    return '${v}x';
  }

  @override
  String get player_speed_custom => '사용자 지정';

  @override
  String get player_bookmarks => '북마크';

  @override
  String get player_bookmarks_empty => '아직 북마크가 없습니다';

  @override
  String get browser_video_size => '크기';

  @override
  String get browser_video_size_unknown => '크기 알 수 없음';

  @override
  String get browser_video_quality => '화질';

  @override
  String get browser_tab_max_reached => '탭 상한에 도달했습니다. 기존 탭을 닫고 새 탭을 여세요.';

  @override
  String get browser_tabs_title => '탭';

  @override
  String get browser_new_tab => '새 탭';

  @override
  String get offline_quality_title => '오프라인 화질';

  @override
  String get offline_quality_desc => '다운로드할 동영상의 화질을 선택하세요';

  @override
  String get offline_quality_none => '오프라인 다운로드 안 함';

  @override
  String get offline_quality_audio_only => '오디오만';

  @override
  String get download_notification_running => '다운로드 중';

  @override
  String get download_notification_complete => '다운로드 완료';

  @override
  String get download_notification_error => '다운로드 실패';

  @override
  String get download_notification_paused => '일시정지됨';

  @override
  String get download_notification_permission_title => '백그라운드 다운로드에는 알림이 필요합니다';

  @override
  String get download_notification_permission_body =>
      '알림이 허용되지 않으면 앱을 벗어날 때 다운로드가 중단됩니다. 특히 모바일 데이터에서 그렇습니다. 설정에서 알림을 켜주세요.';

  @override
  String get search_result_page_has_saved => '항목이 저장되었습니다';

  @override
  String search_result_page_delete_site(Object siteName) {
    return '\"$siteName\"을(를) 즐겨찾기에서 삭제하시겠습니까?';
  }

  @override
  String get search_result_page_new_list => '새 리스트';

  @override
  String get search_result_page_input_list_name => '리스트 이름 입력';

  @override
  String get search_result_page_list_already_exists => '같은 이름의 리스트가 이미 존재합니다';

  @override
  String get search_result_page_history => '기록';

  @override
  String get search_result_page_ad_remainder01 => '다음 저장 후 광고가 표시됩니다';

  @override
  String get search_result_page_ad_remainder02 => '광고 표시';

  @override
  String get analytics => '통계';

  @override
  String get analytics_page_summary => '개요';

  @override
  String analytics_page_item_count(Object totalWorks) {
    return '저장된 항목: $totalWorks';
  }

  @override
  String get analytics_page_recent_additions => '최근 추가된 항목';

  @override
  String analytics_page_piechart_others(Object percent) {
    return '기타\n$percent%';
  }

  @override
  String get analytics_page_view_count_top5 => '조회수 TOP 5';

  @override
  String get analytics_page_no_view_records_title => '아직 조회 기록이 없습니다';

  @override
  String get analytics_page_no_view_records_hint => '작품 상세에서 조회수를 기록하면 표시됩니다';

  @override
  String get analytics_page_no_data => '데이터가 없습니다';

  @override
  String get analytics_page_evaluation => '평가';

  @override
  String get analytics_page_cast => '출연';

  @override
  String get analytics_page_genre => '장르';

  @override
  String get analytics_page_series => '시리즈';

  @override
  String get analytics_page_label => '레이블';

  @override
  String get analytics_page_maker => '제작사';

  @override
  String get analytics_page_premium_title => '통계 ★';

  @override
  String get analytics_page_premium_description =>
      '통계 기능은 ArchiVe Premium에서\n이용할 수 있습니다.\n업그레이드 후 사용해 주세요.';

  @override
  String get analytics_page_premium_button => '프리미엄 상세 보기';

  @override
  String analytics_page_list_value(Object entry, Object percent) {
    return '$percent% ($entry개)';
  }

  @override
  String get analytics_page_count => '(조회)';

  @override
  String analytics_page_toolchip_count(Object rod) {
    return '$rod회 조회';
  }

  @override
  String get analytics_page_no_title => '제목 없음';

  @override
  String get analytics_page_item_count_top5 => '항목 수 TOP 5';

  @override
  String get analytics_page_kpi_saved_count => '저장 수';

  @override
  String get analytics_page_kpi_total_view_count => '총 시청 횟수';

  @override
  String get analytics_page_kpi_rating_rate => '평가율';

  @override
  String get analytics_page_most_watched => '최다 시청';

  @override
  String analytics_page_view_times(Object count) {
    return '$count회 시청';
  }

  @override
  String analytics_page_total_view_subtitle(Object count) {
    return '총 시청 횟수: $count회';
  }

  @override
  String analytics_page_rated_subtitle(Object ratedCount, Object total) {
    return '평가됨 $ratedCount / $total개';
  }

  @override
  String get analytics_page_unit_items => '개';

  @override
  String analytics_page_ranked_row_stat(Object count, Object percent) {
    return '$percent%  $count개';
  }

  @override
  String analytics_page_times_unit(Object count) {
    return '$count회';
  }

  @override
  String get analytics_page_view_count_by_rating => '평가별 시청 횟수';

  @override
  String get analytics_page_saved_by_list => '리스트별 저장 수';

  @override
  String analytics_page_list_count_subtitle(Object count) {
    return '$count개 리스트';
  }

  @override
  String analytics_page_type_count_subtitle(Object count) {
    return '$count종류';
  }

  @override
  String get settings => '설정';

  @override
  String get settings_page_dark_mode => '다크 모드';

  @override
  String get settings_page_theme_color => '테마 색상';

  @override
  String get settings_page_theme_color_orange => '오렌지';

  @override
  String get settings_page_theme_color_random => '랜덤';

  @override
  String get settings_page_theme_color_green => '그린';

  @override
  String get settings_page_theme_color_blue => '블루';

  @override
  String get settings_page_theme_color_white => '화이트';

  @override
  String get settings_page_theme_color_red => '레드';

  @override
  String get settings_page_theme_color_yellow => '옐로우';

  @override
  String get settings_page_thumbnail_visibility => '리스트 썸네일 표시';

  @override
  String get settings_page_save_status => '아이템 수';

  @override
  String get settings_page_offline_videos => '오프라인 동영상';

  @override
  String get settings_page_offline_total_size => '오프라인 총 용량';

  @override
  String get settings_page_save_count => '북마크';

  @override
  String get settings_page_watch_count => '오늘 조회수';

  @override
  String settings_page_watch_ad_today(Object watchedAdsToday) {
    return '$watchedAdsToday / 5';
  }

  @override
  String get settings_page_watch_ad => '광고 보기 (+1 슬롯)';

  @override
  String settings_page_watch_ad_with_count(int watched, int limit) {
    return '광고 보기 +1 슬롯 (오늘: $watched/$limit)';
  }

  @override
  String get settings_page_ad_limit_reached => '오늘 광고 한도에 도달했습니다';

  @override
  String get settings_page_already_purchased => '이미 구매되었습니다.';

  @override
  String get settings_page_premium => 'ArchiVe Premium';

  @override
  String get settings_page_app_version => '앱 버전';

  @override
  String get settings_page_plivacy_policy => '개인정보 처리방침';

  @override
  String get settings_page_disable_link => '링크를 열 수 없습니다';

  @override
  String get settings_page_terms => '이용 약관 (Apple 표준 EULA)';

  @override
  String get settings_page_save_count_increased => '저장 한도가 +1 증가했습니다';

  @override
  String get setting_page_unlimited => '무제한';

  @override
  String view_counter_view_count(Object viewCount) {
    return '조회 $viewCount';
  }

  @override
  String get random_image_no_image => '이미지를 불러올 수 없습니다';

  @override
  String get random_image_change_list_name => '리스트 이름 변경';

  @override
  String get random_image_change_list_name_dialog => '리스트 이름 변경';

  @override
  String get random_image_change_list_name_hint => '리스트 이름 입력';

  @override
  String get random_image_change_list_name_confirm => '변경';

  @override
  String get random_image_delete_list => '리스트 삭제';

  @override
  String get random_image_delete_list_dialog => '이 리스트를 삭제하시겠습니까?';

  @override
  String get random_image_delete_list_dialog_description =>
      '이 리스트의 항목도 함께 삭제됩니다.';

  @override
  String get random_image_delete_list_confirm => '삭제';

  @override
  String get premium_detail_premium_title => 'ArchiVe Premium';

  @override
  String get premium_detail_premium_item01 => '무제한 저장';

  @override
  String get premium_detail_premium_item01_desc =>
      '무료 플랜의 상한을 해제. 수천 개의 컬렉션도 쾌적하게 관리 가능';

  @override
  String get premium_detail_premium_item02 => '골드 테마';

  @override
  String get premium_detail_premium_item02_desc =>
      'Premium 전용 골드 컬러 스킴을 앱 전체에 적용';

  @override
  String get premium_detail_premium_item03 => '이미지 추가 & 썸네일 변경';

  @override
  String get premium_detail_premium_item03_desc =>
      '작품마다 참고 이미지를 추가하고 원하는 이미지를 그리드 썸네일로 설정 가능';

  @override
  String get premium_detail_premium_item04 => '다중 태그 빠른 검색';

  @override
  String get premium_detail_premium_item04_desc => '출연자·장르·시리즈 등을 조합하여 필터링';

  @override
  String get premium_detail_premium_item05 => '통계 & 분석 기능';

  @override
  String get premium_detail_premium_item05_desc =>
      '평점 분포, 조회수 TOP5, 출연자/태그별 랭킹을 그래프로 시각화';

  @override
  String get premium_detail_premium_item06 => '광고 완전 제거';

  @override
  String get premium_detail_premium_item06_desc =>
      '저장이나 시청 중에 표시되는 모든 광고를 숨겨 집중할 수 있는 UX 제공';

  @override
  String get premium_detail_premium_item07 => '고급 동영상 플레이어';

  @override
  String get premium_detail_premium_item07_desc =>
      'A-B 반복, 북마크, 음성만 재생, 슬립 타이머로 원하는 장면을 편하게';

  @override
  String get unlock_sheet_title => '사용할 수 있게 된 기능';

  @override
  String get unlock_sheet_hint => '이 표시가 있는 곳에서 바로 사용해 보세요';

  @override
  String get premium_detail_note => '3일 무료 체험 후 자동으로 결제됩니다.\n언제든 취소할 수 있습니다.';

  @override
  String get premium_detail_restore_not_found => '구매 내역을 찾을 수 없습니다';

  @override
  String get premium_detail_free_trial_badge => '3일 무료';

  @override
  String get premium_detail_start_trial => '3일 무료로 시작';

  @override
  String premium_detail_price_after_trial(Object price) {
    return '이후 $price / 월';
  }

  @override
  String get premium_detail_restore_button => '구매 복원';

  @override
  String get premium_detail_purchase_complete => '프리미엄 구매가 완료되었습니다!';

  @override
  String get premium_detail_restart_message => '프리미엄 기능이 활성화되었습니다.\n앱이 재시작됩니다.';

  @override
  String get tutorial => '튜토리얼';

  @override
  String get tutorial_01 => '먼저 리스트를 만들어 보세요.';

  @override
  String get tutorial_02 => '방금 만든 리스트를 열어보세요.';

  @override
  String get tutorial_03 => '+ 버튼을 눌러 항목을 추가하세요.';

  @override
  String get tutorial_04 => '영상 또는 콘텐츠의 URL을 입력하세요.';

  @override
  String get tutorial_05 => '이 버튼을 눌러 제목을 자동으로 가져오세요.';

  @override
  String get tutorial_06 => '마지막으로 저장하여 리스트에 추가하세요.';

  @override
  String get start_tutorial_dialog => '튜토리얼을 다시 시작하시겠습니까?';

  @override
  String get start_tutorial_dialog_description => '리스트 생성 단계부터 다시 안내합니다.';

  @override
  String get completed_tutorial => '튜토리얼 완료!\n수고하셨습니다!';

  @override
  String get tutorial_list_name => '나중에 보기';

  @override
  String get tutorial_slide_title_01 => '다운로드 없이\n영상 관리';

  @override
  String get tutorial_slide_dict_01 => '저장 공간을 사용하지 않고\n무제한으로 영상 수집';

  @override
  String get tutorial_slide_image_01 => 'assets/tutorial/english01.png';

  @override
  String get tutorial_slide_title_02 => '[2단계로 간편하게]\n1. URL 복사';

  @override
  String get tutorial_slide_dict_02 => '영상 사이트에서 공유 링크 또는\n브라우저 URL을 복사하세요';

  @override
  String get tutorial_slide_image_02 => 'assets/tutorial/english02.png';

  @override
  String get tutorial_slide_title_03 => '[2단계로 간편하게]\n2. URL 저장';

  @override
  String get tutorial_slide_dict_03 => '붙여넣기만 하면 저장 완료\n평가, 태그, 메모도 추가 가능';

  @override
  String get tutorial_slide_image_03 => 'assets/tutorial/english03.png';

  @override
  String get tutorial_slide_title_04 => '앱 내 검색';

  @override
  String get tutorial_slide_dict_04 => '제목이나 태그로\n저장한 영상을 즉시 찾기';

  @override
  String get tutorial_slide_image_04 => 'assets/tutorial/english04.png';

  @override
  String get tutorial_slide_title_05 => '웹 검색';

  @override
  String get tutorial_slide_dict_05 => '앱 내 브라우저로\n바로 탐색하고 저장';

  @override
  String get tutorial_slide_image_05 => 'assets/tutorial/english05.png';

  @override
  String get tutorial_slide_title_06 => '무한한 가능성';

  @override
  String get tutorial_slide_dict_06 => '나만의 영상 컬렉션을 만들어 보세요!';

  @override
  String get tutorial_slide_image_06 => 'assets/tutorial/english06.png';

  @override
  String get tutorial_slide_next => '다음';

  @override
  String get tutorial_slide_start => '시작하기';

  @override
  String get share_saved => '공유에서 저장했습니다';

  @override
  String get share_already_saved => '이 URL은 이미 저장되어 있습니다';

  @override
  String get community_tags_consent_title => '「모두의 태그」에 참여하시겠어요?';

  @override
  String get community_tags_consent_body =>
      '저장한 작품의 URL·제목·태그(출연자·장르·시리즈·레이블·제작사)를 익명으로 집계하여 태그 제안에 활용합니다. 다른 사람이 같은 작품이나 비슷한 작품에 붙인 태그도 제안받을 수 있습니다.\n\n- 메모·평가·리스트 이름은 보내지 않습니다\n- 3명 이상이 붙인 태그만 제안에 사용됩니다\n- 설정에서 언제든지 그만둘 수 있습니다 (그만두면 보낸 태그는 집계에서 제거됩니다)';

  @override
  String get community_tags_consent_accept => '참여하기';

  @override
  String get community_tags_consent_decline => '참여하지 않기';

  @override
  String get settings_page_community_tags => '「모두의 태그」에 참여';

  @override
  String get settings_page_community_tags_desc =>
      '작품의 태그를 익명으로 공유하여 태그 제안의 정확도를 높입니다';

  @override
  String get detail_page_ai_from_community => '모두의 태그';

  @override
  String get duplicate_url_title => '이미 저장되어 있습니다';

  @override
  String get duplicate_url_message => '이 URL의 작품이 이미 저장되어 있습니다. 덮어쓰시겠습니까?';

  @override
  String get duplicate_url_overwrite => '덮어쓰기';

  @override
  String get duplicate_url_overwritten => '덮어썼습니다';

  @override
  String get share_dialog_title => 'ArchiVe에 저장';

  @override
  String get share_list_section => '저장할 목록';

  @override
  String get share_title_hint => '제목을 입력';

  @override
  String get clipboard_dialog_title => '클립보드의 URL을 추가하시겠습니까?';

  @override
  String get ranking_page_add_item => '아이템 추가';

  @override
  String get search_page_url_cant_open => '이 URL을 열 수 없습니다';

  @override
  String get premium_detail_plan_monthly => '월간';

  @override
  String get premium_detail_plan_annual => '연간';

  @override
  String get premium_detail_best_value => '추천';

  @override
  String premium_detail_save_percent(String percent) {
    return '$percent% 할인';
  }

  @override
  String get premium_detail_per_month => '/ 월';

  @override
  String get premium_detail_per_year => '/ 년';

  @override
  String premium_detail_price_after_trial_yearly(String price) {
    return '이후 $price / 년';
  }

  @override
  String get settings_page_free_plan => '무료 플랜';

  @override
  String get settings_page_current_plan => '현재 플랜';

  @override
  String get settings_page_premium_details_link => '저장 한도 해제 및 자세히 보기';

  @override
  String get settings_page_section_appearance => '외관';

  @override
  String get settings_page_section_about => '앱 정보';

  @override
  String get settings_page_section_legal => '법적 정보';

  @override
  String get settings_page_period_monthly => '월간';

  @override
  String get settings_page_period_annual => '연간';

  @override
  String get settings_page_theme_color_pink => '핑크';

  @override
  String get settings_page_theme_color_purple => '보라';

  @override
  String get settings_page_theme_color_teal => '청록';

  @override
  String get login_page_title => '로그인';

  @override
  String get login_page_description => 'ArchiVe Pro 기능을 사용하려면 로그인하세요.';

  @override
  String get login_with_apple => 'Apple로 로그인';

  @override
  String get login_with_google => 'Google로 로그인';

  @override
  String get login_failed => '로그인에 실패했습니다';

  @override
  String get logout => '로그아웃';

  @override
  String get logout_confirm => '로그아웃하시겠습니까?';

  @override
  String get settings_page_section_account => '계정';

  @override
  String get settings_page_not_signed_in => '로그인되어 있지 않음';

  @override
  String get pro_detail_title => 'ArchiVe Pro';

  @override
  String get pro_detail_subtitle => '모든 프리미엄 기능 외에 다음 기능 제공';

  @override
  String get pro_detail_feature_all_premium => '프리미엄 플랜의 모든 기능';

  @override
  String get pro_detail_feature_all_premium_desc =>
      '프리미엄의 기능 (무제한 저장, 통계, 다중 태그 검색, 광고 제거, 골드 테마 등)을 모두 포함합니다';

  @override
  String get pro_detail_feature_cloud_sync => '클라우드 동기화';

  @override
  String get pro_detail_feature_cloud_sync_desc =>
      '클라우드로 여러 기기 간 컬렉션을 자동 동기화. 기기 변경 시에도 그대로 유지';

  @override
  String get pro_detail_feature_ai_tagging => '태그 제안';

  @override
  String get pro_detail_feature_ai_tagging_desc =>
      'URL과 제목을 바탕으로 AI가 장르·출연자·시리즈 등을 제안하며, 모두의 태그도 참고합니다 (무제한)';

  @override
  String get pro_detail_feature_ai_recommend => 'AI 추천 키워드';

  @override
  String get pro_detail_feature_ai_recommend_desc =>
      '라이브러리 경향을 바탕으로 다음에 검색할 키워드를 AI가 추천';

  @override
  String get pro_detail_feature_monthly_report => 'AI 월간 보고서';

  @override
  String get pro_detail_feature_monthly_report_desc =>
      '지난달의 시청 및 즐겨찾기 경향을 AI가 요약한 리포트를 매월 생성';

  @override
  String get pro_detail_feature_public_sharing => '공개 목록 공유';

  @override
  String get pro_detail_feature_public_sharing_desc =>
      '즐겨찾기 목록을 URL로 다른 사용자와 공유 가능';

  @override
  String get pro_detail_feature_theme_teal => '청록 테마';

  @override
  String get pro_detail_feature_theme_teal_desc => 'Pro 전용 청록 컬러 스킴을 앱 전체에 적용';

  @override
  String get plans_page_title => '플랜';

  @override
  String get plans_page_current_badge => '현재';

  @override
  String get plans_page_includes_premium => '모든 Premium 기능 포함';

  @override
  String get detail_page_ai_suggest => '태그 제안';

  @override
  String get detail_page_ai_suggest_dialog_title => '태그 제안';

  @override
  String get detail_page_ai_suggest_dialog_hint => '추천 태그입니다! 적용할 태그를 선택해 주세요.';

  @override
  String get detail_page_ai_apply => '적용';

  @override
  String get detail_page_ai_no_suggestions => '제안된 태그가 없습니다';

  @override
  String get detail_page_ai_from_library => '기존 태그에서';

  @override
  String get detail_page_ai_daily_limit_title => '오늘의 태그 제안 한도에 도달했습니다';

  @override
  String get detail_page_ai_daily_limit_body =>
      '태그 제안은 무료판 / Premium 요금제에서 하루 1회 이용할 수 있습니다.\nPro 요금제라면 무제한으로 사용할 수 있습니다.';

  @override
  String get detail_page_ai_upgrade_pro => 'Pro 요금제 보기';

  @override
  String get detail_page_ai_loading => '태그 제안 중...';

  @override
  String get detail_page_ai_error => '태그 제안 오류';

  @override
  String get share_title => '목록 공유';

  @override
  String get share_loading => '공유 중...';

  @override
  String get share_url_label => '공유 URL';

  @override
  String get share_copy => '복사';

  @override
  String get share_copied => '복사됨';

  @override
  String get share_unshare => '공유 해제';

  @override
  String get share_unshare_confirm => '이 목록의 공유를 해제하시겠습니까?';

  @override
  String get share_create_action => '이 목록 공유';

  @override
  String get share_error => '공유 오류';

  @override
  String get share_open_url => '공유 URL 열기';

  @override
  String get share_description => 'URL이 있는 사람은 누구나 이 목록을 볼 수 있습니다 (읽기 전용)';

  @override
  String get share_limit_notice => '최대 200개 항목이 공유됩니다';

  @override
  String get analytics_monthly_report_title => 'AI 요약';

  @override
  String get analytics_monthly_report_show => 'AI 월간 보고서 표시';

  @override
  String analytics_monthly_report_subtitle(int days) {
    return '최근 $days일 요약';
  }

  @override
  String get analytics_monthly_report_generate => '요약 생성';

  @override
  String get analytics_monthly_report_regenerate => '다시 생성';

  @override
  String get analytics_monthly_report_loading => 'AI가 분석 중입니다...';

  @override
  String get analytics_monthly_report_empty =>
      '버튼을 누르면 AI가 이번 달 아카이브 활동을 요약합니다.';

  @override
  String get analytics_monthly_report_error => '보고서 오류';

  @override
  String get analytics_monthly_report_cached => '캐시에서';

  @override
  String get search_result_loading => '로딩 중';

  @override
  String get grid_page_move_action => '이동';

  @override
  String get grid_page_move_to_list_title => '이동할 목록 선택';

  @override
  String get grid_page_move_done => '개 항목 이동됨';

  @override
  String get undo => '실행 취소';

  @override
  String get settings_page_theme_color_gold => '골드';

  @override
  String get plans_page_premium_short => '프리미엄';

  @override
  String get plans_page_pro_short => 'Pro';

  @override
  String subscription_prompt_body(String planName, String feature) {
    return '$planName 플랜에서는 $feature 이용할 수 있습니다.';
  }

  @override
  String subscription_prompt_question(String planName) {
    return '$planName 플랜 상세를 확인할까요?';
  }

  @override
  String subscription_prompt_confirm(String planName) {
    return '$planName 상세 보기';
  }

  @override
  String get purchase_feature_custom_thumbnail => '썸네일 추가와 변경을';

  @override
  String get purchase_feature_analytics => '통계 및 분석 기능을';

  @override
  String get purchase_feature_player_extras => '플레이어의 볼륨 조절과 슬립 타이머를';

  @override
  String get purchase_feature_save_limit => '저장 수 제한 해제를';

  @override
  String get purchase_feature_theme_gold => '골드 테마 색상 적용을';

  @override
  String get purchase_feature_theme_teal => '청록 테마 색상 적용을';

  @override
  String get purchase_feature_cloud_backup => '클라우드 백업을';

  @override
  String get purchase_feature_cloud_restore => '백업 복원을';

  @override
  String get purchase_feature_public_sharing => '목록 공유와 공개를';

  @override
  String get purchase_feature_ai_monthly_report => 'AI 월간 보고서 생성을';

  @override
  String get purchase_feature_ai_recommend => 'AI 추천 키워드 생성을';

  @override
  String get purchase_feature_ai_tagging_unlimited => '태그 제안 무제한 이용을';

  @override
  String get purchase_feature_multi_tag_search => '여러 태그를 조합한 필터 검색을';

  @override
  String get plans_page_free_short => '무료';

  @override
  String get plans_page_free_price => '₩0';

  @override
  String get plans_page_free_item01 => '100개까지 저장 가능';

  @override
  String get plans_page_free_item02 => '광고 시청으로 5개/일 확장';

  @override
  String get plans_page_free_item03 => '단일 태그 검색';

  @override
  String get plans_page_free_item04 => '광고 표시';

  @override
  String get share_pro_required_title => 'Pro 요금제 전용 기능';

  @override
  String get share_pro_required_description => '공개 목록 공유는 Pro 요금제 구매가 필요합니다.';

  @override
  String get share_pro_required_action => 'Pro 요금제 보기';

  @override
  String get pro_locked_badge => 'Pro 전용';

  @override
  String get pro_locked_unlock => 'Pro로 잠금 해제';

  @override
  String get apple_signin_warning_title => 'Apple 계정으로 로그인하시겠습니까?';

  @override
  String get apple_signin_warning_description =>
      'Apple 계정은 Android 기기에서 로그인할 수 없어 데이터가 플랫폼 간 공유되지 않습니다. 여러 기기를 사용한다면 Google 계정을 권장합니다.';

  @override
  String get apple_signin_warning_continue => 'Apple로 계속';

  @override
  String get login_page_android_migration_note =>
      'iPhone에서 Android로 기기를 변경할 예정이라면 Google로 로그인해 주세요. Apple 계정은 Android에서 로그인할 수 없어 백업을 복원할 수 없습니다.';

  @override
  String get settings_page_manage_subscription => '구독 관리';

  @override
  String get search_page_ai_recommend_title => 'AI 추천';

  @override
  String get search_page_ai_recommend_subtitle => '라이브러리 기반 키워드 제안';

  @override
  String get search_page_ai_recommend_generate => '추천 받기';

  @override
  String get search_page_ai_recommend_refresh => '다시 생성';

  @override
  String get search_page_ai_recommend_loading => 'AI가 분석 중...';

  @override
  String get search_page_ai_recommend_error => '추천 가져오기 실패';

  @override
  String get search_page_ai_recommend_empty =>
      '저장된 항목이 부족합니다. 항목을 더 추가한 후 다시 시도해 주세요.';

  @override
  String get search_page_ai_recommend_intro =>
      '버튼을 누르면 저장한 라이브러리에서 관련 키워드를 AI가 제안합니다.';

  @override
  String get tutorial_tips_title => '작품을 추가하는 방법은 더 있습니다';

  @override
  String get tutorial_tips_share_title => '기기의 공유 기능으로 추가';

  @override
  String get tutorial_tips_share_desc =>
      '다른 앱의 공유 메뉴에서 ArchiVe를 선택하면 보고 있는 페이지를 그대로 저장할 수 있습니다. (기기에 따라 사용할 수 없는 경우가 있습니다.)';

  @override
  String get tutorial_tips_browser_title => '브라우저의 저장 버튼으로 추가';

  @override
  String get tutorial_tips_browser_desc =>
      '앱 내 브라우저에서 찾은 동영상은 저장 버튼만 누르면 리스트에 모을 수 있습니다.';

  @override
  String get tutorial_tips_footer => '꼭 활용해 보세요!';

  @override
  String get tutorial_tips_start => '시작하기';

  @override
  String get settings_page_display_names => '평가 이름·태그 이름 변경';

  @override
  String get settings_page_display_names_desc => '비워 두면 기본 이름으로 돌아갑니다.';

  @override
  String settings_page_rating_name_n(int n) {
    return '평가 $n';
  }

  @override
  String settings_page_tag_name_n(int n) {
    return '태그 $n';
  }

  @override
  String get settings_page_display_names_saved => '표시 이름을 저장했습니다';

  @override
  String detail_page_tag_multi(String name) {
    return '$name (# 여러 개)';
  }

  @override
  String detail_page_tag_placeholder(String name) {
    return '#${name}1 #${name}2 ...';
  }

  @override
  String get home_widget_remove => '제거';

  @override
  String get pro_detail_purchase_complete => 'Pro 구매가 완료되었습니다!';

  @override
  String get pro_detail_restart_message => 'Pro 기능이 활성화되었습니다.\n앱이 재시작됩니다.';
}
