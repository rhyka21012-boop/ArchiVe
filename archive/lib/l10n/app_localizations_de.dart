// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class L10nDe extends L10n {
  L10nDe([String locale = 'de']) : super(locale);

  @override
  String get app_title => 'ArchiVe';

  @override
  String get version => 'v2.0';

  @override
  String get critical => 'Kritisch';

  @override
  String get normal => 'Normal';

  @override
  String get maniac => 'Maniac';

  @override
  String get unrated => 'Unbewertet';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get back => 'Zurück';

  @override
  String get add => 'Hinzufügen';

  @override
  String get delete => 'Löschen';

  @override
  String get save => 'Speichern';

  @override
  String get reload => 'Neu laden';

  @override
  String get all_item_list_name => 'Alle Einträge';

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String get clear => 'Löschen';

  @override
  String get favorite => 'Favorit';

  @override
  String get url => 'URL';

  @override
  String get title => 'Titel';

  @override
  String get no_select => 'Keine';

  @override
  String get modify => 'Bearbeiten';

  @override
  String get close => 'Schließen';

  @override
  String get skip => 'Überspringen';

  @override
  String get save_limit_dialog_title => 'Speicherlimit erreicht';

  @override
  String get save_limit_dialog_status_label => 'Gespeichert';

  @override
  String get save_limit_dialog_premium_detail => 'Premium-Details anzeigen';

  @override
  String get save_limit_loading_ad => 'Werbung wird geladen...';

  @override
  String get main_page_lists => 'Listen';

  @override
  String get main_page_search => 'Suchen';

  @override
  String get main_page_browser => 'Browser';

  @override
  String get browser_home_url_hint => 'URL eingeben oder suchen';

  @override
  String get browser_home_history => 'Verlauf';

  @override
  String get browser_home_history_empty => 'Noch kein Verlauf';

  @override
  String get browser_home_history_clear => 'Löschen';

  @override
  String get browser_home_history_clear_confirm => 'Gesamten Verlauf löschen?';

  @override
  String get browser_home_favorites => 'Favoriten';

  @override
  String get browser_open_in_external => 'Im externen Browser öffnen';

  @override
  String get settings_page_feedback => 'Feedback & Wünsche';

  @override
  String get feedback_page_description =>
      'Melde Fehler oder schreib uns, welche Funktion du dir wünschst. Wir lesen alles und verbessern die App damit.';

  @override
  String get feedback_category_bug => 'Fehler';

  @override
  String get feedback_category_request => 'Wunsch';

  @override
  String get feedback_category_other => 'Sonstiges';

  @override
  String get feedback_message_hint => 'Nachricht eingeben';

  @override
  String get feedback_message_label => 'Nachricht';

  @override
  String get feedback_contact_label => 'Antwort-E-Mail (optional)';

  @override
  String get feedback_contact_note =>
      'Nur nötig, wenn du eine Antwort möchtest';

  @override
  String get feedback_info_note =>
      'App-Version, Betriebssystem und aktueller Tarif werden mitgesendet.';

  @override
  String get feedback_send => 'Senden';

  @override
  String get feedback_sent =>
      'Danke für dein Feedback! Der Entwickler liest jede Nachricht.';

  @override
  String get feedback_failed =>
      'Senden fehlgeschlagen. Bitte prüfe deine Verbindung und versuche es erneut.';

  @override
  String get feedback_too_many =>
      'Du hast in kurzer Zeit mehrere Nachrichten gesendet. Bitte versuche es später erneut.';

  @override
  String get browser_block_hijack => 'Unerwünschte Weiterleitungen blockieren';

  @override
  String get browser_block_hijack_desc =>
      'Verhindert, dass unsichtbare Werbung beim Tippen neue Tabs öffnet oder auf andere Seiten weiterleitet';

  @override
  String get browser_hijack_blocked =>
      'Weiterleitung zu einer externen Seite blockiert';

  @override
  String get browser_hijack_open => 'Öffnen';

  @override
  String get remove_ads_promo_message => 'Werbung entfernen?';

  @override
  String get remove_ads_promo_action => 'Premium';

  @override
  String get remove_ads_promo_feature => 'alle Anzeigen ausblenden';

  @override
  String remove_ads_promo_daily(String daily) {
    return 'Werbefrei für etwa $daily pro Tag';
  }

  @override
  String remove_ads_promo_plus(String price) {
    return 'Keine Werbung + unbegrenzt speichern für $price/Monat';
  }

  @override
  String remove_ads_promo_simple(String price) {
    return 'Alle Werbung ausblenden für $price/Monat';
  }

  @override
  String get browser_open_in_external_failed =>
      'Konnte nicht im externen Browser geöffnet werden';

  @override
  String get main_page_analytics => 'Analyse';

  @override
  String get main_page_settings => 'Einstellungen';

  @override
  String get main_page_update_info => 'Update-Hinweis';

  @override
  String get main_page_update_later => 'Später';

  @override
  String get main_page_update_now => 'Aktualisieren';

  @override
  String get list_page_home => 'Start';

  @override
  String get list_page_my_list => 'Meine Listen';

  @override
  String get list_page_my_ranking => 'Meine Rankings';

  @override
  String get list_page_make_list => 'Liste erstellen';

  @override
  String get list_page_add_list => 'Liste hinzufügen';

  @override
  String get list_page_input_list_name => 'Listennamen eingeben';

  @override
  String get reset => 'Zurücksetzen';

  @override
  String get list_page_rating_rename_title => 'Bewertung umbenennen';

  @override
  String get list_page_reorder => 'Sortieren';

  @override
  String get list_page_customize => 'Startseite anpassen';

  @override
  String get home_widget_add_title => 'Widget hinzufügen';

  @override
  String get home_widget_open_tabs => 'Geöffnete Seiten';

  @override
  String get home_widget_open_tabs_desc =>
      'Zeigt eine der im Browser geöffneten Seiten';

  @override
  String get home_widget_open_tabs_empty => 'Keine geöffneten Seiten';

  @override
  String get home_widget_continue => 'Weiterschauen';

  @override
  String get home_widget_continue_desc =>
      'Ein teilweise angesehenes Video fortsetzen';

  @override
  String get home_widget_continue_empty => 'Nichts zum Weiterschauen';

  @override
  String get home_widget_random => 'Zufallsauswahl';

  @override
  String get home_widget_random_desc =>
      'Zeigt ein zufälliges gespeichertes Element';

  @override
  String get home_widget_random_empty => 'Noch keine gespeicherten Einträge';

  @override
  String get home_widget_download => 'Downloads';

  @override
  String get home_widget_download_desc =>
      'Zeigt den Fortschritt laufender Downloads';

  @override
  String get list_page_reorder_done => 'Fertig';

  @override
  String get list_page_reorder_hint => 'Zum Ändern der Reihenfolge ziehen';

  @override
  String get list_page_all_item_fixed =>
      '„Alle Einträge“ kann nicht neu angeordnet werden';

  @override
  String list_page_save_count(int count, int limit) {
    return 'Gespeichert $count / $limit';
  }

  @override
  String get list_page_item_unit => ' Einträge';

  @override
  String list_page_item_count(int count) {
    return '$count Einträge';
  }

  @override
  String get ranking_page_dragable => 'Ziehen zum Sortieren';

  @override
  String get ranking_page_no_title => '(Kein Titel)';

  @override
  String get ranking_page_search_title => 'Titel suchen';

  @override
  String get ranking_page_no_grid_item => 'Keine gespeicherten Einträge';

  @override
  String get ranking_page_limit_error =>
      'Es können nur bis zu 10 Einträge hinzugefügt werden';

  @override
  String get ranking_page_no_ranking_item => 'Keine Einträge im Ranking';

  @override
  String get ranking_page_no_ranking_item_description =>
      'Bitte Einträge aus der Liste unten hinzufügen';

  @override
  String grid_page_item_count(Object length) {
    return '$length Einträge';
  }

  @override
  String get grid_page_no_item => 'Keine Einträge';

  @override
  String get grid_page_add_item => 'Wie möchten Sie einen Eintrag hinzufügen?';

  @override
  String get grid_page_by_web => 'Über Websuche hinzufügen';

  @override
  String get grid_page_by_manual => 'Über URL hinzufügen';

  @override
  String get grid_page_cant_load_image => 'Bild konnte nicht geladen werden';

  @override
  String get grid_page_no_title => '(Kein Titel)';

  @override
  String get grid_page_url_unable => 'Ungültige URL';

  @override
  String get grid_page_sort_title => 'Titel';

  @override
  String get grid_page_sort_new => 'Neueste zuerst';

  @override
  String get grid_page_sort_old => 'Älteste zuerst';

  @override
  String get grid_page_sort_count_asc => 'Meist angesehen';

  @override
  String get grid_page_sort_count_desc => 'Wenigste Aufrufe';

  @override
  String get grid_page_sort_rating => 'Nach Bewertung';

  @override
  String get grid_page_sort_offline_first => 'Offline zuerst';

  @override
  String get grid_page_sort_list_name => 'Nach Listenname';

  @override
  String get grid_page_sort_random => 'Zufällig';

  @override
  String get grid_page_sort_by_cast => 'Nach Besetzung';

  @override
  String get grid_page_sort_by_date => 'Nach Hinzufügedatum';

  @override
  String grid_page_search_result_title(String query) {
    return 'Suchergebnisse für „$query“';
  }

  @override
  String grid_page_sort_current(String label) {
    return 'Sortierung: $label';
  }

  @override
  String grid_page_items_selected_delete(Object count) {
    return '$count ausgewählte Einträge löschen?';
  }

  @override
  String get grid_page_rating_guidance =>
      'Bewertete Einträge werden hier angezeigt';

  @override
  String get detail_page_url_empty => 'URL ist leer.';

  @override
  String get detail_page_input_url => 'Bitte eine URL eingeben.';

  @override
  String get detail_page_url_changed => 'URL wurde geändert.';

  @override
  String get detail_page_url_changed_note =>
      'Beim Ändern der URL wird ein neuer Eintrag erstellt.\nMöchten Sie fortfahren?';

  @override
  String get detail_page_no_selected => 'Nicht ausgewählt';

  @override
  String get detail_page_item_detail => 'Eintragsdetails';

  @override
  String get detail_page_delete => 'Löschen';

  @override
  String get detail_page_access => 'Browser';

  @override
  String get detail_page_modify => 'Bearbeiten';

  @override
  String get detail_page_share => 'Teilen';

  @override
  String get detail_page_copied => 'Kopiert';

  @override
  String detail_page_saved_to(String listName) {
    return 'In $listName gespeichert';
  }

  @override
  String get detail_page_save => 'Speichern';

  @override
  String get detail_page_thumbnail_placeholder =>
      'Vorschaubild erscheint nach dem Speichern';

  @override
  String get detail_page_add_image => 'Miniaturbild hinzufügen ★';

  @override
  String get detail_page_use_as_thumbnail => 'Als Vorschaubild';

  @override
  String get detail_page_thumbnail_active => 'Aktuelles Vorschaubild';

  @override
  String get detail_page_revert_thumbnail => 'Zurücksetzen';

  @override
  String get detail_page_revert_thumbnail_done => 'Vorschaubild zurückgesetzt';

  @override
  String get detail_page_field_cleared => 'Eingabe gelöscht';

  @override
  String get detail_page_unsaved_title => 'Nicht gespeicherte Änderungen';

  @override
  String get detail_page_unsaved_body =>
      'Deine Änderungen wurden nicht gespeichert. Verwerfen und schließen?';

  @override
  String get detail_page_unsaved_discard => 'Verwerfen und schließen';

  @override
  String get detail_page_open_in_app_browser_title => 'Quellseite öffnen?';

  @override
  String get detail_page_open_in_app_browser_body =>
      'Öffnet die URL dieses Eintrags im In-App-Browser.';

  @override
  String get detail_page_set_as_thumbnail_title =>
      'Dieses Bild als Vorschaubild verwenden?';

  @override
  String get detail_page_set_as_thumbnail_body =>
      'Es wird in Listen- und Rasteransichten angezeigt.';

  @override
  String get detail_page_set_as_thumbnail_done => 'Vorschaubild aktualisiert';

  @override
  String get detail_page_offline => 'Offline';

  @override
  String get detail_page_offline_downloaded => 'Offline gespeichert';

  @override
  String get detail_page_offline_confirm_title =>
      'Diesen Eintrag offline speichern?';

  @override
  String get detail_page_offline_confirm_body =>
      'Das Video wird auf dieses Gerät geladen.\n※Bitte nur Videos speichern, an denen Sie Rechte halten oder erlaubt sind.';

  @override
  String get detail_page_offline_no_url => 'URL ist leer';

  @override
  String get detail_page_offline_started => 'Download gestartet';

  @override
  String get detail_page_offline_probing =>
      'Verfügbare Auflösungen werden geprüft…';

  @override
  String get detail_page_delete_offline_confirm =>
      'Offline-Kopie dieses Eintrags löschen?\n(Online-Wiedergabe bleibt erhalten)';

  @override
  String get detail_page_offline_deleted => 'Offline-Daten gelöscht';

  @override
  String get consent_page_title => 'Bevor du beginnst';

  @override
  String get consent_page_subtitle =>
      'Bitte lies und akzeptiere die folgenden Punkte, bevor du diese App nutzt.';

  @override
  String get consent_page_privacy_title => 'Datenschutzerklärung';

  @override
  String get consent_page_privacy_body =>
      'Diese App geht sorgfältig mit personenbezogenen Daten um. Bitte lies unten die vollständige Richtlinie.';

  @override
  String get consent_page_terms_title => 'Nutzungsbedingungen';

  @override
  String get consent_page_terms_body =>
      'Bitte lies die Nutzungsbedingungen dieser App.';

  @override
  String get consent_page_ip_summary =>
      'Diese App ist ein Allzweck-Tool zum Herunterladen und Offline-Abspielen der von dir eingegebenen URLs. Du bist selbst für die Einhaltung von Urheberrechten und Bedingungen der Quelle verantwortlich.';

  @override
  String get consent_page_agree_checkbox =>
      'Ich habe alle oben genannten Punkte gelesen und stimme zu';

  @override
  String get consent_page_agree => 'Zustimmen und starten';

  @override
  String get consent_page_read_more => 'Vollständigen Text lesen';

  @override
  String get settings_page_ip_disclaimer =>
      'Haftungsausschluss zu geistigem Eigentum';

  @override
  String get settings_page_ip_disclaimer_body =>
      'Diese App ist ein Allzweck-Tool, das Download und Offline-Wiedergabe für vom Nutzer eingegebene Video-URLs bereitstellt. Sie ist nicht dazu bestimmt, Inhalte einer bestimmten Website zu erfassen.\n\nDer Nutzer ist allein verantwortlich für:\n・Einhaltung der Urheberrechte des Videoinhalts und der Nutzungsbedingungen der Quelle\n・Nicht-Vervielfältigung, -Verbreitung, -Veröffentlichung oder kommerzielle Nutzung des gespeicherten Inhalts über den privaten Gebrauch hinaus\n・Keine Verletzung von Urheber-, Bild- oder anderen Rechten Dritter\n・Nicht-Umgehung technischer Schutzmaßnahmen der Quellseite\n\nDer Anbieter der App übernimmt keine Haftung für urheberrechtliche Verstöße oder andere rechtliche Probleme.\n\nBei Zweifeln bitte auf die Nutzung verzichten und den Rechteinhaber kontaktieren. Die App arbeitet ausschließlich auf Basis von Nutzereingaben und impliziert keine Zusammenarbeit mit bestimmten Diensten.';

  @override
  String get detail_page_offline_not_direct_video =>
      'Diese URL ist kein direkter Link zu einer Videodatei und kann daher nicht offline gespeichert werden.\n(Seiten-URLs wie YouTube werden nicht unterstützt. Bitte verwende einen Direktlink zu einer mp4/m4v/mov/webm/mkv-Datei.)';

  @override
  String get detail_page_offline_failed => 'Download fehlgeschlagen';

  @override
  String get download_failed_but_saved =>
      'URL als Lesezeichen gespeichert (Videodatei nicht heruntergeladen)';

  @override
  String get download_cancel_confirm_title => 'Download abbrechen?';

  @override
  String get download_cancel_confirm_body =>
      'Der laufende Download wird abgebrochen und diese Aufgabe entfernt. Fortfahren?';

  @override
  String get detail_page_offline_hls_not_supported =>
      'Dieses Video verwendet das HLS-Format (.m3u8), das für die Offline-Speicherung nicht unterstützt wird.';

  @override
  String get browser_video_detected_chip => 'Video erkannt';

  @override
  String get browser_video_detected_sheet_title => 'Erkannte Videos';

  @override
  String get browser_video_detected_sheet_desc =>
      'Wähle ein Video zum Herunterladen aus.';

  @override
  String get browser_video_download => 'Dieses Video herunterladen';

  @override
  String get browser_video_download_started => 'Download gestartet';

  @override
  String get browser_video_download_saved_first =>
      'Die Seite wird zuerst gespeichert, dann startet der Download';

  @override
  String get search_result_page_offline => 'Offline speichern';

  @override
  String get search_result_page_offline_desc =>
      'Diesen Eintrag herunterladen, um ihn ohne Netzverbindung abzuspielen.';

  @override
  String get download_queue_title => 'Downloads';

  @override
  String get download_clear_finished => 'Abgeschlossene entfernen';

  @override
  String get download_empty => 'Keine aktiven Downloads';

  @override
  String get download_status_queued => 'In Warteschlange';

  @override
  String get download_status_completed => 'Abgeschlossen';

  @override
  String get download_status_failed => 'Fehlgeschlagen';

  @override
  String get download_cancel_all_confirm => 'Alle Downloads abbrechen?';

  @override
  String get download_status_canceled => 'Abgebrochen';

  @override
  String get download_premium_required_title => 'Premium-Funktion';

  @override
  String get download_premium_required_body =>
      'Der Offline-Download ist ab Premium verfügbar.';

  @override
  String get detail_page_rate => 'Bewertung';

  @override
  String get detail_page_title => 'Titel';

  @override
  String get detail_page_title_placeholder => 'Titel';

  @override
  String get detail_page_cast_short => 'Darsteller';

  @override
  String get detail_page_genre_short => 'Genre';

  @override
  String get detail_page_series_short => 'Serie';

  @override
  String get detail_page_maker_short => 'Hersteller';

  @override
  String get detail_page_label_short => 'Label';

  @override
  String get detail_page_cast => 'Darsteller (# mehrere)';

  @override
  String get detail_page_cast_placeholder => '#Darsteller1 #Darsteller2 ...';

  @override
  String get detail_page_genre => 'Genre (# mehrere)';

  @override
  String get detail_page_genre_placeholder => '#Genre1 #Genre2 ...';

  @override
  String get detail_page_series => 'Serie (# mehrere)';

  @override
  String get detail_page_series_placeholder => '#Serie1 #Serie2 ...';

  @override
  String get detail_page_label => 'Label (# mehrere)';

  @override
  String get detail_page_label_placeholder => '#Label1 #Label2 ...';

  @override
  String get detail_page_maker => 'Produzent (# mehrere)';

  @override
  String get detail_page_maker_placeholder => '#Produzent1 #Produzent2 ...';

  @override
  String get detail_page_paste_url => 'URL einfügen';

  @override
  String get detail_page_fetch_title => 'Titel von URL abrufen';

  @override
  String get detail_page_list => 'Liste';

  @override
  String get detail_page_memo => 'Notiz';

  @override
  String get detail_page_fetch_title_fail => 'Titel nicht gefunden.';

  @override
  String get detail_page_fetch_page_fail =>
      'Seite konnte nicht geladen werden.';

  @override
  String get detail_page_ex => 'Ein Fehler ist aufgetreten.';

  @override
  String get detail_page_delete_confirm01 => 'Diesen Eintrag löschen?';

  @override
  String get detail_page_delete_confirm02 =>
      'Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get detail_page_url_unable => 'Ungültige URL';

  @override
  String get detail_page_review_confirm01 => 'Gefällt Ihnen ArchiVe?';

  @override
  String get detail_page_review_confirm02 =>
      'Eine kurze Bewertung würde uns sehr freuen!';

  @override
  String get detail_page_review_contact_support =>
      'Feedback oder Fehler melden';

  @override
  String get detail_page_review_later => 'Später';

  @override
  String get detail_page_review_now => 'Bewertung abgeben';

  @override
  String get detail_page_mail_subject => 'subject=ArchiVe Feedback';

  @override
  String get detail_page_fetching_thumbnail => 'Miniaturbild wird geladen...';

  @override
  String get search_page_cast => 'Darsteller';

  @override
  String get search_page_genre => 'Genre';

  @override
  String get search_page_series => 'Serie';

  @override
  String get search_page_label => 'Label';

  @override
  String get search_page_maker => 'Produzent';

  @override
  String get search_page_search => 'Suchen';

  @override
  String get search_page_select_category => 'Kategorie auswählen';

  @override
  String get search_page_more => 'Mehr anzeigen';

  @override
  String get search_page_fold => 'Weniger anzeigen';

  @override
  String get search_page_search_title => 'Nach Titel suchen';

  @override
  String get search_page_premium_title => 'Mehrere Tags auswählen ★';

  @override
  String get search_page_premium_description =>
      'Die Suche mit mehreren Kategorien\nist nur für Premium-Nutzer verfügbar.';

  @override
  String get search_page_segment_button_app => 'In der App';

  @override
  String get search_page_segment_button_web => 'Web';

  @override
  String get search_page_text_empty => 'Bitte einen Suchbegriff eingeben';

  @override
  String get search_page_web_title => 'Websuche';

  @override
  String get search_page_search_word => 'Web-Suche';

  @override
  String get search_page_hint_web_1 => 'Suche mit integriertem Werbeblocker';

  @override
  String get search_page_hint_web_2 => 'Bsp.: Anime OP';

  @override
  String get search_page_hint_web_3 => 'Schnell sammeln im In-App-Browser';

  @override
  String get search_page_hint_web_4 => 'Bsp.: Live 2026';

  @override
  String get search_page_hint_web_5 => 'Auf Lieblings-Sites tiefer suchen';

  @override
  String get search_page_hint_web_6 => 'Bsp.: Einfache Rezepte';

  @override
  String get search_page_select_site => 'Lieblingsseiten';

  @override
  String get search_page_select_site_help_title => 'Nach Website filtern';

  @override
  String get search_page_select_site_help_description =>
      'Sie können Ihre Videosuche auf bestimmte Websites einschränken. Registrieren Sie Ihre Lieblings-Videoseiten und durchsuchen Sie nur deren Inhalte. Wählen Sie unten eine Seite aus und tippen Sie auf Suchen.';

  @override
  String get search_page_open_site => 'Website öffnen';

  @override
  String get search_page_modify_favorite => 'Favoriten bearbeiten';

  @override
  String get search_page_site_name => 'Name der Website';

  @override
  String get search_page_input_all => 'Bitte alle Felder ausfüllen';

  @override
  String get search_page_add_favorite => 'Website zu Favoriten hinzufügen';

  @override
  String get search_page_random_loading =>
      'Heutige Empfehlung wird ausgewählt…';

  @override
  String get search_page_random_this => 'Heutige Empfehlung!';

  @override
  String get search_page_random_again => 'Nochmal drehen';

  @override
  String get search_result_page_site_saved => 'Website wurde gespeichert';

  @override
  String get search_result_page_saving_as_item => 'Eintrag speichern';

  @override
  String get search_result_page_saving_list => 'Zielliste';

  @override
  String get search_result_page_url_already_saved =>
      'Diese URL wurde bereits gespeichert';

  @override
  String get search_result_page_url_already_saved_offline_prompt =>
      'Möchtest du diesen Eintrag für die Offline-Nutzung herunterladen?';

  @override
  String get search_result_page_url_already_saved_and_downloaded =>
      'Dieser Eintrag ist bereits gespeichert und heruntergeladen';

  @override
  String get download_retry => 'Erneut versuchen';

  @override
  String get player_minimize => 'Zum Mini-Player wechseln';

  @override
  String get player_close => 'Schließen';

  @override
  String get player_speed => 'Wiedergabegeschwindigkeit';

  @override
  String player_speed_x(String v) {
    return '${v}x';
  }

  @override
  String get player_speed_custom => 'Benutzerdefiniert';

  @override
  String get player_bookmarks => 'Lesezeichen';

  @override
  String get player_bookmarks_empty => 'Noch keine Lesezeichen';

  @override
  String get browser_video_size => 'Größe';

  @override
  String get browser_video_size_unknown => 'Größe unbekannt';

  @override
  String get browser_video_quality => 'Qualität';

  @override
  String get browser_tab_max_reached =>
      'Tab-Limit erreicht. Schließe einen Tab, um einen neuen zu öffnen.';

  @override
  String get browser_tabs_title => 'Tabs';

  @override
  String get browser_new_tab => 'Neuer Tab';

  @override
  String get offline_quality_title => 'Offline-Qualität';

  @override
  String get offline_quality_desc => 'Wähle die Videoqualität für den Download';

  @override
  String get offline_quality_none => 'Kein Offline-Download';

  @override
  String get offline_quality_audio_only => 'Nur Audio';

  @override
  String get download_notification_running => 'Wird heruntergeladen';

  @override
  String get download_notification_complete => 'Download abgeschlossen';

  @override
  String get download_notification_error => 'Download fehlgeschlagen';

  @override
  String get download_notification_paused => 'Pausiert';

  @override
  String get download_notification_permission_title =>
      'Benachrichtigungen für Downloads im Hintergrund erforderlich';

  @override
  String get download_notification_permission_body =>
      'Ohne Benachrichtigungsberechtigung werden Downloads abgebrochen, wenn Sie die App verlassen – besonders bei mobilen Daten. Bitte aktivieren Sie Benachrichtigungen in den Einstellungen.';

  @override
  String get search_result_page_has_saved => 'Eintrag wurde gespeichert';

  @override
  String search_result_page_delete_site(Object siteName) {
    return '\"$siteName\" aus Favoriten entfernen?';
  }

  @override
  String get search_result_page_new_list => 'Neue Liste';

  @override
  String get search_result_page_input_list_name => 'Listennamen eingeben';

  @override
  String get search_result_page_list_already_exists =>
      'Eine Liste mit diesem Namen existiert bereits';

  @override
  String get search_result_page_history => 'Verlauf';

  @override
  String get search_result_page_ad_remainder01 =>
      'Nach dem nächsten Speichern wird eine Anzeige angezeigt';

  @override
  String get search_result_page_ad_remainder02 => 'Anzeige anzeigen';

  @override
  String get analytics => 'Analyse';

  @override
  String get analytics_page_summary => 'Übersicht';

  @override
  String analytics_page_item_count(Object totalWorks) {
    return 'Gespeicherte Elemente: $totalWorks';
  }

  @override
  String get analytics_page_recent_additions =>
      'Kürzlich hinzugefügte Elemente';

  @override
  String analytics_page_piechart_others(Object percent) {
    return 'Andere\n$percent%';
  }

  @override
  String get analytics_page_view_count_top5 => 'Top 5 Aufrufe';

  @override
  String get analytics_page_no_view_records_title =>
      'Noch keine Aufrufe erfasst';

  @override
  String get analytics_page_no_view_records_hint =>
      'In den Item-Details erfasste Aufrufe werden hier angezeigt';

  @override
  String get analytics_page_no_data => 'Keine Daten verfügbar';

  @override
  String get analytics_page_evaluation => 'Bewertung';

  @override
  String get analytics_page_cast => 'Darsteller';

  @override
  String get analytics_page_genre => 'Genre';

  @override
  String get analytics_page_series => 'Serie';

  @override
  String get analytics_page_label => 'Label';

  @override
  String get analytics_page_maker => 'Produzent';

  @override
  String get analytics_page_premium_title => 'Analyse ★';

  @override
  String get analytics_page_premium_description =>
      'Analysefunktionen sind in ArchiVe Premium verfügbar.\nBitte upgraden Sie, um sie zu nutzen.';

  @override
  String get analytics_page_premium_button => 'Premium-Details anzeigen';

  @override
  String analytics_page_list_value(Object entry, Object percent) {
    return '$percent% ($entry Einträge)';
  }

  @override
  String get analytics_page_count => '(Aufrufe)';

  @override
  String analytics_page_toolchip_count(Object rod) {
    return '$rod Aufrufe';
  }

  @override
  String get analytics_page_no_title => 'Kein Titel';

  @override
  String get analytics_page_item_count_top5 => 'Top 5 Eintragsanzahl';

  @override
  String get analytics_page_kpi_saved_count => 'Gespeichert';

  @override
  String get analytics_page_kpi_total_view_count => 'Aufrufe gesamt';

  @override
  String get analytics_page_kpi_rating_rate => 'Bewertungsrate';

  @override
  String get analytics_page_most_watched => 'Meistgesehen';

  @override
  String analytics_page_view_times(Object count) {
    return '$count Mal angesehen';
  }

  @override
  String analytics_page_total_view_subtitle(Object count) {
    return 'Aufrufe gesamt: $count';
  }

  @override
  String analytics_page_rated_subtitle(Object ratedCount, Object total) {
    return 'Bewertet $ratedCount / $total';
  }

  @override
  String get analytics_page_unit_items => 'Eintr.';

  @override
  String analytics_page_ranked_row_stat(Object count, Object percent) {
    return '$percent%  $count Eintr.';
  }

  @override
  String analytics_page_times_unit(Object count) {
    return '$count Aufrufe';
  }

  @override
  String get analytics_page_view_count_by_rating => 'Aufrufe nach Bewertung';

  @override
  String get analytics_page_saved_by_list => 'Gespeichert nach Liste';

  @override
  String analytics_page_list_count_subtitle(Object count) {
    return '$count Listen';
  }

  @override
  String analytics_page_type_count_subtitle(Object count) {
    return '$count Typen';
  }

  @override
  String get settings => 'Einstellungen';

  @override
  String get settings_page_dark_mode => 'Dunkelmodus';

  @override
  String get settings_page_theme_color => 'Designfarbe';

  @override
  String get settings_page_theme_color_orange => 'Orange';

  @override
  String get settings_page_theme_color_random => 'Zufällig';

  @override
  String get settings_page_theme_color_green => 'Grün';

  @override
  String get settings_page_theme_color_blue => 'Blau';

  @override
  String get settings_page_theme_color_white => 'Weiß';

  @override
  String get settings_page_theme_color_red => 'Rot';

  @override
  String get settings_page_theme_color_yellow => 'Gelb';

  @override
  String get settings_page_thumbnail_visibility =>
      'Vorschaubilder in Listen anzeigen';

  @override
  String get settings_page_save_status => 'Anzahl der Einträge';

  @override
  String get settings_page_offline_videos => 'Offline-Videos';

  @override
  String get settings_page_offline_total_size => 'Offline-Gesamtgröße';

  @override
  String get settings_page_save_count => 'Lesezeichen';

  @override
  String get settings_page_watch_count => 'Heutige Aufrufe';

  @override
  String settings_page_watch_ad_today(Object watchedAdsToday) {
    return '$watchedAdsToday / 5';
  }

  @override
  String get settings_page_watch_ad => 'Werbung ansehen (+1 Slot)';

  @override
  String settings_page_watch_ad_with_count(int watched, int limit) {
    return 'Werbung ansehen +1 Slot (Heute: $watched/$limit)';
  }

  @override
  String get settings_page_ad_limit_reached => 'Tägliches Werbelimit erreicht';

  @override
  String get settings_page_already_purchased => 'Bereits gekauft.';

  @override
  String get settings_page_premium => 'ArchiVe Premium';

  @override
  String get settings_page_app_version => 'App-Version';

  @override
  String get settings_page_plivacy_policy => 'Datenschutzrichtlinie';

  @override
  String get settings_page_disable_link => 'Link konnte nicht geöffnet werden';

  @override
  String get settings_page_terms => 'Nutzungsbedingungen (Apple Standard EULA)';

  @override
  String get settings_page_save_count_increased => 'Speicherlimit um +1 erhöht';

  @override
  String get setting_page_unlimited => 'Unbegrenzt';

  @override
  String view_counter_view_count(Object viewCount) {
    return 'Aufrufe $viewCount';
  }

  @override
  String get random_image_no_image => 'Bild konnte nicht geladen werden';

  @override
  String get random_image_change_list_name => 'Listennamen ändern';

  @override
  String get random_image_change_list_name_dialog => 'Listennamen ändern';

  @override
  String get random_image_change_list_name_hint => 'Listennamen eingeben';

  @override
  String get random_image_change_list_name_confirm => 'Ändern';

  @override
  String get random_image_delete_list => 'Liste löschen';

  @override
  String get random_image_delete_list_dialog => 'Diese Liste löschen?';

  @override
  String get random_image_delete_list_dialog_description =>
      'Die Einträge in dieser Liste werden ebenfalls gelöscht.';

  @override
  String get random_image_delete_list_confirm => 'Löschen';

  @override
  String get premium_detail_premium_title => 'ArchiVe Premium';

  @override
  String get premium_detail_premium_item01 => 'Unbegrenzte Speicherungen';

  @override
  String get premium_detail_premium_item01_desc =>
      'Kein Speicherlimit — verwalte auch Sammlungen mit Tausenden von Einträgen komfortabel';

  @override
  String get premium_detail_premium_item02 => 'Gold-Design';

  @override
  String get premium_detail_premium_item02_desc =>
      'Aktiviere ein exklusives Gold-Farbschema in der gesamten App';

  @override
  String get premium_detail_premium_item03 => 'Bilder & Vorschau frei anpassen';

  @override
  String get premium_detail_premium_item03_desc =>
      'Füge jedem Eintrag Referenzbilder hinzu und wähle eines als Rasteransicht-Vorschau';

  @override
  String get premium_detail_premium_item04 => 'Schnelle Mehrfach-Tag-Suche';

  @override
  String get premium_detail_premium_item04_desc =>
      'Kombiniere Darsteller, Genre, Serie usw. zum Filtern';

  @override
  String get premium_detail_premium_item05 => 'Statistik & Analyse';

  @override
  String get premium_detail_premium_item05_desc =>
      'Visualisiere Bewertungen, TOP-5-Aufrufe und Ranglisten nach Darsteller/Tag als Diagramm';

  @override
  String get premium_detail_premium_item06 => 'Werbefreie Nutzung';

  @override
  String get premium_detail_premium_item06_desc =>
      'Blendet alle Anzeigen beim Speichern oder Ansehen von Videos aus — für eine fokussierte Erfahrung';

  @override
  String get premium_detail_premium_item07 => 'Erweiterter Videoplayer';

  @override
  String get premium_detail_premium_item07_desc =>
      'A-B-Schleife, Lesezeichen, reine Audiowiedergabe und Sleep-Timer für komfortables Ansehen';

  @override
  String get unlock_sheet_title => 'Jetzt für dich freigeschaltet';

  @override
  String get unlock_sheet_hint =>
      'Probiere die neuen Funktionen dort aus, wo dieses Zeichen erscheint';

  @override
  String get premium_detail_note =>
      'Nach der 3-tägigen kostenlosen Testphase wird das Abonnement automatisch verlängert.\nJederzeit kündbar.';

  @override
  String get premium_detail_restore_not_found => 'Keine Kaufhistorie gefunden';

  @override
  String get premium_detail_free_trial_badge => '3 Tage kostenlos';

  @override
  String get premium_detail_start_trial => '3 Tage kostenlos starten';

  @override
  String premium_detail_price_after_trial(Object price) {
    return 'Danach $price / Monat';
  }

  @override
  String get premium_detail_restore_button => 'Käufe wiederherstellen';

  @override
  String get premium_detail_purchase_complete => 'Premium erfolgreich gekauft!';

  @override
  String get premium_detail_restart_message =>
      'Premium-Funktionen wurden aktiviert.\nDie App wird neu gestartet.';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get tutorial_01 => 'Erstellen wir zuerst eine Liste.';

  @override
  String get tutorial_02 => 'Öffnen Sie die gerade erstellte Liste.';

  @override
  String get tutorial_03 =>
      'Tippen Sie auf die + Taste, um einen Eintrag hinzuzufügen.';

  @override
  String get tutorial_04 => 'Geben Sie die URL des Videos oder Inhalts ein.';

  @override
  String get tutorial_05 =>
      'Tippen Sie auf diese Schaltfläche, um den Titel automatisch abzurufen.';

  @override
  String get tutorial_06 =>
      'Speichern Sie abschließend, um es zur Liste hinzuzufügen.';

  @override
  String get start_tutorial_dialog => 'Tutorial neu starten?';

  @override
  String get start_tutorial_dialog_description =>
      'Die Schritte ab der Listenerstellung werden erneut angezeigt.';

  @override
  String get completed_tutorial => 'Tutorial abgeschlossen!\nGut gemacht!';

  @override
  String get tutorial_list_name => 'Später ansehen';

  @override
  String get tutorial_slide_title_01 => 'Ein Video-Manager\nOhne Downloads';

  @override
  String get tutorial_slide_dict_01 =>
      'Sammeln Sie unbegrenzt Videos ohne Speicherplatz zu verbrauchen';

  @override
  String get tutorial_slide_image_01 => 'assets/tutorial/english01.png';

  @override
  String get tutorial_slide_title_02 =>
      '[2 einfache Schritte]\n1. URL kopieren';

  @override
  String get tutorial_slide_dict_02 =>
      'Kopieren Sie den Freigabelink oder die Browser-URL von einer beliebigen Videoseite';

  @override
  String get tutorial_slide_image_02 => 'assets/tutorial/english02.png';

  @override
  String get tutorial_slide_title_03 =>
      '[2 einfache Schritte]\n2. URL speichern';

  @override
  String get tutorial_slide_dict_03 =>
      'Einfach einfügen und speichern\nBewertungen, Tags und Notizen hinzufügen';

  @override
  String get tutorial_slide_image_03 => 'assets/tutorial/english03.png';

  @override
  String get tutorial_slide_title_04 => 'In der App suchen';

  @override
  String get tutorial_slide_dict_04 =>
      'Gespeicherte Videos sofort nach Titel oder Tags finden';

  @override
  String get tutorial_slide_image_04 => 'assets/tutorial/english04.png';

  @override
  String get tutorial_slide_title_05 => 'Websuche';

  @override
  String get tutorial_slide_dict_05 =>
      'Videos direkt im In-App-Browser durchsuchen und speichern';

  @override
  String get tutorial_slide_image_05 => 'assets/tutorial/english05.png';

  @override
  String get tutorial_slide_title_06 => 'Unbegrenzte Möglichkeiten';

  @override
  String get tutorial_slide_dict_06 =>
      'Erstellen Sie Ihre eigene persönliche Videosammlung!';

  @override
  String get tutorial_slide_image_06 => 'assets/tutorial/english06.png';

  @override
  String get tutorial_slide_next => 'Weiter';

  @override
  String get tutorial_slide_start => 'Loslegen';

  @override
  String get share_saved => 'Aus Freigabe gespeichert';

  @override
  String get share_already_saved => 'Diese URL ist bereits gespeichert';

  @override
  String get community_tags_consent_title =>
      'Bei den „Community-Tags“ mithelfen?';

  @override
  String get community_tags_consent_body =>
      'URL, Titel und Tags (Besetzung, Genre, Serie, Label, Hersteller) gespeicherter Einträge werden anonym ausgewertet, um Tag-Vorschläge zu verbessern. Du bekommst dafür auch Tags vorgeschlagen, die andere für gleiche oder ähnliche Einträge vergeben haben.\n\n- Notizen, Bewertungen und Listennamen werden nicht gesendet\n- Nur Tags, die mindestens 3 Personen vergeben haben, werden vorgeschlagen\n- Du kannst jederzeit in den Einstellungen aufhören (deine Tags werden dann entfernt)';

  @override
  String get community_tags_consent_accept => 'Mitmachen';

  @override
  String get community_tags_consent_decline => 'Nicht jetzt';

  @override
  String get settings_page_community_tags => 'Bei „Community-Tags“ mithelfen';

  @override
  String get settings_page_community_tags_desc =>
      'Tags anonym teilen, um Tag-Vorschläge zu verbessern';

  @override
  String get detail_page_ai_from_community => 'Community-Tags';

  @override
  String get duplicate_url_title => 'Bereits gespeichert';

  @override
  String get duplicate_url_message =>
      'Ein Eintrag mit dieser URL ist bereits gespeichert. Überschreiben?';

  @override
  String get duplicate_url_overwrite => 'Überschreiben';

  @override
  String get duplicate_url_overwritten => 'Überschrieben';

  @override
  String get share_dialog_title => 'In ArchiVe speichern';

  @override
  String get share_list_section => 'Liste';

  @override
  String get share_title_hint => 'Titel eingeben';

  @override
  String get clipboard_dialog_title => 'URL aus der Zwischenablage hinzufügen?';

  @override
  String get ranking_page_add_item => 'Element hinzufügen';

  @override
  String get search_page_url_cant_open =>
      'Diese URL kann nicht geöffnet werden';

  @override
  String get premium_detail_plan_monthly => 'Monatlich';

  @override
  String get premium_detail_plan_annual => 'Jährlich';

  @override
  String get premium_detail_best_value => 'BESTE WAHL';

  @override
  String premium_detail_save_percent(String percent) {
    return '$percent% sparen';
  }

  @override
  String get premium_detail_per_month => '/ Monat';

  @override
  String get premium_detail_per_year => '/ Jahr';

  @override
  String premium_detail_price_after_trial_yearly(String price) {
    return 'Danach $price / Jahr';
  }

  @override
  String get settings_page_free_plan => 'Kostenloser Plan';

  @override
  String get settings_page_current_plan => 'Aktueller Plan';

  @override
  String get settings_page_premium_details_link =>
      'Speicherlimit aufheben und weitere Details ansehen';

  @override
  String get settings_page_section_appearance => 'Erscheinungsbild';

  @override
  String get settings_page_section_about => 'Über die App';

  @override
  String get settings_page_section_legal => 'Rechtliches';

  @override
  String get settings_page_period_monthly => 'Monatlich';

  @override
  String get settings_page_period_annual => 'Jährlich';

  @override
  String get settings_page_theme_color_pink => 'Pink';

  @override
  String get settings_page_theme_color_purple => 'Lila';

  @override
  String get settings_page_theme_color_teal => 'Türkis';

  @override
  String get login_page_title => 'Anmelden';

  @override
  String get login_page_description =>
      'Melden Sie sich an, um ArchiVe Pro-Funktionen zu nutzen.';

  @override
  String get login_with_apple => 'Mit Apple anmelden';

  @override
  String get login_with_google => 'Mit Google anmelden';

  @override
  String get login_failed => 'Anmeldung fehlgeschlagen';

  @override
  String get logout => 'Abmelden';

  @override
  String get logout_confirm => 'Abmelden?';

  @override
  String get settings_page_section_account => 'Konto';

  @override
  String get settings_page_not_signed_in => 'Nicht angemeldet';

  @override
  String get pro_detail_title => 'ArchiVe Pro';

  @override
  String get pro_detail_subtitle =>
      'Alle Premium-Funktionen plus die Folgenden';

  @override
  String get pro_detail_feature_all_premium => 'Alle Premium-Funktionen';

  @override
  String get pro_detail_feature_all_premium_desc =>
      'Umfasst sämtliche Premium-Funktionen (unbegrenzte Speicherungen, Statistiken, Mehrfach-Tag-Suche, werbefrei, Gold-Design usw.)';

  @override
  String get pro_detail_feature_cloud_sync => 'Cloud-Synchronisation';

  @override
  String get pro_detail_feature_cloud_sync_desc =>
      'Deine Sammlung wird über die Cloud automatisch geräteübergreifend synchronisiert — sogar bei Gerätewechsel';

  @override
  String get pro_detail_feature_ai_tagging => 'Tag-Vorschläge';

  @override
  String get pro_detail_feature_ai_tagging_desc =>
      'KI schlägt aus URL & Titel Genre, Darsteller, Serie usw. vor und nutzt dabei auch Community-Tags (unbegrenzt)';

  @override
  String get pro_detail_feature_ai_recommend => 'KI-Stichwortempfehlungen';

  @override
  String get pro_detail_feature_ai_recommend_desc =>
      'Die KI empfiehlt basierend auf deinen Bibliothekstrends, wonach du als Nächstes suchen solltest';

  @override
  String get pro_detail_feature_monthly_report => 'KI-Monatsbericht';

  @override
  String get pro_detail_feature_monthly_report_desc =>
      'Erhalte monatlich eine KI-generierte Zusammenfassung deiner Seh- und Favoritentrends';

  @override
  String get pro_detail_feature_public_sharing => 'Öffentliche Listen';

  @override
  String get pro_detail_feature_public_sharing_desc =>
      'Teile deine Favoritenlisten per URL mit anderen Nutzern';

  @override
  String get pro_detail_feature_theme_teal => 'Türkis-Design';

  @override
  String get pro_detail_feature_theme_teal_desc =>
      'Aktiviere ein exklusives Türkis-Farbschema in der gesamten App';

  @override
  String get plans_page_title => 'Tarife';

  @override
  String get plans_page_current_badge => 'Aktuell';

  @override
  String get plans_page_includes_premium =>
      'Beinhaltet alle Premium-Funktionen';

  @override
  String get detail_page_ai_suggest => 'Tags vorschlagen';

  @override
  String get detail_page_ai_suggest_dialog_title => 'Tag-Vorschläge';

  @override
  String get detail_page_ai_suggest_dialog_hint =>
      'Hier sind die empfohlenen Tags! Bitte wähle die zu übernehmenden aus.';

  @override
  String get detail_page_ai_apply => 'Übernehmen';

  @override
  String get detail_page_ai_no_suggestions => 'Keine Vorschläge';

  @override
  String get detail_page_ai_from_library => 'Aus vorhandenen Tags';

  @override
  String get detail_page_ai_daily_limit_title =>
      'Tageslimit für Tag-Vorschläge erreicht';

  @override
  String get detail_page_ai_daily_limit_body =>
      'Tag-Vorschläge sind in Free / Premium einmal pro Tag verfügbar.\nUpgrade auf Pro für unbegrenzte Nutzung.';

  @override
  String get detail_page_ai_upgrade_pro => 'Pro-Plan ansehen';

  @override
  String get detail_page_ai_loading => 'Tags werden vorgeschlagen...';

  @override
  String get detail_page_ai_error => 'Fehler bei Tag-Vorschlägen';

  @override
  String get share_title => 'Liste teilen';

  @override
  String get share_loading => 'Teilen...';

  @override
  String get share_url_label => 'Freigabe-URL';

  @override
  String get share_copy => 'Kopieren';

  @override
  String get share_copied => 'Kopiert';

  @override
  String get share_unshare => 'Freigabe aufheben';

  @override
  String get share_unshare_confirm => 'Freigabe dieser Liste aufheben?';

  @override
  String get share_create_action => 'Diese Liste teilen';

  @override
  String get share_error => 'Freigabefehler';

  @override
  String get share_open_url => 'Freigabe-URL öffnen';

  @override
  String get share_description =>
      'Jeder mit der URL kann diese Liste ansehen (nur Lesen)';

  @override
  String get share_limit_notice => 'Bis zu 200 Einträge werden geteilt';

  @override
  String get analytics_monthly_report_title => 'KI-Zusammenfassung';

  @override
  String get analytics_monthly_report_show => 'KI-Monatsbericht anzeigen';

  @override
  String analytics_monthly_report_subtitle(int days) {
    return 'Zusammenfassung der letzten $days Tage';
  }

  @override
  String get analytics_monthly_report_generate => 'Zusammenfassung erstellen';

  @override
  String get analytics_monthly_report_regenerate => 'Neu generieren';

  @override
  String get analytics_monthly_report_loading => 'KI analysiert...';

  @override
  String get analytics_monthly_report_empty =>
      'Tippen Sie, damit die KI Ihre Archivaktivität dieses Monats zusammenfasst.';

  @override
  String get analytics_monthly_report_error => 'Berichtsfehler';

  @override
  String get analytics_monthly_report_cached => 'Aus Cache';

  @override
  String get search_result_loading => 'Lädt';

  @override
  String get grid_page_move_action => 'Verschieben';

  @override
  String get grid_page_move_to_list_title => 'Zielliste auswählen';

  @override
  String get grid_page_move_done => 'Einträge verschoben';

  @override
  String get undo => 'Rückgängig';

  @override
  String get settings_page_theme_color_gold => 'Gold';

  @override
  String get plans_page_premium_short => 'Premium';

  @override
  String get plans_page_pro_short => 'Pro';

  @override
  String subscription_prompt_body(String planName, String feature) {
    return 'Mit dem $planName-Plan kannst du $feature.';
  }

  @override
  String subscription_prompt_question(String planName) {
    return 'Details zum $planName-Plan ansehen?';
  }

  @override
  String subscription_prompt_confirm(String planName) {
    return '$planName-Details ansehen';
  }

  @override
  String get purchase_feature_custom_thumbnail =>
      'Vorschaubilder hinzufügen und anpassen';

  @override
  String get purchase_feature_analytics => 'Statistiken & Analysen nutzen';

  @override
  String get purchase_feature_player_extras =>
      'Player-Lautstärke und Sleep-Timer nutzen';

  @override
  String get purchase_feature_save_limit => 'das Speicherlimit aufheben';

  @override
  String get purchase_feature_theme_gold => 'das Gold-Design anwenden';

  @override
  String get purchase_feature_theme_teal => 'das Türkis-Design anwenden';

  @override
  String get purchase_feature_cloud_backup => 'in der Cloud sichern';

  @override
  String get purchase_feature_cloud_restore =>
      'aus einem Cloud-Backup wiederherstellen';

  @override
  String get purchase_feature_public_sharing =>
      'Listen teilen und veröffentlichen';

  @override
  String get purchase_feature_ai_monthly_report =>
      'den KI-Monatsbericht erstellen';

  @override
  String get purchase_feature_ai_recommend =>
      'KI-Stichwortempfehlungen generieren';

  @override
  String get purchase_feature_ai_tagging_unlimited =>
      'Tag-Vorschläge unbegrenzt nutzen';

  @override
  String get purchase_feature_multi_tag_search =>
      'mehrere Tags zum Filtern kombinieren';

  @override
  String get plans_page_free_short => 'Kostenlos';

  @override
  String get plans_page_free_price => '0 €';

  @override
  String get plans_page_free_item01 => 'Bis zu 100 Einträge speichern';

  @override
  String get plans_page_free_item02 => 'Werbung ansehen: +5 Slots/Tag';

  @override
  String get plans_page_free_item03 => 'Suche mit einem einzelnen Tag';

  @override
  String get plans_page_free_item04 => 'Werbung wird angezeigt';

  @override
  String get share_pro_required_title => 'Pro-Funktion';

  @override
  String get share_pro_required_description =>
      'Öffentliches Teilen von Listen erfordert ein Pro-Abonnement.';

  @override
  String get share_pro_required_action => 'Pro-Tarif anzeigen';

  @override
  String get pro_locked_badge => 'Nur Pro';

  @override
  String get pro_locked_unlock => 'Mit Pro freischalten';

  @override
  String get apple_signin_warning_title => 'Mit Apple anmelden?';

  @override
  String get apple_signin_warning_description =>
      'Apple-Konten können auf Android-Geräten nicht zur Anmeldung verwendet werden, sodass Daten nicht plattformübergreifend geteilt werden können. Für mehrere Geräte empfehlen wir Google.';

  @override
  String get apple_signin_warning_continue => 'Mit Apple fortfahren';

  @override
  String get login_page_android_migration_note =>
      'Wenn du vom iPhone zu Android wechseln möchtest, melde dich bitte mit Google an. Apple-Konten können unter Android nicht verwendet werden, daher lässt sich dein Backup dort nicht wiederherstellen.';

  @override
  String get settings_page_manage_subscription => 'Abonnement verwalten';

  @override
  String get search_page_ai_recommend_title => 'KI-Empfehlungen';

  @override
  String get search_page_ai_recommend_subtitle =>
      'Vorschläge basierend auf deiner Bibliothek';

  @override
  String get search_page_ai_recommend_generate => 'Vorschläge holen';

  @override
  String get search_page_ai_recommend_refresh => 'Neu generieren';

  @override
  String get search_page_ai_recommend_loading => 'KI analysiert...';

  @override
  String get search_page_ai_recommend_error =>
      'Fehler beim Abrufen der Vorschläge';

  @override
  String get search_page_ai_recommend_empty =>
      'Zu wenige gespeicherte Inhalte für Vorschläge. Füge mehr Einträge hinzu und versuche es erneut.';

  @override
  String get search_page_ai_recommend_intro =>
      'Drücke die Schaltfläche, damit die KI passende Suchbegriffe aus deiner Bibliothek vorschlägt.';

  @override
  String get tutorial_tips_title =>
      'Es gibt noch mehr Wege, Inhalte hinzuzufügen';

  @override
  String get tutorial_tips_share_title => 'Über das Teilen-Menü hinzufügen';

  @override
  String get tutorial_tips_share_desc =>
      'Wähle ArchiVe im Teilen-Menü einer anderen App, um die geöffnete Seite direkt zu speichern. (Auf manchen Geräten nicht verfügbar.)';

  @override
  String get tutorial_tips_browser_title =>
      'Über die Speichern-Schaltfläche im Browser';

  @override
  String get tutorial_tips_browser_desc =>
      'Videos, die du im integrierten Browser findest, sammelst du mit einem Tippen auf Speichern.';

  @override
  String get tutorial_tips_footer => 'Probiere es gleich aus!';

  @override
  String get tutorial_tips_start => 'Los geht\'s';

  @override
  String get settings_page_display_names => 'Bewertungen und Tags umbenennen';

  @override
  String get settings_page_display_names_desc =>
      'Leeres Feld = Standardname wird wiederhergestellt.';

  @override
  String settings_page_rating_name_n(int n) {
    return 'Bewertung $n';
  }

  @override
  String settings_page_tag_name_n(int n) {
    return 'Tag $n';
  }

  @override
  String get settings_page_display_names_saved => 'Anzeigenamen gespeichert';

  @override
  String detail_page_tag_multi(String name) {
    return '$name (# mehrere)';
  }

  @override
  String detail_page_tag_placeholder(String name) {
    return '#${name}1 #${name}2 ...';
  }

  @override
  String get home_widget_remove => 'Entfernen';

  @override
  String get pro_detail_purchase_complete => 'Pro erfolgreich gekauft!';

  @override
  String get pro_detail_restart_message =>
      'Pro-Funktionen wurden aktiviert.\nDie App wird neu gestartet.';
}
