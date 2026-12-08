// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class L10nEs extends L10n {
  L10nEs([String locale = 'es']) : super(locale);

  @override
  String get app_title => 'ArchiVe';

  @override
  String get version => 'v2.0';

  @override
  String get critical => 'Crítico';

  @override
  String get normal => 'Normal';

  @override
  String get maniac => 'Maníaco';

  @override
  String get unrated => 'Sin calificar';

  @override
  String get ok => 'Aceptar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get back => 'Atrás';

  @override
  String get add => 'Añadir';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get reload => 'Actualizar';

  @override
  String get all_item_list_name => 'Todos los elementos';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get clear => 'Borrar';

  @override
  String get favorite => 'Favorito';

  @override
  String get url => 'URL';

  @override
  String get title => 'Título';

  @override
  String get no_select => 'Ninguno';

  @override
  String get modify => 'Editar';

  @override
  String get close => 'Cerrar';

  @override
  String get skip => 'Omitir';

  @override
  String get save_limit_dialog_title => 'Límite de guardado alcanzado';

  @override
  String get save_limit_dialog_status_label => 'Guardado';

  @override
  String get save_limit_dialog_premium_detail => 'Ver detalles Premium';

  @override
  String get save_limit_loading_ad => 'Cargando anuncio...';

  @override
  String get main_page_lists => 'Listas';

  @override
  String get main_page_search => 'Buscar';

  @override
  String get main_page_browser => 'Navegador';

  @override
  String get browser_home_url_hint => 'Introducir URL o buscar';

  @override
  String get browser_home_history => 'Historial';

  @override
  String get browser_home_history_empty => 'Sin historial';

  @override
  String get browser_home_history_clear => 'Borrar';

  @override
  String get browser_home_history_clear_confirm => '¿Borrar todo el historial?';

  @override
  String get browser_home_favorites => 'Sitios favoritos';

  @override
  String get browser_open_in_external => 'Abrir en navegador externo';

  @override
  String get settings_page_feedback => 'Comentarios y sugerencias';

  @override
  String get feedback_page_description =>
      'Informa de un error o cuéntanos qué función te gustaría. Leemos todo y lo usamos para mejorar la app.';

  @override
  String get feedback_category_bug => 'Error';

  @override
  String get feedback_category_request => 'Sugerencia';

  @override
  String get feedback_category_other => 'Otro';

  @override
  String get feedback_message_hint => 'Escribe tu mensaje';

  @override
  String get feedback_message_label => 'Mensaje';

  @override
  String get feedback_contact_label => 'Correo para responderte (opcional)';

  @override
  String get feedback_contact_note => 'Solo si quieres recibir respuesta';

  @override
  String get feedback_info_note =>
      'Se envían también la versión de la app, el sistema operativo y tu plan actual.';

  @override
  String get feedback_send => 'Enviar';

  @override
  String get feedback_sent =>
      '¡Gracias por tus comentarios! El desarrollador lee todos los mensajes.';

  @override
  String get feedback_failed =>
      'No se pudo enviar. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get feedback_too_many =>
      'Has enviado varios mensajes en poco tiempo. Inténtalo más tarde.';

  @override
  String get browser_block_hijack => 'Bloquear redirecciones no deseadas';

  @override
  String get browser_block_hijack_desc =>
      'Evita que anuncios invisibles abran pestañas nuevas o te lleven a otros sitios al tocar';

  @override
  String get browser_hijack_blocked =>
      'Se bloqueó una redirección a un sitio externo';

  @override
  String get browser_hijack_open => 'Abrir';

  @override
  String get remove_ads_promo_message => '¿Quitar los anuncios?';

  @override
  String get remove_ads_promo_action => 'Premium';

  @override
  String get remove_ads_promo_feature => 'ocultar todos los anuncios';

  @override
  String remove_ads_promo_daily(String daily) {
    return 'Sin anuncios por unos $daily al día';
  }

  @override
  String remove_ads_promo_plus(String price) {
    return 'Sin anuncios + guardado ilimitado por $price/mes';
  }

  @override
  String remove_ads_promo_simple(String price) {
    return 'Oculta todos los anuncios por $price/mes';
  }

  @override
  String get browser_open_in_external_failed =>
      'No se pudo abrir en el navegador externo';

  @override
  String get main_page_analytics => 'Estadísticas';

  @override
  String get main_page_settings => 'Ajustes';

  @override
  String get main_page_update_info => 'Aviso de actualización';

  @override
  String get main_page_update_later => 'Más tarde';

  @override
  String get main_page_update_now => 'Actualizar';

  @override
  String get list_page_home => 'Inicio';

  @override
  String get list_page_my_list => 'Mis listas';

  @override
  String get list_page_my_ranking => 'Mi ranking';

  @override
  String get list_page_make_list => 'Crear lista';

  @override
  String get list_page_add_list => 'Añadir lista';

  @override
  String get list_page_input_list_name => 'Introducir nombre de la lista';

  @override
  String get reset => 'Restablecer';

  @override
  String get list_page_rating_rename_title => 'Renombrar valoración';

  @override
  String get list_page_reorder => 'Reordenar';

  @override
  String get list_page_customize => 'Personalizar inicio';

  @override
  String get home_widget_add_title => 'Añadir widget';

  @override
  String get home_widget_open_tabs => 'Sitios que estás viendo';

  @override
  String get home_widget_open_tabs_desc =>
      'Muestra una de las páginas abiertas en el navegador';

  @override
  String get home_widget_open_tabs_empty => 'No hay sitios abiertos';

  @override
  String get home_widget_continue => 'Seguir viendo';

  @override
  String get home_widget_continue_desc => 'Reanuda un vídeo que viste a medias';

  @override
  String get home_widget_continue_empty => 'No hay nada para continuar viendo';

  @override
  String get home_widget_random => 'Elección aleatoria';

  @override
  String get home_widget_random_desc => 'Muestra un elemento guardado al azar';

  @override
  String get home_widget_random_empty => 'Aún no hay elementos guardados';

  @override
  String get home_widget_download => 'Descargas';

  @override
  String get home_widget_download_desc =>
      'Muestra el progreso de las descargas en curso';

  @override
  String get list_page_reorder_done => 'Hecho';

  @override
  String get list_page_reorder_hint => 'Arrastra para cambiar el orden';

  @override
  String get list_page_all_item_fixed =>
      '«Todos los elementos» no se puede reordenar';

  @override
  String list_page_save_count(int count, int limit) {
    return 'Guardado $count / $limit';
  }

  @override
  String get list_page_item_unit => ' elementos';

  @override
  String list_page_item_count(int count) {
    return '$count elementos';
  }

  @override
  String get ranking_page_dragable => 'Arrastra para ordenar';

  @override
  String get ranking_page_no_title => '(Sin título)';

  @override
  String get ranking_page_search_title => 'Buscar título';

  @override
  String get ranking_page_no_grid_item => 'No hay elementos guardados';

  @override
  String get ranking_page_limit_error =>
      'Solo puedes añadir hasta 10 elementos';

  @override
  String get ranking_page_no_ranking_item => 'No hay elementos en el ranking';

  @override
  String get ranking_page_no_ranking_item_description =>
      'Añade elementos desde la lista inferior';

  @override
  String grid_page_item_count(Object length) {
    return '$length elementos';
  }

  @override
  String get grid_page_no_item => 'Sin elementos';

  @override
  String get grid_page_add_item => 'Elegir cómo añadir';

  @override
  String get grid_page_by_web => 'Añadir desde la web';

  @override
  String get grid_page_by_manual => 'Añadir desde URL';

  @override
  String get grid_page_cant_load_image => 'No se puede cargar la imagen';

  @override
  String get grid_page_no_title => '(Sin título)';

  @override
  String get grid_page_url_unable => 'URL inválida';

  @override
  String get grid_page_sort_title => 'Por título';

  @override
  String get grid_page_sort_new => 'Más recientes primero';

  @override
  String get grid_page_sort_old => 'Más antiguos primero';

  @override
  String get grid_page_sort_count_asc => 'Más vistos';

  @override
  String get grid_page_sort_count_desc => 'Menos vistos';

  @override
  String get grid_page_sort_rating => 'Por valoración';

  @override
  String get grid_page_sort_offline_first => 'Sin conexión primero';

  @override
  String get grid_page_sort_list_name => 'Por lista';

  @override
  String get grid_page_sort_random => 'Aleatorio';

  @override
  String get grid_page_sort_by_cast => 'Por reparto';

  @override
  String get grid_page_sort_by_date => 'Por fecha añadida';

  @override
  String grid_page_search_result_title(String query) {
    return 'Resultados de \"$query\"';
  }

  @override
  String grid_page_sort_current(String label) {
    return 'Orden: $label';
  }

  @override
  String grid_page_items_selected_delete(Object count) {
    return '¿Eliminar $count elementos seleccionados?';
  }

  @override
  String get grid_page_rating_guidance =>
      'Los elementos calificados aparecerán aquí';

  @override
  String get detail_page_url_empty => 'La URL está vacía.';

  @override
  String get detail_page_input_url => 'Introduce una URL.';

  @override
  String get detail_page_url_changed => 'La URL ha cambiado.';

  @override
  String get detail_page_url_changed_note =>
      'Cambiar la URL guardará esto como un nuevo elemento.\n¿Deseas continuar?';

  @override
  String get detail_page_no_selected => 'No seleccionado';

  @override
  String get detail_page_item_detail => 'Detalles del elemento';

  @override
  String get detail_page_delete => 'Eliminar';

  @override
  String get detail_page_access => 'Navegador';

  @override
  String get detail_page_modify => 'Editar';

  @override
  String get detail_page_share => 'Compartir';

  @override
  String get detail_page_copied => 'Copiado';

  @override
  String detail_page_saved_to(String listName) {
    return 'Guardado en $listName';
  }

  @override
  String get detail_page_save => 'Guardar';

  @override
  String get detail_page_thumbnail_placeholder =>
      'La miniatura aparecerá después de guardar';

  @override
  String get detail_page_add_image => 'Añadir miniatura ★';

  @override
  String get detail_page_use_as_thumbnail => 'Como miniatura';

  @override
  String get detail_page_thumbnail_active => 'Miniatura actual';

  @override
  String get detail_page_revert_thumbnail => 'Restaurar';

  @override
  String get detail_page_revert_thumbnail_done => 'Miniatura restaurada';

  @override
  String get detail_page_field_cleared => 'Campo borrado';

  @override
  String get detail_page_unsaved_title => 'Cambios sin guardar';

  @override
  String get detail_page_unsaved_body =>
      'Tus cambios no se han guardado. ¿Descartar y cerrar?';

  @override
  String get detail_page_unsaved_discard => 'Descartar y cerrar';

  @override
  String get detail_page_open_in_app_browser_title =>
      '¿Abrir la página original?';

  @override
  String get detail_page_open_in_app_browser_body =>
      'Abre la URL de este elemento en el navegador integrado.';

  @override
  String get detail_page_set_as_thumbnail_title =>
      '¿Usar esta imagen como miniatura?';

  @override
  String get detail_page_set_as_thumbnail_body =>
      'Se mostrará en las vistas de lista y cuadrícula.';

  @override
  String get detail_page_set_as_thumbnail_done => 'Miniatura actualizada';

  @override
  String get detail_page_offline => 'Sin conexión';

  @override
  String get detail_page_offline_downloaded => 'Guardado sin conexión';

  @override
  String get detail_page_offline_confirm_title =>
      '¿Guardar este elemento sin conexión?';

  @override
  String get detail_page_offline_confirm_body =>
      'El vídeo se descargará en este dispositivo.\n※Descarga solo vídeos de los que poseas los derechos o tengas permiso.';

  @override
  String get detail_page_offline_no_url => 'URL vacía';

  @override
  String get detail_page_offline_started => 'Descarga iniciada';

  @override
  String get detail_page_offline_probing =>
      'Comprobando resoluciones disponibles…';

  @override
  String get detail_page_delete_offline_confirm =>
      '¿Eliminar la copia sin conexión de este elemento?\n(La reproducción en línea no se ve afectada)';

  @override
  String get detail_page_offline_deleted => 'Datos sin conexión eliminados';

  @override
  String get consent_page_title => 'Antes de comenzar';

  @override
  String get consent_page_subtitle =>
      'Por favor, lee y acepta lo siguiente antes de usar la aplicación.';

  @override
  String get consent_page_privacy_title => 'Política de privacidad';

  @override
  String get consent_page_privacy_body =>
      'Esta app trata los datos personales con responsabilidad. Consulta la política completa a continuación.';

  @override
  String get consent_page_terms_title => 'Términos de uso';

  @override
  String get consent_page_terms_body =>
      'Por favor, lee los términos que rigen el uso de esta app.';

  @override
  String get consent_page_ip_summary =>
      'Esta app es una herramienta general para descargar y reproducir sin conexión URLs que tú introduzcas. Eres responsable de respetar los derechos de autor y las condiciones del sitio de origen.';

  @override
  String get consent_page_agree_checkbox =>
      'He leído y acepto todo lo anterior';

  @override
  String get consent_page_agree => 'Aceptar y empezar';

  @override
  String get consent_page_read_more => 'Leer el texto completo';

  @override
  String get settings_page_ip_disclaimer => 'Aviso sobre propiedad intelectual';

  @override
  String get settings_page_ip_disclaimer_body =>
      'Esta aplicación es una herramienta de uso general que ofrece descarga y reproducción sin conexión para URLs de vídeo introducidas por el usuario. No está diseñada para obtener contenido de ningún sitio específico.\n\nEl usuario es el único responsable de:\n・Cumplir los derechos de autor del contenido y los términos del sitio de origen\n・No copiar, distribuir, publicar ni utilizar comercialmente el contenido guardado más allá del uso privado\n・No infringir derechos de autor, de imagen u otros de terceros\n・No eludir medidas técnicas de protección del sitio de origen\n\nEl proveedor de la app no asume responsabilidad legal por infracciones o incidencias legales derivadas del uso.\n\nEn caso de duda, abstente de usarla y consulta con el titular de los derechos. La app funciona en base a las entradas del usuario y no implica asociación con ningún servicio concreto.';

  @override
  String get detail_page_offline_not_direct_video =>
      'Esta URL no es un enlace directo a un archivo de vídeo, por lo que no se puede guardar sin conexión.\n(No se admiten URL de páginas como YouTube. Utiliza un enlace directo a un archivo mp4/m4v/mov/webm/mkv.)';

  @override
  String get detail_page_offline_failed => 'Error al descargar';

  @override
  String get download_failed_but_saved =>
      'URL añadida a favoritos (archivo de vídeo no descargado)';

  @override
  String get download_cancel_confirm_title => '¿Cancelar esta descarga?';

  @override
  String get download_cancel_confirm_body =>
      'Se cancelará la descarga en curso y se eliminará esta tarea. ¿Continuar?';

  @override
  String get detail_page_offline_hls_not_supported =>
      'Este vídeo usa el formato HLS (.m3u8), que no se admite para guardar sin conexión.';

  @override
  String get browser_video_detected_chip => 'Vídeo detectado';

  @override
  String get browser_video_detected_sheet_title => 'Vídeos detectados';

  @override
  String get browser_video_detected_sheet_desc =>
      'Selecciona un vídeo para descargar.';

  @override
  String get browser_video_download => 'Descargar este vídeo';

  @override
  String get browser_video_download_started => 'Descarga iniciada';

  @override
  String get browser_video_download_saved_first =>
      'Se guardará la página primero y luego comenzará la descarga';

  @override
  String get search_result_page_offline => 'Guardar sin conexión';

  @override
  String get search_result_page_offline_desc =>
      'Descarga este elemento para reproducirlo sin conexión.';

  @override
  String get download_queue_title => 'Descargas';

  @override
  String get download_clear_finished => 'Borrar finalizadas';

  @override
  String get download_empty => 'No hay descargas activas';

  @override
  String get download_status_queued => 'En cola';

  @override
  String get download_status_completed => 'Completado';

  @override
  String get download_status_failed => 'Fallido';

  @override
  String get download_cancel_all_confirm => '¿Cancelar todas las descargas?';

  @override
  String get download_status_canceled => 'Cancelado';

  @override
  String get download_premium_required_title => 'Función Premium';

  @override
  String get download_premium_required_body =>
      'La descarga sin conexión está disponible en los planes Premium y Pro.';

  @override
  String get detail_page_rate => 'Calificación';

  @override
  String get detail_page_title => 'Título';

  @override
  String get detail_page_title_placeholder => 'Título';

  @override
  String get detail_page_cast_short => 'Reparto';

  @override
  String get detail_page_genre_short => 'Género';

  @override
  String get detail_page_series_short => 'Serie';

  @override
  String get detail_page_maker_short => 'Productora';

  @override
  String get detail_page_label_short => 'Sello';

  @override
  String get detail_page_cast => 'Reparto (# múltiples)';

  @override
  String get detail_page_cast_placeholder => '#Actor1 #Actor2 ...';

  @override
  String get detail_page_genre => 'Género (# múltiples)';

  @override
  String get detail_page_genre_placeholder => '#Género1 #Género2 ...';

  @override
  String get detail_page_series => 'Serie (# múltiples)';

  @override
  String get detail_page_series_placeholder => '#Serie1 #Serie2 ...';

  @override
  String get detail_page_label => 'Etiqueta (# múltiples)';

  @override
  String get detail_page_label_placeholder => '#Etiqueta1 #Etiqueta2 ...';

  @override
  String get detail_page_maker => 'Productor (# múltiples)';

  @override
  String get detail_page_maker_placeholder => '#Productor1 #Productor2 ...';

  @override
  String get detail_page_paste_url => 'Pegar URL';

  @override
  String get detail_page_fetch_title => 'Obtener título desde URL';

  @override
  String get detail_page_list => 'Lista';

  @override
  String get detail_page_memo => 'Nota';

  @override
  String get detail_page_fetch_title_fail => 'Título no encontrado.';

  @override
  String get detail_page_fetch_page_fail => 'Error al cargar la página.';

  @override
  String get detail_page_ex => 'Ocurrió un error.';

  @override
  String get detail_page_delete_confirm01 => '¿Eliminar este elemento?';

  @override
  String get detail_page_delete_confirm02 =>
      'Esta acción no se puede deshacer.';

  @override
  String get detail_page_url_unable => 'URL inválida';

  @override
  String get detail_page_review_confirm01 => '¿Te gusta ArchiVe?';

  @override
  String get detail_page_review_confirm02 => '¡Una reseña nos ayudaría mucho!';

  @override
  String get detail_page_review_contact_support =>
      'Enviar comentario o reportar error';

  @override
  String get detail_page_review_later => 'Más tarde';

  @override
  String get detail_page_review_now => 'Dejar reseña';

  @override
  String get detail_page_mail_subject => 'subject=Comentarios ArchiVe';

  @override
  String get detail_page_fetching_thumbnail => 'Obteniendo miniatura...';

  @override
  String get search_page_cast => 'Reparto';

  @override
  String get search_page_genre => 'Género';

  @override
  String get search_page_series => 'Serie';

  @override
  String get search_page_label => 'Etiqueta';

  @override
  String get search_page_maker => 'Productor';

  @override
  String get search_page_search => 'Buscar';

  @override
  String get search_page_select_category => 'Seleccionar categoría';

  @override
  String get search_page_more => 'Ver más';

  @override
  String get search_page_fold => 'Ver menos';

  @override
  String get search_page_search_title => 'Buscar por título';

  @override
  String get search_page_premium_title => 'Seleccionar varias etiquetas ★';

  @override
  String get search_page_premium_description =>
      'La búsqueda con múltiples categorías\nestá disponible solo para usuarios Premium.';

  @override
  String get search_page_segment_button_app => 'En la app';

  @override
  String get search_page_segment_button_web => 'Web';

  @override
  String get search_page_text_empty => 'Introduce un término de búsqueda';

  @override
  String get search_page_web_title => 'Búsqueda web';

  @override
  String get search_page_search_word => 'Búsqueda web';

  @override
  String get search_page_hint_web_1 => 'Búsqueda con bloqueador de anuncios';

  @override
  String get search_page_hint_web_2 => 'Ej.: anime OP';

  @override
  String get search_page_hint_web_3 =>
      'Colecciona vídeos en el navegador integrado';

  @override
  String get search_page_hint_web_4 => 'Ej.: en vivo 2026';

  @override
  String get search_page_hint_web_5 => 'Profundiza en tus sitios favoritos';

  @override
  String get search_page_hint_web_6 => 'Ej.: recetas fáciles';

  @override
  String get search_page_select_site => 'Sitios favoritos';

  @override
  String get search_page_select_site_help_title => 'Filtrar por sitio';

  @override
  String get search_page_select_site_help_description =>
      'Puedes acotar la búsqueda de vídeos a sitios concretos. Registra tus sitios de vídeo favoritos y busca solo dentro de ellos. Selecciona un sitio de la lista y pulsa el botón de buscar.';

  @override
  String get search_page_open_site => 'Abrir sitio';

  @override
  String get search_page_modify_favorite => 'Editar favoritos';

  @override
  String get search_page_site_name => 'Nombre del sitio';

  @override
  String get search_page_input_all => 'Completa todos los campos';

  @override
  String get search_page_add_favorite => 'Añadir sitio favorito';

  @override
  String get search_page_random_loading =>
      'Seleccionando la recomendación de hoy…';

  @override
  String get search_page_random_this => '¡La recomendación de hoy!';

  @override
  String get search_page_random_again => 'Girar de nuevo';

  @override
  String get search_result_page_site_saved => 'Sitio guardado';

  @override
  String get search_result_page_saving_as_item => 'Guardar elemento';

  @override
  String get search_result_page_saving_list => 'Lista de destino';

  @override
  String get search_result_page_url_already_saved =>
      'Esta URL ya está guardada';

  @override
  String get search_result_page_url_already_saved_offline_prompt =>
      '¿Quieres descargar este elemento para uso sin conexión?';

  @override
  String get search_result_page_url_already_saved_and_downloaded =>
      'Este elemento ya está guardado y descargado';

  @override
  String get download_retry => 'Reintentar';

  @override
  String get player_minimize => 'Cambiar a mini reproductor';

  @override
  String get player_close => 'Cerrar';

  @override
  String get player_speed => 'Velocidad de reproducción';

  @override
  String player_speed_x(String v) {
    return '${v}x';
  }

  @override
  String get player_speed_custom => 'Personalizado';

  @override
  String get player_bookmarks => 'Marcadores';

  @override
  String get player_bookmarks_empty => 'Aún no hay marcadores';

  @override
  String get browser_video_size => 'Tamaño';

  @override
  String get browser_video_size_unknown => 'Tamaño desconocido';

  @override
  String get browser_video_quality => 'Calidad';

  @override
  String get browser_tab_max_reached =>
      'Se alcanzó el límite de pestañas. Cierra una para abrir una nueva.';

  @override
  String get browser_tabs_title => 'Pestañas';

  @override
  String get browser_new_tab => 'Nueva pestaña';

  @override
  String get offline_quality_title => 'Calidad sin conexión';

  @override
  String get offline_quality_desc => 'Elige la calidad de vídeo para descargar';

  @override
  String get offline_quality_none => 'Sin descarga sin conexión';

  @override
  String get offline_quality_audio_only => 'Solo audio';

  @override
  String get download_notification_running => 'Descargando';

  @override
  String get download_notification_complete => 'Descarga completada';

  @override
  String get download_notification_error => 'Error de descarga';

  @override
  String get download_notification_paused => 'En pausa';

  @override
  String get download_notification_permission_title =>
      'Se necesitan notificaciones para descargar en segundo plano';

  @override
  String get download_notification_permission_body =>
      'Sin permiso de notificaciones, las descargas se detienen al salir de la app, especialmente con datos móviles. Activa las notificaciones en Ajustes.';

  @override
  String get search_result_page_has_saved => 'El artículo ha sido guardado';

  @override
  String search_result_page_delete_site(Object siteName) {
    return '¿Eliminar \"$siteName\" de favoritos?';
  }

  @override
  String get search_result_page_new_list => 'Nueva lista';

  @override
  String get search_result_page_input_list_name =>
      'Introducir nombre de la lista';

  @override
  String get search_result_page_list_already_exists =>
      'Ya existe una lista con ese nombre';

  @override
  String get search_result_page_history => 'Historial';

  @override
  String get search_result_page_ad_remainder01 =>
      'Se mostrará un anuncio después del próximo guardado';

  @override
  String get search_result_page_ad_remainder02 => 'Mostrar anuncio';

  @override
  String get analytics => 'Estadísticas';

  @override
  String get analytics_page_summary => 'Resumen';

  @override
  String analytics_page_item_count(Object totalWorks) {
    return 'Elementos guardados: $totalWorks';
  }

  @override
  String get analytics_page_recent_additions =>
      'Elementos añadidos recientemente';

  @override
  String analytics_page_piechart_others(Object percent) {
    return 'Otros\n$percent%';
  }

  @override
  String get analytics_page_view_count_top5 => 'Top 5 más vistos';

  @override
  String get analytics_page_no_view_records_title =>
      'Aún no hay registros de vistas';

  @override
  String get analytics_page_no_view_records_hint =>
      'Las vistas registradas en el detalle del elemento aparecerán aquí';

  @override
  String get analytics_page_no_data => 'No hay datos disponibles';

  @override
  String get analytics_page_evaluation => 'Calificación';

  @override
  String get analytics_page_cast => 'Reparto';

  @override
  String get analytics_page_genre => 'Género';

  @override
  String get analytics_page_series => 'Serie';

  @override
  String get analytics_page_label => 'Etiqueta';

  @override
  String get analytics_page_maker => 'Productor';

  @override
  String get analytics_page_premium_title => 'Estadísticas ★';

  @override
  String get analytics_page_premium_description =>
      'Las funciones de estadísticas están disponibles en ArchiVe Premium.\nActualiza para usarlas.';

  @override
  String get analytics_page_premium_button => 'Ver detalles Premium';

  @override
  String analytics_page_list_value(Object entry, Object percent) {
    return '$percent% ($entry elementos)';
  }

  @override
  String get analytics_page_count => '(vistas)';

  @override
  String analytics_page_toolchip_count(Object rod) {
    return '$rod vistas';
  }

  @override
  String get analytics_page_no_title => 'Sin título';

  @override
  String get analytics_page_item_count_top5 => 'Top 5 por número de elementos';

  @override
  String get analytics_page_kpi_saved_count => 'Guardados';

  @override
  String get analytics_page_kpi_total_view_count => 'Vistas totales';

  @override
  String get analytics_page_kpi_rating_rate => 'Tasa de calificación';

  @override
  String get analytics_page_most_watched => 'Más visto';

  @override
  String analytics_page_view_times(Object count) {
    return 'Visto $count veces';
  }

  @override
  String analytics_page_total_view_subtitle(Object count) {
    return 'Vistas totales: $count';
  }

  @override
  String analytics_page_rated_subtitle(Object ratedCount, Object total) {
    return 'Calificados $ratedCount / $total';
  }

  @override
  String get analytics_page_unit_items => 'ítems';

  @override
  String analytics_page_ranked_row_stat(Object count, Object percent) {
    return '$percent%  $count ítems';
  }

  @override
  String analytics_page_times_unit(Object count) {
    return '$count veces';
  }

  @override
  String get analytics_page_view_count_by_rating => 'Vistas por calificación';

  @override
  String get analytics_page_saved_by_list => 'Guardados por lista';

  @override
  String analytics_page_list_count_subtitle(Object count) {
    return '$count listas';
  }

  @override
  String analytics_page_type_count_subtitle(Object count) {
    return '$count tipos';
  }

  @override
  String get settings => 'Ajustes';

  @override
  String get settings_page_dark_mode => 'Modo oscuro';

  @override
  String get settings_page_theme_color => 'Color del tema';

  @override
  String get settings_page_theme_color_orange => 'Naranja';

  @override
  String get settings_page_theme_color_random => 'Aleatorio';

  @override
  String get settings_page_theme_color_green => 'Verde';

  @override
  String get settings_page_theme_color_blue => 'Azul';

  @override
  String get settings_page_theme_color_white => 'Blanco';

  @override
  String get settings_page_theme_color_red => 'Rojo';

  @override
  String get settings_page_theme_color_yellow => 'Amarillo';

  @override
  String get settings_page_thumbnail_visibility =>
      'Mostrar miniaturas en listas';

  @override
  String get settings_page_save_status => 'Elementos';

  @override
  String get settings_page_offline_videos => 'Vídeos sin conexión';

  @override
  String get settings_page_offline_total_size => 'Tamaño total sin conexión';

  @override
  String get settings_page_save_count => 'Marcadores';

  @override
  String get settings_page_watch_count => 'Vistas de hoy';

  @override
  String settings_page_watch_ad_today(Object watchedAdsToday) {
    return '$watchedAdsToday / 5';
  }

  @override
  String get settings_page_watch_ad => 'Ver anuncio (+1 espacio)';

  @override
  String settings_page_watch_ad_with_count(int watched, int limit) {
    return 'Ver anuncio +1 espacio (Hoy: $watched/$limit)';
  }

  @override
  String get settings_page_ad_limit_reached =>
      'Límite diario de anuncios alcanzado';

  @override
  String get settings_page_already_purchased => 'Ya comprado.';

  @override
  String get settings_page_premium => 'ArchiVe Premium';

  @override
  String get settings_page_app_version => 'Versión de la app';

  @override
  String get settings_page_plivacy_policy => 'Política de privacidad';

  @override
  String get settings_page_disable_link => 'No se puede abrir el enlace';

  @override
  String get settings_page_terms =>
      'Términos de servicio (EULA estándar de Apple)';

  @override
  String get settings_page_save_count_increased =>
      'Límite de guardado aumentado en +1';

  @override
  String get setting_page_unlimited => 'Ilimitado';

  @override
  String view_counter_view_count(Object viewCount) {
    return 'Vistas $viewCount';
  }

  @override
  String get random_image_no_image => 'No se puede cargar la imagen';

  @override
  String get random_image_change_list_name => 'Cambiar nombre de la lista';

  @override
  String get random_image_change_list_name_dialog =>
      'Cambiar nombre de la lista';

  @override
  String get random_image_change_list_name_hint =>
      'Introduce el nombre de la lista';

  @override
  String get random_image_change_list_name_confirm => 'Cambiar';

  @override
  String get random_image_delete_list => 'Eliminar lista';

  @override
  String get random_image_delete_list_dialog => '¿Eliminar esta lista?';

  @override
  String get random_image_delete_list_dialog_description =>
      'Los elementos de esta lista también se eliminarán.';

  @override
  String get random_image_delete_list_confirm => 'Eliminar';

  @override
  String get premium_detail_premium_title => 'ArchiVe Premium';

  @override
  String get premium_detail_premium_item01 => 'Guardados ilimitados';

  @override
  String get premium_detail_premium_item01_desc =>
      'Sin límite del plan gratuito — gestiona cómodamente colecciones de miles de elementos';

  @override
  String get premium_detail_premium_item02 => 'Tema Dorado';

  @override
  String get premium_detail_premium_item02_desc =>
      'Aplica en toda la app una paleta dorada exclusiva de Premium';

  @override
  String get premium_detail_premium_item03 =>
      'Imágenes y miniaturas personalizadas';

  @override
  String get premium_detail_premium_item03_desc =>
      'Añade imágenes de referencia a cada elemento y elige cualquiera como miniatura';

  @override
  String get premium_detail_premium_item04 => 'Búsqueda rápida multi-etiqueta';

  @override
  String get premium_detail_premium_item04_desc =>
      'Filtra combinando reparto, género, serie y más';

  @override
  String get premium_detail_premium_item05 => 'Estadísticas y análisis';

  @override
  String get premium_detail_premium_item05_desc =>
      'Visualiza distribución de valoraciones, TOP 5 de vistas y rankings por reparto/etiqueta';

  @override
  String get premium_detail_premium_item06 => 'Experiencia sin anuncios';

  @override
  String get premium_detail_premium_item06_desc =>
      'Oculta todos los anuncios al guardar o ver vídeos, para una experiencia enfocada';

  @override
  String get premium_detail_premium_item07 => 'Reproductor de vídeo avanzado';

  @override
  String get premium_detail_premium_item07_desc =>
      'Bucle A-B, marcadores, reproducción solo de audio y temporizador para ver a tu manera';

  @override
  String get unlock_sheet_title => 'Ya disponible para ti';

  @override
  String get unlock_sheet_hint =>
      'Busca esta marca para probar las nuevas funciones';

  @override
  String get premium_detail_note =>
      'Después de la prueba gratuita de 3 días, la suscripción se renovará automáticamente.\nCancela cuando quieras.';

  @override
  String get premium_detail_restore_not_found =>
      'No se encontró historial de compras';

  @override
  String get premium_detail_free_trial_badge => '3 días gratis';

  @override
  String get premium_detail_start_trial => 'Comenzar prueba gratuita de 3 días';

  @override
  String premium_detail_price_after_trial(Object price) {
    return 'Luego $price / mes';
  }

  @override
  String get premium_detail_restore_button => 'Restaurar compras';

  @override
  String get premium_detail_purchase_complete => '¡Premium comprado con éxito!';

  @override
  String get premium_detail_restart_message =>
      'Las funciones Premium se han activado.\nLa aplicación se reiniciará.';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get tutorial_01 => 'Primero, crea una lista.';

  @override
  String get tutorial_02 => 'Abre la lista que acabas de crear.';

  @override
  String get tutorial_03 => 'Pulsa el botón + para añadir un elemento.';

  @override
  String get tutorial_04 => 'Introduce la URL del video o contenido.';

  @override
  String get tutorial_05 =>
      'Pulsa este botón para obtener el título automáticamente.';

  @override
  String get tutorial_06 => 'Por último, guarda para añadirlo a la lista.';

  @override
  String get start_tutorial_dialog => '¿Reiniciar el tutorial?';

  @override
  String get start_tutorial_dialog_description =>
      'Se mostrarán nuevamente los pasos desde la creación de la lista.';

  @override
  String get completed_tutorial => '¡Tutorial completado!\n¡Buen trabajo!';

  @override
  String get tutorial_list_name => 'Ver más tarde';

  @override
  String get tutorial_slide_title_01 => 'Gestor de videos\nSin descargas';

  @override
  String get tutorial_slide_dict_01 =>
      'Colecciona videos ilimitados sin usar almacenamiento';

  @override
  String get tutorial_slide_image_01 => 'assets/tutorial/english01.png';

  @override
  String get tutorial_slide_title_02 => '[2 pasos fáciles]\n1. Copiar la URL';

  @override
  String get tutorial_slide_dict_02 =>
      'Copia el enlace compartido o la URL del navegador desde cualquier sitio de videos';

  @override
  String get tutorial_slide_image_02 => 'assets/tutorial/english02.png';

  @override
  String get tutorial_slide_title_03 => '[2 pasos fáciles]\n2. Guardar la URL';

  @override
  String get tutorial_slide_dict_03 =>
      'Pega para guardar\nAñade calificaciones, etiquetas y notas';

  @override
  String get tutorial_slide_image_03 => 'assets/tutorial/english03.png';

  @override
  String get tutorial_slide_title_04 => 'Buscar en la app';

  @override
  String get tutorial_slide_dict_04 =>
      'Encuentra videos guardados al instante por título o etiquetas';

  @override
  String get tutorial_slide_image_04 => 'assets/tutorial/english04.png';

  @override
  String get tutorial_slide_title_05 => 'Búsqueda web';

  @override
  String get tutorial_slide_dict_05 =>
      'Navega y guarda videos al instante con el navegador integrado';

  @override
  String get tutorial_slide_image_05 => 'assets/tutorial/english05.png';

  @override
  String get tutorial_slide_title_06 => 'Posibilidades ilimitadas';

  @override
  String get tutorial_slide_dict_06 =>
      '¡Crea tu propia colección personal de videos!';

  @override
  String get tutorial_slide_image_06 => 'assets/tutorial/english06.png';

  @override
  String get tutorial_slide_next => 'Siguiente';

  @override
  String get tutorial_slide_start => 'Comenzar';

  @override
  String get share_saved => 'Guardado desde compartir';

  @override
  String get share_already_saved => 'Esta URL ya está guardada';

  @override
  String get community_tags_consent_title =>
      '¿Quieres colaborar con «Etiquetas de la comunidad»?';

  @override
  String get community_tags_consent_body =>
      'Agregaremos de forma anónima la URL, el título y las etiquetas (reparto, género, serie, sello, productora) de los elementos que guardes para mejorar las sugerencias de etiquetas. También recibirás etiquetas que otras personas pusieron a elementos iguales o similares.\n\n- Nunca se envían notas, valoraciones ni nombres de listas\n- Solo se sugieren etiquetas usadas por 3 o más personas\n- Puedes dejarlo cuando quieras en Ajustes (tus etiquetas se retirarán del recuento)';

  @override
  String get community_tags_consent_accept => 'Colaborar';

  @override
  String get community_tags_consent_decline => 'Ahora no';

  @override
  String get settings_page_community_tags =>
      'Colaborar con «Etiquetas de la comunidad»';

  @override
  String get settings_page_community_tags_desc =>
      'Comparte tus etiquetas de forma anónima para mejorar la sugerencia de etiquetas';

  @override
  String get detail_page_ai_from_community => 'Etiquetas de la comunidad';

  @override
  String get duplicate_url_title => 'Ya guardado';

  @override
  String get duplicate_url_message =>
      'Ya hay un elemento guardado con esta URL. ¿Quieres sobrescribirlo?';

  @override
  String get duplicate_url_overwrite => 'Sobrescribir';

  @override
  String get duplicate_url_overwritten => 'Sobrescrito';

  @override
  String get share_dialog_title => 'Guardar en ArchiVe';

  @override
  String get share_list_section => 'Lista';

  @override
  String get share_title_hint => 'Introduce el título';

  @override
  String get clipboard_dialog_title => '¿Añadir URL del portapapeles?';

  @override
  String get ranking_page_add_item => 'Añadir elemento';

  @override
  String get search_page_url_cant_open => 'No se puede abrir esta URL';

  @override
  String get premium_detail_plan_monthly => 'Mensual';

  @override
  String get premium_detail_plan_annual => 'Anual';

  @override
  String get premium_detail_best_value => 'MEJOR VALOR';

  @override
  String premium_detail_save_percent(String percent) {
    return 'Ahorra $percent%';
  }

  @override
  String get premium_detail_per_month => '/ mes';

  @override
  String get premium_detail_per_year => '/ año';

  @override
  String premium_detail_price_after_trial_yearly(String price) {
    return 'Luego $price / año';
  }

  @override
  String get settings_page_free_plan => 'Plan gratis';

  @override
  String get settings_page_current_plan => 'Plan actual';

  @override
  String get settings_page_premium_details_link =>
      'Desbloquea el límite de guardado y ve más detalles';

  @override
  String get settings_page_section_appearance => 'Apariencia';

  @override
  String get settings_page_section_about => 'Acerca de';

  @override
  String get settings_page_section_legal => 'Legal';

  @override
  String get settings_page_period_monthly => 'Mensual';

  @override
  String get settings_page_period_annual => 'Anual';

  @override
  String get settings_page_theme_color_pink => 'Rosa';

  @override
  String get settings_page_theme_color_purple => 'Morado';

  @override
  String get settings_page_theme_color_teal => 'Verde azulado';

  @override
  String get login_page_title => 'Iniciar sesión';

  @override
  String get login_page_description =>
      'Inicia sesión para usar las funciones de ArchiVe Pro.';

  @override
  String get login_with_apple => 'Iniciar sesión con Apple';

  @override
  String get login_with_google => 'Iniciar sesión con Google';

  @override
  String get login_failed => 'Error al iniciar sesión';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get logout_confirm => '¿Cerrar sesión?';

  @override
  String get settings_page_section_account => 'Cuenta';

  @override
  String get settings_page_not_signed_in => 'No has iniciado sesión';

  @override
  String get pro_detail_title => 'ArchiVe Pro';

  @override
  String get pro_detail_subtitle =>
      'Todas las funciones Premium más lo siguiente';

  @override
  String get pro_detail_feature_all_premium =>
      'Todas las funciones del plan Premium';

  @override
  String get pro_detail_feature_all_premium_desc =>
      'Incluye todas las funciones Premium (guardados ilimitados, estadísticas, búsqueda multi-etiqueta, sin anuncios, tema Dorado, etc.)';

  @override
  String get pro_detail_feature_cloud_sync => 'Sincronización en la nube';

  @override
  String get pro_detail_feature_cloud_sync_desc =>
      'Tu colección se sincroniza entre dispositivos a través de la nube — sobrevive cambios de móvil';

  @override
  String get pro_detail_feature_ai_tagging => 'Sugerencia de etiquetas';

  @override
  String get pro_detail_feature_ai_tagging_desc =>
      'La IA sugiere género, reparto, serie, etc. a partir de la URL y el título, también con etiquetas de la comunidad (ilimitado)';

  @override
  String get pro_detail_feature_ai_recommend =>
      'Palabras clave recomendadas por IA';

  @override
  String get pro_detail_feature_ai_recommend_desc =>
      'La IA recomienda qué buscar a continuación según las tendencias de tu biblioteca';

  @override
  String get pro_detail_feature_monthly_report => 'Informe mensual con IA';

  @override
  String get pro_detail_feature_monthly_report_desc =>
      'Recibe cada mes un resumen generado por IA de tus tendencias de visualización y favoritos';

  @override
  String get pro_detail_feature_public_sharing => 'Listas públicas';

  @override
  String get pro_detail_feature_public_sharing_desc =>
      'Comparte tus listas favoritas con otros usuarios mediante URL';

  @override
  String get pro_detail_feature_theme_teal => 'Tema Verde azulado';

  @override
  String get pro_detail_feature_theme_teal_desc =>
      'Aplica en toda la app una paleta verde azulada exclusiva de Pro';

  @override
  String get plans_page_title => 'Planes';

  @override
  String get plans_page_current_badge => 'Actual';

  @override
  String get plans_page_includes_premium =>
      'Incluye todas las funciones Premium';

  @override
  String get detail_page_ai_suggest => 'Sugerir etiquetas';

  @override
  String get detail_page_ai_suggest_dialog_title => 'Sugerencia de etiquetas';

  @override
  String get detail_page_ai_suggest_dialog_hint =>
      '¡Estas son las etiquetas recomendadas! Selecciona las que quieras aplicar.';

  @override
  String get detail_page_ai_apply => 'Aplicar';

  @override
  String get detail_page_ai_no_suggestions => 'Sin sugerencias';

  @override
  String get detail_page_ai_from_library => 'Desde etiquetas existentes';

  @override
  String get detail_page_ai_daily_limit_title =>
      'Límite diario de sugerencias alcanzado';

  @override
  String get detail_page_ai_daily_limit_body =>
      'La sugerencia de etiquetas está disponible una vez al día en los planes Gratis / Premium.\nCambia a Pro para uso ilimitado.';

  @override
  String get detail_page_ai_upgrade_pro => 'Ver plan Pro';

  @override
  String get detail_page_ai_loading => 'Sugiriendo etiquetas...';

  @override
  String get detail_page_ai_error => 'Error en la sugerencia de etiquetas';

  @override
  String get share_title => 'Compartir lista';

  @override
  String get share_loading => 'Compartiendo...';

  @override
  String get share_url_label => 'URL de compartir';

  @override
  String get share_copy => 'Copiar';

  @override
  String get share_copied => 'Copiado';

  @override
  String get share_unshare => 'Dejar de compartir';

  @override
  String get share_unshare_confirm => '¿Dejar de compartir esta lista?';

  @override
  String get share_create_action => 'Compartir esta lista';

  @override
  String get share_error => 'Error al compartir';

  @override
  String get share_open_url => 'Abrir URL de compartir';

  @override
  String get share_description =>
      'Cualquiera con la URL puede ver esta lista (solo lectura)';

  @override
  String get share_limit_notice => 'Se compartirán hasta 200 elementos';

  @override
  String get analytics_monthly_report_title => 'Resumen IA';

  @override
  String get analytics_monthly_report_show => 'Mostrar informe mensual IA';

  @override
  String analytics_monthly_report_subtitle(int days) {
    return 'Resumen de los últimos $days días';
  }

  @override
  String get analytics_monthly_report_generate => 'Generar resumen';

  @override
  String get analytics_monthly_report_regenerate => 'Regenerar';

  @override
  String get analytics_monthly_report_loading => 'La IA está analizando...';

  @override
  String get analytics_monthly_report_empty =>
      'Toca para que la IA resuma tu actividad de archivo de este mes.';

  @override
  String get analytics_monthly_report_error => 'Error de informe';

  @override
  String get analytics_monthly_report_cached => 'Desde caché';

  @override
  String get search_result_loading => 'Cargando';

  @override
  String get grid_page_move_action => 'Mover';

  @override
  String get grid_page_move_to_list_title => 'Selecciona la lista de destino';

  @override
  String get grid_page_move_done => 'elementos movidos';

  @override
  String get undo => 'Deshacer';

  @override
  String get settings_page_theme_color_gold => 'Dorado';

  @override
  String get plans_page_premium_short => 'Premium';

  @override
  String get plans_page_pro_short => 'Pro';

  @override
  String subscription_prompt_body(String planName, String feature) {
    return 'Con el plan $planName puedes $feature.';
  }

  @override
  String subscription_prompt_question(String planName) {
    return '¿Ver los detalles del plan $planName?';
  }

  @override
  String subscription_prompt_confirm(String planName) {
    return 'Ver detalles de $planName';
  }

  @override
  String get purchase_feature_custom_thumbnail =>
      'añadir y personalizar miniaturas';

  @override
  String get purchase_feature_analytics => 'usar estadísticas y análisis';

  @override
  String get purchase_feature_player_extras =>
      'usar el volumen del reproductor y el temporizador';

  @override
  String get purchase_feature_save_limit => 'eliminar el límite de guardados';

  @override
  String get purchase_feature_theme_gold => 'aplicar el tema Dorado';

  @override
  String get purchase_feature_theme_teal => 'aplicar el tema Verde azulado';

  @override
  String get purchase_feature_cloud_backup =>
      'hacer copia de seguridad en la nube';

  @override
  String get purchase_feature_cloud_restore =>
      'restaurar desde una copia de la nube';

  @override
  String get purchase_feature_public_sharing => 'compartir y publicar listas';

  @override
  String get purchase_feature_ai_monthly_report =>
      'generar el informe mensual con IA';

  @override
  String get purchase_feature_ai_recommend =>
      'generar recomendaciones de palabras clave con IA';

  @override
  String get purchase_feature_ai_tagging_unlimited =>
      'usar la sugerencia de etiquetas sin límite';

  @override
  String get purchase_feature_multi_tag_search =>
      'filtrar combinando varias etiquetas';

  @override
  String get plans_page_free_short => 'Gratis';

  @override
  String get plans_page_free_price => '0 €';

  @override
  String get plans_page_free_item01 => 'Guarda hasta 100 elementos';

  @override
  String get plans_page_free_item02 => 'Ver anuncios: +5 cupos/día';

  @override
  String get plans_page_free_item03 => 'Buscar con una sola etiqueta';

  @override
  String get plans_page_free_item04 => 'Con anuncios';

  @override
  String get share_pro_required_title => 'Función del plan Pro';

  @override
  String get share_pro_required_description =>
      'Compartir listas públicas requiere la compra del plan Pro.';

  @override
  String get share_pro_required_action => 'Ver plan Pro';

  @override
  String get pro_locked_badge => 'Solo Pro';

  @override
  String get pro_locked_unlock => 'Desbloquear con Pro';

  @override
  String get apple_signin_warning_title => '¿Iniciar sesión con Apple?';

  @override
  String get apple_signin_warning_description =>
      'Las cuentas de Apple no se pueden usar en Android, por lo que los datos no se compartirán entre plataformas. Recomendamos Google si vas a usar varios dispositivos.';

  @override
  String get apple_signin_warning_continue => 'Continuar con Apple';

  @override
  String get login_page_android_migration_note =>
      'Si piensas cambiar de iPhone a Android, inicia sesión con Google. Las cuentas de Apple no pueden iniciar sesión en Android, por lo que no podrías restaurar tu copia de seguridad allí.';

  @override
  String get settings_page_manage_subscription => 'Gestionar suscripción';

  @override
  String get search_page_ai_recommend_title => 'Sugerencias de IA';

  @override
  String get search_page_ai_recommend_subtitle => 'Ideas según tu biblioteca';

  @override
  String get search_page_ai_recommend_generate => 'Obtener sugerencias';

  @override
  String get search_page_ai_recommend_refresh => 'Regenerar';

  @override
  String get search_page_ai_recommend_loading => 'La IA está analizando...';

  @override
  String get search_page_ai_recommend_error => 'Error al obtener sugerencias';

  @override
  String get search_page_ai_recommend_empty =>
      'No hay suficientes elementos guardados para sugerir. Añade más y vuelve a intentarlo.';

  @override
  String get search_page_ai_recommend_intro =>
      'Pulsa el botón para que la IA sugiera palabras clave relacionadas con tu biblioteca.';

  @override
  String get tutorial_tips_title => 'Hay más formas de añadir elementos';

  @override
  String get tutorial_tips_share_title => 'Añadir desde el menú de compartir';

  @override
  String get tutorial_tips_share_desc =>
      'Elige ArchiVe en el menú de compartir de otra app para guardar al instante la página que estás viendo. (No disponible en algunos dispositivos.)';

  @override
  String get tutorial_tips_browser_title =>
      'Añadir con el botón de guardar del navegador';

  @override
  String get tutorial_tips_browser_desc =>
      'Los vídeos que encuentres en el navegador integrado se añaden a tu lista con un solo toque.';

  @override
  String get tutorial_tips_footer => '¡Pruébalo!';

  @override
  String get tutorial_tips_start => 'Empezar';

  @override
  String get settings_page_display_names =>
      'Cambiar nombres de valoraciones y etiquetas';

  @override
  String get settings_page_display_names_desc =>
      'Deja un campo vacío para recuperar su nombre predeterminado.';

  @override
  String settings_page_rating_name_n(int n) {
    return 'Valoración $n';
  }

  @override
  String settings_page_tag_name_n(int n) {
    return 'Etiqueta $n';
  }

  @override
  String get settings_page_display_names_saved => 'Nombres guardados';

  @override
  String detail_page_tag_multi(String name) {
    return '$name (# varios)';
  }

  @override
  String detail_page_tag_placeholder(String name) {
    return '#${name}1 #${name}2 ...';
  }

  @override
  String get home_widget_remove => 'Quitar';

  @override
  String get pro_detail_purchase_complete => '¡Pro comprado con éxito!';

  @override
  String get pro_detail_restart_message =>
      'Las funciones Pro se han activado.\nLa aplicación se reiniciará.';
}
