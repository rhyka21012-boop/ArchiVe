// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class L10nFr extends L10n {
  L10nFr([String locale = 'fr']) : super(locale);

  @override
  String get app_title => 'ArchiVe';

  @override
  String get version => 'v2.0';

  @override
  String get critical => 'Critique';

  @override
  String get normal => 'Normal';

  @override
  String get maniac => 'Passionné';

  @override
  String get unrated => 'Non évalué';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annuler';

  @override
  String get back => 'Retour';

  @override
  String get add => 'Ajouter';

  @override
  String get delete => 'Supprimer';

  @override
  String get save => 'Enregistrer';

  @override
  String get reload => 'Actualiser';

  @override
  String get all_item_list_name => 'Tous les éléments';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get clear => 'Effacer';

  @override
  String get favorite => 'Favori';

  @override
  String get url => 'URL';

  @override
  String get title => 'Titre';

  @override
  String get no_select => 'Aucun';

  @override
  String get modify => 'Modifier';

  @override
  String get close => 'Fermer';

  @override
  String get skip => 'Ignorer';

  @override
  String get save_limit_dialog_title => 'Limite d’enregistrement atteinte';

  @override
  String get save_limit_dialog_status_label => 'Enregistré';

  @override
  String get save_limit_dialog_premium_detail => 'Voir les détails Premium';

  @override
  String get save_limit_loading_ad => 'Chargement de la publicité...';

  @override
  String get main_page_lists => 'Listes';

  @override
  String get main_page_search => 'Rechercher';

  @override
  String get main_page_browser => 'Navigateur';

  @override
  String get browser_home_url_hint => 'Saisir une URL ou rechercher';

  @override
  String get browser_home_history => 'Historique';

  @override
  String get browser_home_history_empty => 'Aucun historique';

  @override
  String get browser_home_history_clear => 'Effacer';

  @override
  String get browser_home_history_clear_confirm =>
      'Effacer tout l\'historique ?';

  @override
  String get browser_home_favorites => 'Sites favoris';

  @override
  String get browser_open_in_external => 'Ouvrir dans un navigateur externe';

  @override
  String get settings_page_feedback => 'Avis et suggestions';

  @override
  String get feedback_page_description =>
      'Signalez un bug ou dites-nous quelle fonctionnalité vous aimeriez. Nous lisons tout pour améliorer l\'app.';

  @override
  String get feedback_category_bug => 'Bug';

  @override
  String get feedback_category_request => 'Suggestion';

  @override
  String get feedback_category_other => 'Autre';

  @override
  String get feedback_message_hint => 'Saisissez votre message';

  @override
  String get feedback_message_label => 'Message';

  @override
  String get feedback_contact_label => 'E-mail de réponse (facultatif)';

  @override
  String get feedback_contact_note =>
      'Uniquement si vous souhaitez une réponse';

  @override
  String get feedback_info_note =>
      'La version de l\'app, le système d\'exploitation et votre forfait actuel sont envoyés avec votre message.';

  @override
  String get feedback_send => 'Envoyer';

  @override
  String get feedback_sent =>
      'Merci pour votre avis ! Le développeur lit chaque message.';

  @override
  String get feedback_failed =>
      'Échec de l\'envoi. Vérifiez votre connexion et réessayez.';

  @override
  String get feedback_too_many =>
      'Vous avez envoyé plusieurs messages en peu de temps. Réessayez plus tard.';

  @override
  String get browser_block_hijack => 'Bloquer les redirections indésirables';

  @override
  String get browser_block_hijack_desc =>
      'Empêche les publicités invisibles d\'ouvrir de nouveaux onglets ou de vous rediriger vers d\'autres sites lorsque vous touchez l\'écran';

  @override
  String get browser_hijack_blocked =>
      'Redirection vers un site externe bloquée';

  @override
  String get browser_hijack_open => 'Ouvrir';

  @override
  String get remove_ads_promo_message => 'Retirer les publicités ?';

  @override
  String get remove_ads_promo_action => 'Premium';

  @override
  String get remove_ads_promo_feature => 'masquer toutes les publicités';

  @override
  String remove_ads_promo_daily(String daily) {
    return 'Zéro pub pour environ $daily par jour';
  }

  @override
  String remove_ads_promo_plus(String price) {
    return 'Sans pub + sauvegardes illimitées pour $price/mois';
  }

  @override
  String remove_ads_promo_simple(String price) {
    return 'Masquez toutes les pubs pour $price/mois';
  }

  @override
  String get browser_open_in_external_failed =>
      'Impossible d\'\'ouvrir dans le navigateur externe';

  @override
  String get main_page_analytics => 'Statistiques';

  @override
  String get main_page_settings => 'Paramètres';

  @override
  String get main_page_update_info => 'Avis de mise à jour';

  @override
  String get main_page_update_later => 'Plus tard';

  @override
  String get main_page_update_now => 'Mettre à jour';

  @override
  String get list_page_home => 'Accueil';

  @override
  String get list_page_my_list => 'Mes listes';

  @override
  String get list_page_my_ranking => 'Mes classements';

  @override
  String get list_page_make_list => 'Créer une liste';

  @override
  String get list_page_add_list => 'Ajouter une liste';

  @override
  String get list_page_input_list_name => 'Entrer le nom de la liste';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get list_page_rating_rename_title => 'Renommer l\'évaluation';

  @override
  String get list_page_reorder => 'Réorganiser';

  @override
  String get list_page_customize => 'Personnaliser l\'accueil';

  @override
  String get home_widget_add_title => 'Ajouter un widget';

  @override
  String get home_widget_open_tabs => 'Sites en consultation';

  @override
  String get home_widget_open_tabs_desc =>
      'Affiche l’une des pages ouvertes dans le navigateur';

  @override
  String get home_widget_open_tabs_empty => 'Aucun site ouvert';

  @override
  String get home_widget_continue => 'Reprendre la lecture';

  @override
  String get home_widget_continue_desc => 'Reprendre une vidéo commencée';

  @override
  String get home_widget_continue_empty => 'Rien à reprendre';

  @override
  String get home_widget_random => 'Sélection aléatoire';

  @override
  String get home_widget_random_desc =>
      'Affiche un élément enregistré au hasard';

  @override
  String get home_widget_random_empty => 'Aucun élément enregistré';

  @override
  String get home_widget_download => 'Téléchargements';

  @override
  String get home_widget_download_desc =>
      'Affiche la progression des téléchargements en cours';

  @override
  String get list_page_reorder_done => 'Terminé';

  @override
  String get list_page_reorder_hint => 'Faites glisser pour changer l\'ordre';

  @override
  String get list_page_all_item_fixed =>
      '« Tous les éléments » ne peut pas être réorganisé';

  @override
  String list_page_save_count(int count, int limit) {
    return 'Enregistré $count / $limit';
  }

  @override
  String get list_page_item_unit => ' éléments';

  @override
  String list_page_item_count(int count) {
    return '$count éléments';
  }

  @override
  String get ranking_page_dragable => 'Glisser pour réorganiser';

  @override
  String get ranking_page_no_title => '(Sans titre)';

  @override
  String get ranking_page_search_title => 'Rechercher un titre';

  @override
  String get ranking_page_no_grid_item => 'Aucun élément enregistré';

  @override
  String get ranking_page_limit_error =>
      'Vous pouvez ajouter jusqu’à 10 éléments maximum';

  @override
  String get ranking_page_no_ranking_item => 'Aucun élément classé';

  @override
  String get ranking_page_no_ranking_item_description =>
      'Veuillez ajouter des éléments depuis la liste ci-dessous';

  @override
  String grid_page_item_count(Object length) {
    return '$length éléments';
  }

  @override
  String get grid_page_no_item => 'Aucun élément';

  @override
  String get grid_page_add_item => 'Choisissez comment ajouter un élément';

  @override
  String get grid_page_by_web => 'Ajouter via recherche web';

  @override
  String get grid_page_by_manual => 'Ajouter depuis une URL';

  @override
  String get grid_page_cant_load_image => 'Impossible de charger l’image';

  @override
  String get grid_page_no_title => '(Sans titre)';

  @override
  String get grid_page_url_unable => 'URL invalide';

  @override
  String get grid_page_sort_title => 'Titre';

  @override
  String get grid_page_sort_new => 'Plus récent en premier';

  @override
  String get grid_page_sort_old => 'Plus ancien en premier';

  @override
  String get grid_page_sort_count_asc => 'Les plus vus';

  @override
  String get grid_page_sort_count_desc => 'Les moins vus';

  @override
  String get grid_page_sort_rating => 'Par évaluation';

  @override
  String get grid_page_sort_offline_first => 'Hors ligne d\'abord';

  @override
  String get grid_page_sort_list_name => 'Par liste';

  @override
  String get grid_page_sort_random => 'Aléatoire';

  @override
  String get grid_page_sort_by_cast => 'Par acteur';

  @override
  String get grid_page_sort_by_date => 'Par date d\'ajout';

  @override
  String grid_page_search_result_title(String query) {
    return 'Résultats pour « $query »';
  }

  @override
  String grid_page_sort_current(String label) {
    return 'Tri : $label';
  }

  @override
  String grid_page_items_selected_delete(Object count) {
    return 'Supprimer $count éléments sélectionnés ?';
  }

  @override
  String get grid_page_rating_guidance =>
      'Les éléments évalués apparaîtront ici';

  @override
  String get detail_page_url_empty => 'L’URL est vide.';

  @override
  String get detail_page_input_url => 'Veuillez entrer une URL.';

  @override
  String get detail_page_url_changed => 'L’URL a été modifiée.';

  @override
  String get detail_page_url_changed_note =>
      'Modifier l’URL enregistrera cet élément comme nouveau.\nVoulez-vous continuer ?';

  @override
  String get detail_page_no_selected => 'Non sélectionné';

  @override
  String get detail_page_item_detail => 'Détails de l’élément';

  @override
  String get detail_page_delete => 'Supprimer';

  @override
  String get detail_page_access => 'Navigateur';

  @override
  String get detail_page_modify => 'Modifier';

  @override
  String get detail_page_share => 'Partager';

  @override
  String get detail_page_copied => 'Copié';

  @override
  String detail_page_saved_to(String listName) {
    return 'Enregistré dans $listName';
  }

  @override
  String get detail_page_save => 'Enregistrer';

  @override
  String get detail_page_thumbnail_placeholder =>
      'La miniature apparaîtra après l’enregistrement';

  @override
  String get detail_page_add_image => 'Ajouter une miniature ★';

  @override
  String get detail_page_use_as_thumbnail => 'Comme miniature';

  @override
  String get detail_page_thumbnail_active => 'Miniature actuelle';

  @override
  String get detail_page_revert_thumbnail => 'Rétablir';

  @override
  String get detail_page_revert_thumbnail_done => 'Miniature rétablie';

  @override
  String get detail_page_field_cleared => 'Champ effacé';

  @override
  String get detail_page_unsaved_title => 'Modifications non enregistrées';

  @override
  String get detail_page_unsaved_body =>
      'Vos modifications ne sont pas enregistrées. Ignorer et fermer ?';

  @override
  String get detail_page_unsaved_discard => 'Ignorer et fermer';

  @override
  String get detail_page_open_in_app_browser_title => 'Ouvrir la page source ?';

  @override
  String get detail_page_open_in_app_browser_body =>
      'Ouvre l\'\'URL de cet élément dans le navigateur intégré.';

  @override
  String get detail_page_set_as_thumbnail_title =>
      'Utiliser cette image comme miniature ?';

  @override
  String get detail_page_set_as_thumbnail_body =>
      'Elle sera affichée dans les vues liste et grille.';

  @override
  String get detail_page_set_as_thumbnail_done => 'Miniature mise à jour';

  @override
  String get detail_page_offline => 'Hors ligne';

  @override
  String get detail_page_offline_downloaded => 'Enregistré hors ligne';

  @override
  String get detail_page_offline_confirm_title =>
      'Enregistrer cet élément hors ligne ?';

  @override
  String get detail_page_offline_confirm_body =>
      'La vidéo sera téléchargée sur cet appareil.\n※Ne téléchargez que des vidéos dont vous détenez les droits.';

  @override
  String get detail_page_offline_no_url => 'URL vide';

  @override
  String get detail_page_offline_started => 'Téléchargement lancé';

  @override
  String get detail_page_offline_probing =>
      'Vérification des résolutions disponibles…';

  @override
  String get detail_page_delete_offline_confirm =>
      'Supprimer la copie hors ligne de cet élément ?\n(La lecture en ligne n\'est pas affectée)';

  @override
  String get detail_page_offline_deleted => 'Données hors ligne supprimées';

  @override
  String get consent_page_title => 'Avant de commencer';

  @override
  String get consent_page_subtitle =>
      'Merci de lire et d\'accepter ce qui suit avant d\'utiliser cette application.';

  @override
  String get consent_page_privacy_title => 'Politique de confidentialité';

  @override
  String get consent_page_privacy_body =>
      'Cette application traite les données personnelles avec soin. Consulte la politique complète ci-dessous.';

  @override
  String get consent_page_terms_title => 'Conditions d\'utilisation';

  @override
  String get consent_page_terms_body =>
      'Merci de lire les conditions régissant l\'utilisation de cette application.';

  @override
  String get consent_page_ip_summary =>
      'Cette application est un outil polyvalent pour télécharger et lire hors ligne les URLs que tu saisis. Tu es responsable du respect des droits d\'auteur et des conditions du site source.';

  @override
  String get consent_page_agree_checkbox =>
      'J\'ai lu et j\'accepte tout ce qui précède';

  @override
  String get consent_page_agree => 'Accepter et commencer';

  @override
  String get consent_page_read_more => 'Lire le texte complet';

  @override
  String get settings_page_ip_disclaimer =>
      'Avis relatif à la propriété intellectuelle';

  @override
  String get settings_page_ip_disclaimer_body =>
      'Cette application est un outil polyvalent permettant de télécharger et de lire hors ligne des vidéos à partir d\'URL saisies par l\'utilisateur. Elle n\'est pas conçue pour extraire le contenu d\'un site spécifique.\n\nL\'utilisateur est seul responsable :\n・du respect des droits d\'auteur des vidéos et des conditions d\'utilisation de leur source\n・de ne pas copier, distribuer, publier ou utiliser commercialement le contenu enregistré au-delà d\'un usage privé\n・de ne pas porter atteinte aux droits d\'auteur, droits à l\'image ou autres droits de tiers\n・de ne pas contourner les mesures techniques de protection du site source\n\nLe fournisseur de l\'application décline toute responsabilité pour toute atteinte aux droits d\'auteur, violation des conditions d\'utilisation ou autre problème juridique.\n\nEn cas de doute, veuillez vous abstenir et contacter l\'ayant droit. L\'application fonctionne uniquement sur la base des entrées de l\'utilisateur et n\'implique aucun partenariat avec un service particulier.';

  @override
  String get detail_page_offline_not_direct_video =>
      'Cette URL n\'est pas un lien direct vers un fichier vidéo, elle ne peut donc pas être enregistrée hors ligne.\n(Les URL de page comme YouTube ne sont pas prises en charge. Veuillez utiliser un lien direct vers un fichier mp4/m4v/mov/webm/mkv.)';

  @override
  String get detail_page_offline_failed => 'Échec du téléchargement';

  @override
  String get download_failed_but_saved =>
      'URL ajoutée aux favoris (fichier vidéo non téléchargé)';

  @override
  String get download_cancel_confirm_title => 'Annuler ce téléchargement ?';

  @override
  String get download_cancel_confirm_body =>
      'Le téléchargement en cours sera annulé et la tâche supprimée. Continuer ?';

  @override
  String get detail_page_offline_hls_not_supported =>
      'Cette vidéo utilise le format HLS (.m3u8), qui n\'est pas pris en charge pour la sauvegarde hors ligne.';

  @override
  String get browser_video_detected_chip => 'Vidéo détectée';

  @override
  String get browser_video_detected_sheet_title => 'Vidéos détectées';

  @override
  String get browser_video_detected_sheet_desc =>
      'Sélectionne une vidéo à télécharger.';

  @override
  String get browser_video_download => 'Télécharger cette vidéo';

  @override
  String get browser_video_download_started => 'Téléchargement lancé';

  @override
  String get browser_video_download_saved_first =>
      'La page sera d\'abord enregistrée, puis le téléchargement démarrera';

  @override
  String get search_result_page_offline => 'Enregistrer hors ligne';

  @override
  String get search_result_page_offline_desc =>
      'Télécharger cet élément pour le lire sans connexion.';

  @override
  String get download_queue_title => 'Téléchargements';

  @override
  String get download_clear_finished => 'Effacer terminés';

  @override
  String get download_empty => 'Aucun téléchargement en cours';

  @override
  String get download_status_queued => 'En file d\'attente';

  @override
  String get download_status_completed => 'Terminé';

  @override
  String get download_status_failed => 'Échec';

  @override
  String get download_cancel_all_confirm =>
      'Annuler tous les téléchargements ?';

  @override
  String get download_status_canceled => 'Annulé';

  @override
  String get download_premium_required_title => 'Fonction Premium';

  @override
  String get download_premium_required_body =>
      'Le téléchargement hors ligne est disponible avec Premium et Pro.';

  @override
  String get detail_page_rate => 'Évaluation';

  @override
  String get detail_page_title => 'Titre';

  @override
  String get detail_page_title_placeholder => 'Titre';

  @override
  String get detail_page_cast_short => 'Distribution';

  @override
  String get detail_page_genre_short => 'Genre';

  @override
  String get detail_page_series_short => 'Série';

  @override
  String get detail_page_maker_short => 'Producteur';

  @override
  String get detail_page_label_short => 'Label';

  @override
  String get detail_page_cast => 'Distribution (# multiple)';

  @override
  String get detail_page_cast_placeholder => '#Acteur1 #Acteur2 ...';

  @override
  String get detail_page_genre => 'Genre (# multiple)';

  @override
  String get detail_page_genre_placeholder => '#Genre1 #Genre2 ...';

  @override
  String get detail_page_series => 'Série (# multiple)';

  @override
  String get detail_page_series_placeholder => '#Serie1 #Serie2 ...';

  @override
  String get detail_page_label => 'Label (# multiple)';

  @override
  String get detail_page_label_placeholder => '#Label1 #Label2 ...';

  @override
  String get detail_page_maker => 'Créateur (# multiple)';

  @override
  String get detail_page_maker_placeholder => '#Createur1 #Createur2 ...';

  @override
  String get detail_page_paste_url => 'Coller l’URL';

  @override
  String get detail_page_fetch_title => 'Récupérer le titre depuis l’URL';

  @override
  String get detail_page_list => 'Liste';

  @override
  String get detail_page_memo => 'Mémo';

  @override
  String get detail_page_fetch_title_fail => 'Titre introuvable.';

  @override
  String get detail_page_fetch_page_fail => 'Échec du chargement de la page.';

  @override
  String get detail_page_ex => 'Une erreur est survenue.';

  @override
  String get detail_page_delete_confirm01 => 'Supprimer cet élément ?';

  @override
  String get detail_page_delete_confirm02 => 'Cette action est irréversible.';

  @override
  String get detail_page_url_unable => 'URL invalide';

  @override
  String get detail_page_review_confirm01 => 'Aimez-vous ArchiVe ?';

  @override
  String get detail_page_review_confirm02 => 'Un avis nous aiderait beaucoup !';

  @override
  String get detail_page_review_contact_support => 'Signaler un avis ou un bug';

  @override
  String get detail_page_review_later => 'Plus tard';

  @override
  String get detail_page_review_now => 'Laisser un avis';

  @override
  String get detail_page_mail_subject => 'subject=Retour ArchiVe';

  @override
  String get detail_page_fetching_thumbnail =>
      'Récupération de la miniature...';

  @override
  String get search_page_cast => 'Distribution';

  @override
  String get search_page_genre => 'Genre';

  @override
  String get search_page_series => 'Série';

  @override
  String get search_page_label => 'Label';

  @override
  String get search_page_maker => 'Créateur';

  @override
  String get search_page_search => 'Rechercher';

  @override
  String get search_page_select_category => 'Sélectionner une catégorie';

  @override
  String get search_page_more => 'Afficher plus';

  @override
  String get search_page_fold => 'Afficher moins';

  @override
  String get search_page_search_title => 'Rechercher par titre';

  @override
  String get search_page_premium_title => 'Sélection multiple de tags ★';

  @override
  String get search_page_premium_description =>
      'La recherche avec plusieurs catégories\nest réservée aux utilisateurs Premium.';

  @override
  String get search_page_segment_button_app => 'Dans l’application';

  @override
  String get search_page_segment_button_web => 'Web';

  @override
  String get search_page_text_empty => 'Veuillez entrer un terme de recherche';

  @override
  String get search_page_web_title => 'Recherche web';

  @override
  String get search_page_search_word => 'Recherche Web';

  @override
  String get search_page_hint_web_1 => 'Recherche avec bloqueur de pub intégré';

  @override
  String get search_page_hint_web_2 => 'Ex. : anime OP';

  @override
  String get search_page_hint_web_3 =>
      'Collectez des vidéos dans le navigateur intégré';

  @override
  String get search_page_hint_web_4 => 'Ex. : live 2026';

  @override
  String get search_page_hint_web_5 => 'Explorez vos sites favoris';

  @override
  String get search_page_hint_web_6 => 'Ex. : recettes faciles';

  @override
  String get search_page_select_site => 'Sites favoris';

  @override
  String get search_page_select_site_help_title => 'Filtrer par site';

  @override
  String get search_page_select_site_help_description =>
      'Vous pouvez restreindre la recherche vidéo à des sites précis. Enregistrez vos sites de vidéo favoris et recherchez uniquement leur contenu. Sélectionnez un site dans la liste et appuyez sur Rechercher.';

  @override
  String get search_page_open_site => 'Ouvrir le site';

  @override
  String get search_page_modify_favorite => 'Modifier les favoris';

  @override
  String get search_page_site_name => 'Nom du site';

  @override
  String get search_page_input_all => 'Veuillez remplir tous les champs';

  @override
  String get search_page_add_favorite => 'Ajouter un site favori';

  @override
  String get search_page_random_loading =>
      'Sélection de la recommandation du jour…';

  @override
  String get search_page_random_this => 'La recommandation du jour !';

  @override
  String get search_page_random_again => 'Relancer';

  @override
  String get search_result_page_site_saved => 'Site enregistré';

  @override
  String get search_result_page_saving_as_item => 'Enregistrer l’élément';

  @override
  String get search_result_page_saving_list => 'Liste de destination';

  @override
  String get search_result_page_url_already_saved =>
      'Cette URL est déjà enregistrée';

  @override
  String get search_result_page_url_already_saved_offline_prompt =>
      'Veux-tu télécharger cet élément pour une utilisation hors ligne ?';

  @override
  String get search_result_page_url_already_saved_and_downloaded =>
      'Cet élément est déjà enregistré et téléchargé';

  @override
  String get download_retry => 'Réessayer';

  @override
  String get player_minimize => 'Passer en mini-lecteur';

  @override
  String get player_close => 'Fermer';

  @override
  String get player_speed => 'Vitesse de lecture';

  @override
  String player_speed_x(String v) {
    return '${v}x';
  }

  @override
  String get player_speed_custom => 'Personnalisé';

  @override
  String get player_bookmarks => 'Signets';

  @override
  String get player_bookmarks_empty => 'Aucun signet';

  @override
  String get browser_video_size => 'Taille';

  @override
  String get browser_video_size_unknown => 'Taille inconnue';

  @override
  String get browser_video_quality => 'Qualité';

  @override
  String get browser_tab_max_reached =>
      'Limite d\'onglets atteinte. Ferme un onglet pour en ouvrir un nouveau.';

  @override
  String get browser_tabs_title => 'Onglets';

  @override
  String get browser_new_tab => 'Nouvel onglet';

  @override
  String get offline_quality_title => 'Qualité hors ligne';

  @override
  String get offline_quality_desc =>
      'Choisis la qualité de la vidéo à télécharger';

  @override
  String get offline_quality_none => 'Pas de téléchargement hors ligne';

  @override
  String get offline_quality_audio_only => 'Audio uniquement';

  @override
  String get download_notification_running => 'Téléchargement en cours';

  @override
  String get download_notification_complete => 'Téléchargement terminé';

  @override
  String get download_notification_error => 'Échec du téléchargement';

  @override
  String get download_notification_paused => 'En pause';

  @override
  String get download_notification_permission_title =>
      'Les notifications sont nécessaires pour télécharger en arrière-plan';

  @override
  String get download_notification_permission_body =>
      'Sans autorisation de notification, les téléchargements s\'arrêtent lorsque vous quittez l\'application, surtout en données mobiles. Activez les notifications dans les Réglages.';

  @override
  String get search_result_page_has_saved => 'L\'article a été enregistré';

  @override
  String search_result_page_delete_site(Object siteName) {
    return 'Supprimer \"$siteName\" des favoris ?';
  }

  @override
  String get search_result_page_new_list => 'Nouvelle liste';

  @override
  String get search_result_page_input_list_name => 'Entrer le nom de la liste';

  @override
  String get search_result_page_list_already_exists =>
      'Une liste avec le même nom existe déjà';

  @override
  String get search_result_page_history => 'Historique';

  @override
  String get search_result_page_ad_remainder01 =>
      'Une publicité sera affichée après le prochain enregistrement';

  @override
  String get search_result_page_ad_remainder02 => 'Afficher la publicité';

  @override
  String get analytics => 'Statistiques';

  @override
  String get analytics_page_summary => 'Aperçu';

  @override
  String analytics_page_item_count(Object totalWorks) {
    return 'Éléments enregistrés : $totalWorks';
  }

  @override
  String get analytics_page_recent_additions => 'Éléments récemment ajoutés';

  @override
  String analytics_page_piechart_others(Object percent) {
    return 'Autres\n$percent%';
  }

  @override
  String get analytics_page_view_count_top5 => 'Top 5 des vues';

  @override
  String get analytics_page_no_view_records_title =>
      'Aucun enregistrement de vue';

  @override
  String get analytics_page_no_view_records_hint =>
      'Les vues enregistrées dans les détails d\'un item s\'afficheront ici';

  @override
  String get analytics_page_no_data => 'Aucune donnée disponible';

  @override
  String get analytics_page_evaluation => 'Évaluation';

  @override
  String get analytics_page_cast => 'Distribution';

  @override
  String get analytics_page_genre => 'Genre';

  @override
  String get analytics_page_series => 'Série';

  @override
  String get analytics_page_label => 'Label';

  @override
  String get analytics_page_maker => 'Créateur';

  @override
  String get analytics_page_premium_title => 'Statistiques ★';

  @override
  String get analytics_page_premium_description =>
      'Les fonctionnalités statistiques sont disponibles dans ArchiVe Premium.\nVeuillez passer à la version Premium.';

  @override
  String get analytics_page_premium_button => 'Voir les détails Premium';

  @override
  String analytics_page_list_value(Object entry, Object percent) {
    return '$percent% ($entry éléments)';
  }

  @override
  String get analytics_page_count => '(vues)';

  @override
  String analytics_page_toolchip_count(Object rod) {
    return '$rod vues';
  }

  @override
  String get analytics_page_no_title => 'Sans titre';

  @override
  String get analytics_page_item_count_top5 => 'Top 5 du nombre d’éléments';

  @override
  String get analytics_page_kpi_saved_count => 'Enregistrés';

  @override
  String get analytics_page_kpi_total_view_count => 'Vues totales';

  @override
  String get analytics_page_kpi_rating_rate => 'Taux de notation';

  @override
  String get analytics_page_most_watched => 'Plus regardé';

  @override
  String analytics_page_view_times(Object count) {
    return 'Vu $count fois';
  }

  @override
  String analytics_page_total_view_subtitle(Object count) {
    return 'Vues totales: $count';
  }

  @override
  String analytics_page_rated_subtitle(Object ratedCount, Object total) {
    return 'Notés $ratedCount / $total';
  }

  @override
  String get analytics_page_unit_items => 'élém.';

  @override
  String analytics_page_ranked_row_stat(Object count, Object percent) {
    return '$percent%  $count élém.';
  }

  @override
  String analytics_page_times_unit(Object count) {
    return '$count vues';
  }

  @override
  String get analytics_page_view_count_by_rating => 'Vues par note';

  @override
  String get analytics_page_saved_by_list => 'Enregistrés par liste';

  @override
  String analytics_page_list_count_subtitle(Object count) {
    return '$count listes';
  }

  @override
  String analytics_page_type_count_subtitle(Object count) {
    return '$count types';
  }

  @override
  String get settings => 'Paramètres';

  @override
  String get settings_page_dark_mode => 'Mode sombre';

  @override
  String get settings_page_theme_color => 'Couleur du thème';

  @override
  String get settings_page_theme_color_orange => 'Orange';

  @override
  String get settings_page_theme_color_random => 'Aléatoire';

  @override
  String get settings_page_theme_color_green => 'Vert';

  @override
  String get settings_page_theme_color_blue => 'Bleu';

  @override
  String get settings_page_theme_color_white => 'Blanc';

  @override
  String get settings_page_theme_color_red => 'Rouge';

  @override
  String get settings_page_theme_color_yellow => 'Jaune';

  @override
  String get settings_page_thumbnail_visibility => 'Afficher les miniatures';

  @override
  String get settings_page_save_status => 'Éléments';

  @override
  String get settings_page_offline_videos => 'Vidéos hors ligne';

  @override
  String get settings_page_offline_total_size => 'Taille totale hors ligne';

  @override
  String get settings_page_save_count => 'Favoris';

  @override
  String get settings_page_watch_count => 'Vues aujourd’hui';

  @override
  String settings_page_watch_ad_today(Object watchedAdsToday) {
    return '$watchedAdsToday / 5';
  }

  @override
  String get settings_page_watch_ad => 'Regarder une pub (+1 emplacement)';

  @override
  String settings_page_watch_ad_with_count(int watched, int limit) {
    return 'Regarder une pub +1 emplacement (Aujourd\'\'hui : $watched/$limit)';
  }

  @override
  String get settings_page_ad_limit_reached =>
      'Limite quotidienne de publicités atteinte';

  @override
  String get settings_page_already_purchased => 'Déjà acheté.';

  @override
  String get settings_page_premium => 'ArchiVe Premium';

  @override
  String get settings_page_app_version => 'Version de l’application';

  @override
  String get settings_page_plivacy_policy => 'Politique de confidentialité';

  @override
  String get settings_page_disable_link => 'Impossible d’ouvrir le lien';

  @override
  String get settings_page_terms =>
      'Conditions d’utilisation (EULA standard Apple)';

  @override
  String get settings_page_save_count_increased => 'Limite augmentée de +1';

  @override
  String get setting_page_unlimited => 'Illimité';

  @override
  String view_counter_view_count(Object viewCount) {
    return 'Vues $viewCount';
  }

  @override
  String get random_image_no_image => 'Impossible de charger l’image';

  @override
  String get random_image_change_list_name => 'Changer le nom de la liste';

  @override
  String get random_image_change_list_name_dialog =>
      'Changer le nom de la liste';

  @override
  String get random_image_change_list_name_hint => 'Entrer le nom de la liste';

  @override
  String get random_image_change_list_name_confirm => 'Changer';

  @override
  String get random_image_delete_list => 'Supprimer la liste';

  @override
  String get random_image_delete_list_dialog => 'Supprimer cette liste ?';

  @override
  String get random_image_delete_list_dialog_description =>
      'Les éléments de cette liste seront également supprimés.';

  @override
  String get random_image_delete_list_confirm => 'Supprimer';

  @override
  String get premium_detail_premium_title => 'ArchiVe Premium';

  @override
  String get premium_detail_premium_item01 => 'Sauvegardes illimitées';

  @override
  String get premium_detail_premium_item01_desc =>
      'Aucune limite du plan gratuit — gérez confortablement des collections de milliers d\'éléments';

  @override
  String get premium_detail_premium_item02 => 'Thème Or';

  @override
  String get premium_detail_premium_item02_desc =>
      'Appliquez à toute l\'app une palette dorée exclusive à Premium';

  @override
  String get premium_detail_premium_item03 =>
      'Images & miniatures personnalisées';

  @override
  String get premium_detail_premium_item03_desc =>
      'Ajoutez des images de référence à chaque œuvre et choisissez-en une comme miniature';

  @override
  String get premium_detail_premium_item04 => 'Recherche multi-tags rapide';

  @override
  String get premium_detail_premium_item04_desc =>
      'Filtrez en combinant casting, genre, série, etc.';

  @override
  String get premium_detail_premium_item05 => 'Statistiques & analyses';

  @override
  String get premium_detail_premium_item05_desc =>
      'Visualisez la répartition des notes, TOP 5 des vues et classements casting/tag en graphiques';

  @override
  String get premium_detail_premium_item06 => 'Expérience sans publicité';

  @override
  String get premium_detail_premium_item06_desc =>
      'Masque toutes les pubs affichées lors de l\'enregistrement ou du visionnage, pour une UX concentrée';

  @override
  String get premium_detail_premium_item07 => 'Lecteur vidéo avancé';

  @override
  String get premium_detail_premium_item07_desc =>
      'Boucle A-B, signets, lecture audio seule et minuterie de mise en veille pour regarder à votre façon';

  @override
  String get unlock_sheet_title => 'Désormais disponible';

  @override
  String get unlock_sheet_hint =>
      'Repérez ce badge pour essayer les nouvelles fonctionnalités';

  @override
  String get premium_detail_note =>
      'Après l\'essai gratuit de 3 jours, l\'abonnement sera renouvelé automatiquement.\nAnnulable à tout moment.';

  @override
  String get premium_detail_restore_not_found =>
      'Aucun historique d’achat trouvé';

  @override
  String get premium_detail_free_trial_badge => '3 jours gratuits';

  @override
  String get premium_detail_start_trial =>
      'Commencer l\'essai gratuit de 3 jours';

  @override
  String premium_detail_price_after_trial(Object price) {
    return 'Puis $price / mois';
  }

  @override
  String get premium_detail_restore_button => 'Restaurer les achats';

  @override
  String get premium_detail_purchase_complete => 'Premium acheté avec succès !';

  @override
  String get premium_detail_restart_message =>
      'Les fonctionnalités Premium ont été activées.\nL’application va redémarrer.';

  @override
  String get tutorial => 'Tutoriel';

  @override
  String get tutorial_01 => 'Commençons par créer une liste.';

  @override
  String get tutorial_02 => 'Ouvrez la liste que vous venez de créer.';

  @override
  String get tutorial_03 => 'Appuyez sur le bouton + pour ajouter un élément.';

  @override
  String get tutorial_04 => 'Entrez l’URL de la vidéo ou du contenu.';

  @override
  String get tutorial_05 =>
      'Appuyez sur ce bouton pour récupérer automatiquement le titre.';

  @override
  String get tutorial_06 => 'Enfin, enregistrez pour l’ajouter à la liste.';

  @override
  String get start_tutorial_dialog => 'Redémarrer le tutoriel ?';

  @override
  String get start_tutorial_dialog_description =>
      'Les étapes depuis la création de la liste seront affichées à nouveau.';

  @override
  String get completed_tutorial => 'Tutoriel terminé !\nExcellent travail !';

  @override
  String get tutorial_list_name => 'À regarder plus tard';

  @override
  String get tutorial_slide_title_01 =>
      'Un gestionnaire vidéo\nSans téléchargement';

  @override
  String get tutorial_slide_dict_01 =>
      'Collectez des vidéos illimitées sans utiliser de stockage';

  @override
  String get tutorial_slide_image_01 => 'assets/tutorial/english01.png';

  @override
  String get tutorial_slide_title_02 => '[2 étapes faciles]\n1. Copier l’URL';

  @override
  String get tutorial_slide_dict_02 =>
      'Copiez le lien de partage ou l’URL du navigateur depuis n’importe quel site vidéo';

  @override
  String get tutorial_slide_image_02 => 'assets/tutorial/english02.png';

  @override
  String get tutorial_slide_title_03 =>
      '[2 étapes faciles]\n2. Enregistrer l’URL';

  @override
  String get tutorial_slide_dict_03 =>
      'Collez simplement pour enregistrer\nAjoutez évaluations, tags et notes';

  @override
  String get tutorial_slide_image_03 => 'assets/tutorial/english03.png';

  @override
  String get tutorial_slide_title_04 => 'Recherche dans l’application';

  @override
  String get tutorial_slide_dict_04 =>
      'Trouvez instantanément vos vidéos enregistrées par titre ou tags';

  @override
  String get tutorial_slide_image_04 => 'assets/tutorial/english04.png';

  @override
  String get tutorial_slide_title_05 => 'Recherche web';

  @override
  String get tutorial_slide_dict_05 =>
      'Naviguez et enregistrez instantanément avec le navigateur intégré';

  @override
  String get tutorial_slide_image_05 => 'assets/tutorial/english05.png';

  @override
  String get tutorial_slide_title_06 => 'Possibilités illimitées';

  @override
  String get tutorial_slide_dict_06 =>
      'Créez votre propre collection vidéo personnelle !';

  @override
  String get tutorial_slide_image_06 => 'assets/tutorial/english06.png';

  @override
  String get tutorial_slide_next => 'Suivant';

  @override
  String get tutorial_slide_start => 'Commencer';

  @override
  String get share_saved => 'Sauvegardé depuis le partage';

  @override
  String get share_already_saved => 'Cette URL est déjà sauvegardée';

  @override
  String get community_tags_consent_title =>
      'Contribuer aux « Tags de la communauté » ?';

  @override
  String get community_tags_consent_body =>
      'L\'URL, le titre et les tags (distribution, genre, série, label, studio) des éléments enregistrés seront agrégés anonymement pour améliorer les suggestions de tags. Vous recevrez aussi les tags que d\'autres ont ajoutés à des éléments identiques ou similaires.\n\n- Les notes, évaluations et noms de listes ne sont jamais envoyés\n- Seuls les tags ajoutés par au moins 3 personnes sont suggérés\n- Vous pouvez arrêter à tout moment dans les réglages (vos tags seront retirés)';

  @override
  String get community_tags_consent_accept => 'Participer';

  @override
  String get community_tags_consent_decline => 'Pas maintenant';

  @override
  String get settings_page_community_tags =>
      'Contribuer aux « Tags de la communauté »';

  @override
  String get settings_page_community_tags_desc =>
      'Partager vos tags anonymement pour améliorer la suggestion de tags';

  @override
  String get detail_page_ai_from_community => 'Tags de la communauté';

  @override
  String get duplicate_url_title => 'Déjà enregistré';

  @override
  String get duplicate_url_message =>
      'Un élément avec cette URL est déjà enregistré. Le remplacer ?';

  @override
  String get duplicate_url_overwrite => 'Remplacer';

  @override
  String get duplicate_url_overwritten => 'Remplacé';

  @override
  String get share_dialog_title => 'Enregistrer dans ArchiVe';

  @override
  String get share_list_section => 'Liste';

  @override
  String get share_title_hint => 'Saisir le titre';

  @override
  String get clipboard_dialog_title => 'Ajouter l\'URL du presse-papiers ?';

  @override
  String get ranking_page_add_item => 'Ajouter un élément';

  @override
  String get search_page_url_cant_open => 'Impossible d\'ouvrir cette URL';

  @override
  String get premium_detail_plan_monthly => 'Mensuel';

  @override
  String get premium_detail_plan_annual => 'Annuel';

  @override
  String get premium_detail_best_value => 'MEILLEUR CHOIX';

  @override
  String premium_detail_save_percent(String percent) {
    return 'Économisez $percent%';
  }

  @override
  String get premium_detail_per_month => '/ mois';

  @override
  String get premium_detail_per_year => '/ an';

  @override
  String premium_detail_price_after_trial_yearly(String price) {
    return 'Puis $price / an';
  }

  @override
  String get settings_page_free_plan => 'Plan gratuit';

  @override
  String get settings_page_current_plan => 'Plan actuel';

  @override
  String get settings_page_premium_details_link =>
      'Débloquez la limite et voyez plus de détails';

  @override
  String get settings_page_section_appearance => 'Apparence';

  @override
  String get settings_page_section_about => 'À propos';

  @override
  String get settings_page_section_legal => 'Mentions légales';

  @override
  String get settings_page_period_monthly => 'Mensuel';

  @override
  String get settings_page_period_annual => 'Annuel';

  @override
  String get settings_page_theme_color_pink => 'Rose';

  @override
  String get settings_page_theme_color_purple => 'Violet';

  @override
  String get settings_page_theme_color_teal => 'Sarcelle';

  @override
  String get login_page_title => 'Connexion';

  @override
  String get login_page_description =>
      'Connectez-vous pour utiliser les fonctionnalités ArchiVe Pro.';

  @override
  String get login_with_apple => 'Se connecter avec Apple';

  @override
  String get login_with_google => 'Se connecter avec Google';

  @override
  String get login_failed => 'Échec de la connexion';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get logout_confirm => 'Se déconnecter ?';

  @override
  String get settings_page_section_account => 'Compte';

  @override
  String get settings_page_not_signed_in => 'Non connecté';

  @override
  String get pro_detail_title => 'ArchiVe Pro';

  @override
  String get pro_detail_subtitle =>
      'Toutes les fonctionnalités Premium plus les suivantes';

  @override
  String get pro_detail_feature_all_premium =>
      'Toutes les fonctionnalités Premium';

  @override
  String get pro_detail_feature_all_premium_desc =>
      'Inclut toutes les fonctionnalités Premium (sauvegardes illimitées, statistiques, recherche multi-tags, sans pub, thème Or, etc.)';

  @override
  String get pro_detail_feature_cloud_sync => 'Synchronisation cloud';

  @override
  String get pro_detail_feature_cloud_sync_desc =>
      'Votre collection se synchronise automatiquement entre appareils via le cloud — même en changeant de mobile';

  @override
  String get pro_detail_feature_ai_tagging => 'Suggestion de tags';

  @override
  String get pro_detail_feature_ai_tagging_desc =>
      'L\'IA suggère genre, casting, série, etc. à partir de l\'URL et du titre, en s\'aidant des tags de la communauté (illimité)';

  @override
  String get pro_detail_feature_ai_recommend => 'Mots-clés recommandés par IA';

  @override
  String get pro_detail_feature_ai_recommend_desc =>
      'L\'IA recommande quoi chercher ensuite selon les tendances de votre bibliothèque';

  @override
  String get pro_detail_feature_monthly_report => 'Rapport mensuel IA';

  @override
  String get pro_detail_feature_monthly_report_desc =>
      'Recevez chaque mois un résumé IA de vos tendances de visionnage et favoris';

  @override
  String get pro_detail_feature_public_sharing => 'Listes publiques';

  @override
  String get pro_detail_feature_public_sharing_desc =>
      'Partagez vos listes favorites avec d\'autres utilisateurs via URL';

  @override
  String get pro_detail_feature_theme_teal => 'Thème Sarcelle';

  @override
  String get pro_detail_feature_theme_teal_desc =>
      'Appliquez à toute l\'app une palette sarcelle exclusive à Pro';

  @override
  String get plans_page_title => 'Forfaits';

  @override
  String get plans_page_current_badge => 'Actuel';

  @override
  String get plans_page_includes_premium =>
      'Inclut toutes les fonctionnalités Premium';

  @override
  String get detail_page_ai_suggest => 'Suggérer des tags';

  @override
  String get detail_page_ai_suggest_dialog_title => 'Suggestion de tags';

  @override
  String get detail_page_ai_suggest_dialog_hint =>
      'Voici les tags recommandés ! Choisissez ceux à appliquer.';

  @override
  String get detail_page_ai_apply => 'Appliquer';

  @override
  String get detail_page_ai_no_suggestions => 'Aucune suggestion';

  @override
  String get detail_page_ai_from_library => 'Depuis les tags existants';

  @override
  String get detail_page_ai_daily_limit_title =>
      'Limite quotidienne de suggestions atteinte';

  @override
  String get detail_page_ai_daily_limit_body =>
      'La suggestion de tags est disponible une fois par jour en Gratuit / Premium.\nPassez à Pro pour un usage illimité.';

  @override
  String get detail_page_ai_upgrade_pro => 'Voir le plan Pro';

  @override
  String get detail_page_ai_loading => 'Suggestion des tags...';

  @override
  String get detail_page_ai_error => 'Erreur de suggestion de tags';

  @override
  String get share_title => 'Partager la liste';

  @override
  String get share_loading => 'Partage...';

  @override
  String get share_url_label => 'URL de partage';

  @override
  String get share_copy => 'Copier';

  @override
  String get share_copied => 'Copié';

  @override
  String get share_unshare => 'Arrêter le partage';

  @override
  String get share_unshare_confirm => 'Arrêter le partage de cette liste ?';

  @override
  String get share_create_action => 'Partager cette liste';

  @override
  String get share_error => 'Erreur de partage';

  @override
  String get share_open_url => 'Ouvrir l\'URL de partage';

  @override
  String get share_description =>
      'Toute personne avec l\'URL peut voir cette liste (lecture seule)';

  @override
  String get share_limit_notice => 'Jusqu\'à 200 éléments seront partagés';

  @override
  String get analytics_monthly_report_title => 'Résumé IA';

  @override
  String get analytics_monthly_report_show => 'Afficher le rapport mensuel IA';

  @override
  String analytics_monthly_report_subtitle(int days) {
    return 'Résumé des $days derniers jours';
  }

  @override
  String get analytics_monthly_report_generate => 'Générer un résumé';

  @override
  String get analytics_monthly_report_regenerate => 'Régénérer';

  @override
  String get analytics_monthly_report_loading => 'L\'IA analyse...';

  @override
  String get analytics_monthly_report_empty =>
      'Appuyez pour que l\'IA résume votre activité d\'archive de ce mois.';

  @override
  String get analytics_monthly_report_error => 'Erreur de rapport';

  @override
  String get analytics_monthly_report_cached => 'Depuis le cache';

  @override
  String get search_result_loading => 'Chargement';

  @override
  String get grid_page_move_action => 'Déplacer';

  @override
  String get grid_page_move_to_list_title =>
      'Sélectionner la liste de destination';

  @override
  String get grid_page_move_done => 'éléments déplacés';

  @override
  String get undo => 'Annuler';

  @override
  String get settings_page_theme_color_gold => 'Or';

  @override
  String get plans_page_premium_short => 'Premium';

  @override
  String get plans_page_pro_short => 'Pro';

  @override
  String subscription_prompt_body(String planName, String feature) {
    return 'Avec le plan $planName, vous pouvez $feature.';
  }

  @override
  String subscription_prompt_question(String planName) {
    return 'Voir les détails du plan $planName ?';
  }

  @override
  String subscription_prompt_confirm(String planName) {
    return 'Voir les détails $planName';
  }

  @override
  String get purchase_feature_custom_thumbnail =>
      'ajouter et personnaliser les miniatures';

  @override
  String get purchase_feature_analytics =>
      'utiliser les statistiques et analyses';

  @override
  String get purchase_feature_player_extras =>
      'utiliser le volume et le minuteur du lecteur';

  @override
  String get purchase_feature_save_limit =>
      'supprimer la limite de sauvegardes';

  @override
  String get purchase_feature_theme_gold => 'appliquer le thème Or';

  @override
  String get purchase_feature_theme_teal => 'appliquer le thème Sarcelle';

  @override
  String get purchase_feature_cloud_backup => 'sauvegarder dans le cloud';

  @override
  String get purchase_feature_cloud_restore =>
      'restaurer depuis une sauvegarde cloud';

  @override
  String get purchase_feature_public_sharing =>
      'partager et publier des listes';

  @override
  String get purchase_feature_ai_monthly_report =>
      'générer le rapport mensuel IA';

  @override
  String get purchase_feature_ai_recommend =>
      'générer des recommandations de mots-clés IA';

  @override
  String get purchase_feature_ai_tagging_unlimited =>
      'utiliser la suggestion de tags sans limite';

  @override
  String get purchase_feature_multi_tag_search =>
      'filtrer en combinant plusieurs tags';

  @override
  String get plans_page_free_short => 'Gratuit';

  @override
  String get plans_page_free_price => '0 €';

  @override
  String get plans_page_free_item01 => 'Enregistrer jusqu\'à 100 éléments';

  @override
  String get plans_page_free_item02 =>
      'Regarder des pubs : +5 emplacements/jour';

  @override
  String get plans_page_free_item03 => 'Recherche par tag unique';

  @override
  String get plans_page_free_item04 => 'Affichage de publicités';

  @override
  String get share_pro_required_title => 'Fonction du plan Pro';

  @override
  String get share_pro_required_description =>
      'Le partage public de listes nécessite l\'achat du plan Pro.';

  @override
  String get share_pro_required_action => 'Voir le plan Pro';

  @override
  String get pro_locked_badge => 'Pro uniquement';

  @override
  String get pro_locked_unlock => 'Débloquer avec Pro';

  @override
  String get apple_signin_warning_title => 'Se connecter avec Apple ?';

  @override
  String get apple_signin_warning_description =>
      'Les comptes Apple ne peuvent pas être utilisés sur Android, vos données ne seront donc pas partageables entre plateformes. Nous recommandons Google pour plusieurs appareils.';

  @override
  String get apple_signin_warning_continue => 'Continuer avec Apple';

  @override
  String get login_page_android_migration_note =>
      'Si vous prévoyez de passer de l\'iPhone à Android, connectez-vous avec Google. Les comptes Apple ne peuvent pas se connecter sur Android : votre sauvegarde ne pourrait pas y être restaurée.';

  @override
  String get settings_page_manage_subscription => 'Gérer l\'abonnement';

  @override
  String get search_page_ai_recommend_title => 'Suggestions IA';

  @override
  String get search_page_ai_recommend_subtitle =>
      'Idées basées sur votre bibliothèque';

  @override
  String get search_page_ai_recommend_generate => 'Obtenir des suggestions';

  @override
  String get search_page_ai_recommend_refresh => 'Régénérer';

  @override
  String get search_page_ai_recommend_loading => 'L\'IA analyse...';

  @override
  String get search_page_ai_recommend_error =>
      'Échec de récupération des suggestions';

  @override
  String get search_page_ai_recommend_empty =>
      'Pas assez d\'éléments enregistrés pour proposer. Ajoutez-en et réessayez.';

  @override
  String get search_page_ai_recommend_intro =>
      'Appuyez sur le bouton pour que l\'IA propose des mots-clés liés à votre bibliothèque.';

  @override
  String get tutorial_tips_title =>
      'Il existe d\'autres façons d\'ajouter des éléments';

  @override
  String get tutorial_tips_share_title => 'Ajouter depuis le menu de partage';

  @override
  String get tutorial_tips_share_desc =>
      'Choisissez ArchiVe dans le menu de partage d\'une autre app pour enregistrer aussitôt la page affichée. (Indisponible sur certains appareils.)';

  @override
  String get tutorial_tips_browser_title =>
      'Ajouter avec le bouton d\'enregistrement du navigateur';

  @override
  String get tutorial_tips_browser_desc =>
      'Les vidéos trouvées dans le navigateur intégré s\'ajoutent à votre liste d\'une simple pression sur Enregistrer.';

  @override
  String get tutorial_tips_footer => 'N\'hésitez pas à en profiter !';

  @override
  String get tutorial_tips_start => 'Commencer';

  @override
  String get settings_page_display_names =>
      'Renommer les évaluations et les tags';

  @override
  String get settings_page_display_names_desc =>
      'Laissez un champ vide pour rétablir son nom par défaut.';

  @override
  String settings_page_rating_name_n(int n) {
    return 'Évaluation $n';
  }

  @override
  String settings_page_tag_name_n(int n) {
    return 'Tag $n';
  }

  @override
  String get settings_page_display_names_saved => 'Noms enregistrés';

  @override
  String detail_page_tag_multi(String name) {
    return '$name (# multiple)';
  }

  @override
  String detail_page_tag_placeholder(String name) {
    return '#${name}1 #${name}2 ...';
  }

  @override
  String get home_widget_remove => 'Retirer';

  @override
  String get pro_detail_purchase_complete => 'Pro acheté avec succès !';

  @override
  String get pro_detail_restart_message =>
      'Les fonctionnalités Pro ont été activées.\nL’application va redémarrer.';
}
