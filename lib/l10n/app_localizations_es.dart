// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_save => 'Guardar';

  @override
  String get common_delete => 'Eliminar';

  @override
  String get common_confirm => 'Confirmar';

  @override
  String get common_close => 'Cerrar';

  @override
  String get common_continue => 'Continuar';

  @override
  String get common_edit => 'Editar';

  @override
  String get common_search => 'Buscar';

  @override
  String get common_notNow => 'Ahora no';

  @override
  String get common_optional => 'Opcional';

  @override
  String get common_errorLoading => 'Error al cargar datos';

  @override
  String common_errorGeneric(Object error) {
    return 'Error: $error';
  }

  @override
  String get common_skip => 'Saltar';

  @override
  String get shell_tab_home => 'Inicio';

  @override
  String get shell_tab_plans => 'Planes';

  @override
  String get shell_tab_add => 'Añadir';

  @override
  String get shell_tab_stats => 'Stats';

  @override
  String get shell_tab_profile => 'Perfil';

  @override
  String get badge_pro => 'PRO ';

  @override
  String get badge_pro_short => 'PRO';

  @override
  String get snackbar_movementSaved => 'Movimiento guardado';

  @override
  String get snackbar_transferSaved => 'Transferencia guardada';

  @override
  String get snackbar_jarCreated => 'Hucha creada';

  @override
  String get snackbar_jarUpdated => 'Hucha actualizada';

  @override
  String get snackbar_jarDeleted => 'Hucha eliminada';

  @override
  String get snackbar_accountCreated => 'Cuenta creada';

  @override
  String get snackbar_accountUpdated => 'Cuenta actualizada';

  @override
  String get snackbar_debtCreated => 'Deuda creada';

  @override
  String get snackbar_moneyMoved => 'Dinero movido';

  @override
  String get snackbar_moneyMovedJars => 'Dinero movido entre huchas';

  @override
  String get snackbar_moneyMovedJar => 'Dinero movido a la hucha';

  @override
  String get snackbar_dayReviewed => 'Día revisado ✓';

  @override
  String get snackbar_movementDeleted => 'Movimiento eliminado';

  @override
  String snackbar_backupSaved(Object path) {
    return 'Backup guardado en $path';
  }

  @override
  String get snackbar_backupRestored =>
      'Backup restaurado. Reinicia la app para ver los cambios.';

  @override
  String snackbar_backupError(Object error) {
    return 'Error: $error';
  }

  @override
  String get label_name => 'Nombre';

  @override
  String get label_type => 'Tipo';

  @override
  String get label_date => 'Fecha';

  @override
  String get label_note => 'Nota';

  @override
  String get label_category => 'Categoría';

  @override
  String get label_account => 'Cuenta';

  @override
  String get label_icon => 'Icono';

  @override
  String get label_color => 'Color';

  @override
  String get label_amount => 'Importe';

  @override
  String get label_optional => 'Opcional';

  @override
  String get action_archive => 'Archivar';

  @override
  String get action_unarchive => 'Desarchivar';

  @override
  String get action_delete => 'Eliminar';

  @override
  String get action_save => 'Guardar';

  @override
  String get action_edit => 'Editar';

  @override
  String get time_now => 'Ahora';

  @override
  String time_minutesAgo(Object n) {
    return 'Hace $n min';
  }

  @override
  String time_hoursAgo(Object n) {
    return 'Hace ${n}h';
  }

  @override
  String get time_yesterday => 'Ayer';

  @override
  String time_daysAgo(Object n) {
    return 'Hace $n días';
  }

  @override
  String time_weeksAgo(Object n) {
    return 'Hace $n sem';
  }

  @override
  String get weekday_monday => 'Lunes';

  @override
  String get weekday_tuesday => 'Martes';

  @override
  String get weekday_wednesday => 'Miércoles';

  @override
  String get weekday_thursday => 'Jueves';

  @override
  String get weekday_friday => 'Viernes';

  @override
  String get weekday_saturday => 'Sábado';

  @override
  String get weekday_sunday => 'Domingo';

  @override
  String get weekday_short_mon => 'Lu';

  @override
  String get weekday_short_tue => 'Ma';

  @override
  String get weekday_short_wed => 'Mi';

  @override
  String get weekday_short_thu => 'Ju';

  @override
  String get weekday_short_fri => 'Vi';

  @override
  String get weekday_short_sat => 'Sa';

  @override
  String get weekday_short_sun => 'Do';

  @override
  String get month_january => 'Enero';

  @override
  String get month_february => 'Febrero';

  @override
  String get month_march => 'Marzo';

  @override
  String get month_april => 'Abril';

  @override
  String get month_may => 'Mayo';

  @override
  String get month_june => 'Junio';

  @override
  String get month_july => 'Julio';

  @override
  String get month_august => 'Agosto';

  @override
  String get month_september => 'Septiembre';

  @override
  String get month_october => 'Octubre';

  @override
  String get month_november => 'Noviembre';

  @override
  String get month_december => 'Diciembre';

  @override
  String get month_short_jan => 'Ene';

  @override
  String get month_short_feb => 'Feb';

  @override
  String get month_short_mar => 'Mar';

  @override
  String get month_short_apr => 'Abr';

  @override
  String get month_short_may => 'May';

  @override
  String get month_short_jun => 'Jun';

  @override
  String get month_short_jul => 'Jul';

  @override
  String get month_short_aug => 'Ago';

  @override
  String get month_short_sep => 'Sep';

  @override
  String get month_short_oct => 'Oct';

  @override
  String get month_short_nov => 'Nov';

  @override
  String get month_short_dec => 'Dic';

  @override
  String get month_lower_january => 'enero';

  @override
  String get month_lower_february => 'febrero';

  @override
  String get month_lower_march => 'marzo';

  @override
  String get month_lower_april => 'abril';

  @override
  String get month_lower_may => 'mayo';

  @override
  String get month_lower_june => 'junio';

  @override
  String get month_lower_july => 'julio';

  @override
  String get month_lower_august => 'agosto';

  @override
  String get month_lower_september => 'septiembre';

  @override
  String get month_lower_october => 'octubre';

  @override
  String get month_lower_november => 'noviembre';

  @override
  String get month_lower_december => 'diciembre';

  @override
  String get recurrence_daily => 'Diario';

  @override
  String get recurrence_weekly => 'Semanal';

  @override
  String get recurrence_monthly => 'Mensual';

  @override
  String get recurrence_yearly => 'Anual';

  @override
  String get recurrence_everyDay => 'Cada día';

  @override
  String get recurrence_everyWeek => 'Cada semana';

  @override
  String get recurrence_everyMonth => 'Cada mes';

  @override
  String get recurrence_everyYear => 'Cada año';

  @override
  String get movement_type_expense => 'Gasto';

  @override
  String get movement_type_income => 'Ingreso';

  @override
  String get movement_type_transfer => 'Transferencia';

  @override
  String movement_jar_transfer_to(Object jarName) {
    return 'Ingreso a hucha $jarName';
  }

  @override
  String movement_jar_transfer_from(Object jarName) {
    return 'Retiro de hucha $jarName';
  }

  @override
  String movement_jar_transfer_between(Object fromJar, Object toJar) {
    return 'Traspaso de $fromJar a $toJar';
  }

  @override
  String movement_transfer_to_account(Object accountName) {
    return 'Traspaso a $accountName';
  }

  @override
  String get movement_new_title => 'Añadir Movimiento';

  @override
  String get movement_edit_title => 'Editar Movimiento';

  @override
  String get movement_detail_title => 'Detalle';

  @override
  String get movement_save_button => 'Guardar Movimiento';

  @override
  String get movement_delete_button => 'Eliminar movimiento';

  @override
  String get movement_delete_dialog_title => 'Eliminar movimiento';

  @override
  String get movement_delete_confirmation =>
      '¿Estás seguro? Esta acción no se puede deshacer.';

  @override
  String get movement_amount_label => 'Monto';

  @override
  String get movement_note_hint => 'Nota';

  @override
  String get movement_select_category => 'Seleccionar Categoría';

  @override
  String get movement_select_account => 'Seleccionar Cuenta';

  @override
  String get movement_select_jar => 'Seleccionar hucha';

  @override
  String get movement_source_account => 'Cuenta origen';

  @override
  String get movement_dest_account => 'Cuenta destino';

  @override
  String get movement_dest_label => 'Destino:';

  @override
  String get movement_dest_account_chip => 'Cuenta';

  @override
  String get movement_dest_jar_chip => 'Hucha';

  @override
  String get movement_jar_optional => 'Hucha (opcional)';

  @override
  String get movement_roundup_toggle => 'Redondeo';

  @override
  String get movement_roundup_suffix => ' a Redondeo';

  @override
  String movement_roundup_detail(Object amount) {
    return 'Se añaden $amount a la hucha Redondeo';
  }

  @override
  String get movement_roundup_subtitle =>
      'Redondea al alza y guarda la diferencia';

  @override
  String get movement_no_categories => 'No hay categorías disponibles';

  @override
  String get movement_transfer_jar_validation =>
      'Indica el importe, la cuenta origen y la hucha destino';

  @override
  String get movement_transfer_account_validation =>
      'Indica el importe y las cuentas de origen y destino';

  @override
  String get movement_amount_category_validation =>
      'Indica el importe y la categoría';

  @override
  String movement_clipboard_paste(Object amount) {
    return 'Pegar $amount del portapapeles';
  }

  @override
  String get filter_today => 'Hoy';

  @override
  String get filter_week => 'Semana';

  @override
  String get filter_month => 'Mes';

  @override
  String get filter_all => 'Todos';

  @override
  String get filter_date_from => 'Desde';

  @override
  String get filter_date_to => 'Hasta';

  @override
  String get filter_brief_dates => 'Fechas';

  @override
  String get filter_brief_amount => 'Importe';

  @override
  String filter_brief_categories(Object n) {
    return '$n cat.';
  }

  @override
  String filter_brief_accounts(Object n) {
    return '$n cta.';
  }

  @override
  String filter_brief_jars(Object n) {
    return '$n hucha';
  }

  @override
  String get filter_brief_none => 'Sin filtros';

  @override
  String get filter_advanced_title => 'Filtros avanzados';

  @override
  String get filter_search_hint => 'Buscar en notas...';

  @override
  String get filter_clear_all => 'Limpiar todo';

  @override
  String get filter_section_search => 'Buscar';

  @override
  String get filter_section_type => 'Tipo';

  @override
  String get filter_type_all => 'Todos';

  @override
  String get filter_type_expense => 'Gasto';

  @override
  String get filter_type_income => 'Ingreso';

  @override
  String get filter_type_transfer => 'Transferencia';

  @override
  String get filter_section_dates => 'Fechas';

  @override
  String get filter_section_amount => 'Importe (€)';

  @override
  String get filter_section_categories => 'Categorías';

  @override
  String get filter_section_accounts => 'Cuentas';

  @override
  String get filter_section_jars => 'Huchas';

  @override
  String get filter_section_sort => 'Ordenar por';

  @override
  String get filter_sort_recent => 'Más reciente';

  @override
  String get filter_sort_oldest => 'Más antiguo';

  @override
  String get filter_sort_amount_desc => 'Mayor importe';

  @override
  String get filter_sort_amount_asc => 'Menor importe';

  @override
  String get filter_apply => 'Aplicar filtros';

  @override
  String get filter_min_non_negative =>
      'El importe mínimo no puede ser negativo';

  @override
  String get filter_max_non_negative =>
      'El importe máximo no puede ser negativo';

  @override
  String get filter_min_gt_max =>
      'El importe mínimo no puede ser mayor que el máximo';

  @override
  String get filter_amount_min_label => 'Mín.';

  @override
  String get filter_amount_max_label => 'Máx.';

  @override
  String get explorer_title => 'Explorar movimientos';

  @override
  String get explorer_no_results => 'Sin resultados con estos filtros';

  @override
  String get explorer_no_movements => 'No hay movimientos registrados';

  @override
  String explorer_movement_count(Object n) {
    return '$n mov.';
  }

  @override
  String explorer_show_more(Object n) {
    return 'Ver más ($n restantes)';
  }

  @override
  String explorer_chip_search(Object text) {
    return 'Buscar: \"$text\"';
  }

  @override
  String explorer_chip_from(Object date) {
    return 'Desde $date';
  }

  @override
  String explorer_chip_to(Object date) {
    return 'Hasta $date';
  }

  @override
  String explorer_chip_accounts(Object n) {
    return '$n cta.';
  }

  @override
  String explorer_chip_jars(Object n) {
    return '$n hucha';
  }

  @override
  String explorer_amount_range_both(Object max, Object min) {
    return '€$min - €$max';
  }

  @override
  String explorer_amount_range_min(Object min) {
    return '≥ €$min';
  }

  @override
  String explorer_amount_range_max(Object max) {
    return '≤ €$max';
  }

  @override
  String get category_type_both => 'Ambos';

  @override
  String get category_picker_title => 'Categoría';

  @override
  String get category_new_title => 'Nueva categoría';

  @override
  String get category_edit_title => 'Editar categoría';

  @override
  String get category_create_button => 'Crear categoría';

  @override
  String get category_save_changes => 'Guardar cambios';

  @override
  String get category_delete_dialog_title => 'Eliminar categoría';

  @override
  String get category_delete_dialog_body =>
      '¿Seguro que quieres eliminar esta categoría?';

  @override
  String get categories_list_title => 'Categorías';

  @override
  String get categories_section_expenses => 'Gastos';

  @override
  String get categories_section_incomes => 'Ingresos';

  @override
  String get categories_section_both => 'Ambos';

  @override
  String get categories_empty_title => 'No hay categorías';

  @override
  String get categories_empty_subtitle =>
      'Añade categorías para organizar tus gastos';

  @override
  String get categories_load_error => 'Error al cargar';

  @override
  String get category_default_food => 'Comida';

  @override
  String get category_default_transport => 'Transporte';

  @override
  String get category_default_housing => 'Vivienda';

  @override
  String get category_default_leisure => 'Ocio';

  @override
  String get category_default_health => 'Salud';

  @override
  String get category_default_education => 'Formación';

  @override
  String get category_default_shopping => 'Compras';

  @override
  String get category_default_salary => 'Nómina';

  @override
  String get category_default_otherIncome => 'Otros ingresos';

  @override
  String get category_default_transfer => 'Transferencia';

  @override
  String get dashboard_title => 'Inicio';

  @override
  String get dashboard_recent_movements => 'Movimientos recientes';

  @override
  String get dashboard_see_all => 'Ver todo';

  @override
  String get dashboard_empty_title => 'Aún no hay movimientos';

  @override
  String get dashboard_empty_subtitle =>
      'Empieza a registrar tus gastos\ne ingresos diarios';

  @override
  String get dashboard_empty_add_first => 'Añadir tu primer movimiento';

  @override
  String get balance_available_label => 'SALDO DISPONIBLE';

  @override
  String balance_variation_month(Object arrow, Object pct) {
    return '$arrow$pct% este mes';
  }

  @override
  String get balance_accounts_section => 'Cuentas';

  @override
  String get cash_flow_title => 'Flujo de Caja';

  @override
  String get cash_flow_income => 'Ganado este mes';

  @override
  String get cash_flow_expense => 'Gastado este mes';

  @override
  String get cash_flow_net => 'Neto';

  @override
  String get quick_access_title => 'Tus planes';

  @override
  String get quick_access_jars => 'Huchas';

  @override
  String quick_access_jars_metric(Object active, Object total) {
    return '$active activas · $total';
  }

  @override
  String get quick_access_debts => 'Deudas';

  @override
  String quick_access_debts_metric(Object active, Object remaining) {
    return '$active deudas · $remaining';
  }

  @override
  String get quick_access_budgets => 'Presupuestos';

  @override
  String quick_access_budgets_metric(Object over, Object total) {
    return '$over de $total excedidos';
  }

  @override
  String get quick_access_recurring => 'Recurrentes';

  @override
  String quick_access_recurring_metric(Object active) {
    return '$active activos';
  }

  @override
  String get planes_title => 'Planes';

  @override
  String get planes_tab_jars => 'Huchas';

  @override
  String get planes_tab_debts => 'Deudas';

  @override
  String get planes_tab_budgets => 'Presup.';

  @override
  String get planes_tab_recurring => 'Recurr.';

  @override
  String get finny_name => 'Finny';

  @override
  String get finny_insight_title => 'Finny dice';

  @override
  String get finny_insight_talk => 'Hablar con Finny';

  @override
  String get finny_locked_description =>
      'Asistente IA para analizar tus finanzas. Exclusivo de Dinerox Pro.\nRequiere tu propia API key de DeepSeek. Tus datos solo se envían cuando escribes un mensaje.';

  @override
  String get finny_locked_unlock => 'Desbloquear Pro';

  @override
  String get unreviewed_banner_single => 'Tienes 1 día sin revisar';

  @override
  String unreviewed_banner_plural(Object count) {
    return 'Tienes $count días sin revisar';
  }

  @override
  String unreviewed_banner_last(Object day, Object weekday) {
    return 'Último: $weekday $day';
  }

  @override
  String get unreviewed_banner_review => '¿Repasamos?';

  @override
  String get movements_list_title => 'Movimientos';

  @override
  String get movements_list_empty => 'Sin movimientos';

  @override
  String get movements_date_today => 'Hoy';

  @override
  String get movements_date_yesterday => 'Ayer';

  @override
  String get account_new_title => 'Nueva Cuenta';

  @override
  String get account_edit_title => 'Editar Cuenta';

  @override
  String get account_name_label => 'Nombre de la cuenta';

  @override
  String get account_name_hint => 'Ej: Trade Republic, Efectivo…';

  @override
  String get account_name_validation => 'Escribe un nombre';

  @override
  String get account_balance_label => 'Saldo actual';

  @override
  String get account_balance_hint => 'ej: 1500';

  @override
  String get account_choose_icon => 'Elige un icono';

  @override
  String get account_archive_button => 'Eliminar cuenta';

  @override
  String get account_archive_dialog_title => 'Eliminar cuenta';

  @override
  String get account_archive_dialog_body =>
      'Se eliminará la cuenta y TODOS sus movimientos y traspasos de forma permanente. Esta acción no se puede deshacer.';

  @override
  String get account_archived_chip => 'Eliminada';

  @override
  String get accounts_list_title => 'Mis Cuentas';

  @override
  String get accounts_list_empty_title => 'No hay cuentas';

  @override
  String get accounts_list_empty_subtitle =>
      'Crea tu primera cuenta para empezar';

  @override
  String get accounts_list_archived_header => 'Eliminadas';

  @override
  String get account_picker_title => 'Seleccionar cuenta';

  @override
  String get account_balance_current => 'Saldo actual en la app';

  @override
  String get account_reconcile_button => 'Cuadrar saldo';

  @override
  String get account_reconcile_dialog_title => 'Cuadrar saldo';

  @override
  String get account_reconcile_dialog_body =>
      'Introduce el saldo real de esta cuenta. Se creará un movimiento de cuadre automático para ajustar la diferencia.';

  @override
  String get account_reconcile_target_label => 'Saldo real (en tu banco)';

  @override
  String get account_reconcile_success => 'Saldo cuadrado correctamente';

  @override
  String get movement_type_adjustment => 'Cuadre';

  @override
  String get filter_type_adjustment => 'Cuadre';

  @override
  String get movement_adjustment_note => 'Ajuste de saldo';

  @override
  String get movement_adjustment_edit_disabled =>
      'Los movimientos de cuadre no se pueden editar. Si necesitas corregir el saldo, elimina este ajuste y realiza uno nuevo desde la pantalla de la cuenta.';

  @override
  String get jar_new_title => 'Nueva Hucha';

  @override
  String get jar_edit_title => 'Editar Hucha';

  @override
  String get jar_name_label => 'Nombre de la hucha';

  @override
  String get jar_name_hint => 'Ej: Viaje Japón, Fondo Emergencia…';

  @override
  String get jar_name_validation => 'Escribe un nombre';

  @override
  String get jar_choose_icon => 'Elige un icono';

  @override
  String get jar_goal_label => 'Objetivo de ahorro';

  @override
  String get jar_goal_date_label => 'Fecha objetivo';

  @override
  String jar_goal_date_past(Object date) {
    return 'Finalizaba el $date';
  }

  @override
  String get jar_goal_date_today => 'Finaliza hoy';

  @override
  String jar_goal_date_one(Object date) {
    return 'Queda 1 día ($date)';
  }

  @override
  String jar_goal_date_days(Object date, Object n) {
    return 'Quedan $n días ($date)';
  }

  @override
  String get jar_exclude_title => 'Excluir del Saldo Disponible';

  @override
  String get jar_exclude_subtitle =>
      'Si se activa, este dinero no aparecerá como disponible para gastar';

  @override
  String get jar_excluded_chip => 'Excluida del disponible';

  @override
  String get jar_delete_button => 'Eliminar hucha';

  @override
  String get jar_delete_dialog_title => 'Eliminar hucha';

  @override
  String get jar_delete_dialog_body =>
      '¿Estás seguro? Los movimientos asociados a esta hucha se conservarán pero quedarán sin hucha asignada.';

  @override
  String get jar_move_money_button => 'Mover dinero';

  @override
  String get jar_detail_movements => 'Movimientos';

  @override
  String get jar_detail_empty => 'No hay movimientos en esta hucha';

  @override
  String get jar_picker_title => 'Seleccionar hucha';

  @override
  String get jar_picker_none => 'Ninguna';

  @override
  String get jar_picker_empty => 'No hay huchas';

  @override
  String get jars_list_title => 'Huchas';

  @override
  String get jars_list_empty_title => 'Crea tu primera hucha';

  @override
  String get jars_list_empty_subtitle =>
      'Fondo de emergencia · Vacaciones · Casa';

  @override
  String get jars_list_total_savings => 'Ahorros Totales';

  @override
  String jars_list_percent_of_total(Object pct) {
    return '$pct% del total';
  }

  @override
  String jars_list_of_goal(Object amount) {
    return 'de $amount';
  }

  @override
  String get movemoney_title => 'Mover dinero';

  @override
  String get movemoney_from => 'De';

  @override
  String get movemoney_to => 'A';

  @override
  String get movemoney_note => 'Nota (opcional)';

  @override
  String get movemoney_save => 'Mover dinero';

  @override
  String get movemoney_no_accounts => 'No hay cuentas disponibles';

  @override
  String movemoney_insufficient(Object balance, Object name) {
    return 'Saldo insuficiente en \"$name\". Disponible: $balance';
  }

  @override
  String get movemoney_disponible => 'Disponible';

  @override
  String get movemoney_chip_jar => 'Hucha';

  @override
  String get budget_new_title => 'Nuevo Presupuesto';

  @override
  String get budget_edit_title => 'Editar Presupuesto';

  @override
  String get budget_create => 'Crear presupuesto';

  @override
  String get budget_save_changes => 'Guardar cambios';

  @override
  String get budget_category_label => 'Categoría';

  @override
  String get budget_monthly_limit => 'Límite mensual (€)';

  @override
  String get budget_required => 'Obligatorio';

  @override
  String get budget_select_category => 'Selecciona una categoría';

  @override
  String get budget_invalid_amount => 'Introduce un importe válido';

  @override
  String get budgets_list_title => 'Presupuestos';

  @override
  String get budget_overview_title => 'Presupuestos';

  @override
  String get budget_unknown_category => 'Categoría';

  @override
  String budget_overview_and_more(Object n) {
    return 'Y $n más...';
  }

  @override
  String get budget_empty_title => 'Sin presupuestos';

  @override
  String get budget_empty_subtitle =>
      'Establece límites mensuales\npara cada categoría';

  @override
  String get budget_delete_button => 'Eliminar';

  @override
  String get budget_delete_dialog_title => 'Eliminar presupuesto';

  @override
  String get budget_delete_dialog_body =>
      '¿Eliminar el presupuesto de esta categoría?';

  @override
  String budget_card_spent(Object amount) {
    return 'Gastado: $amount';
  }

  @override
  String budget_card_limit(Object amount) {
    return 'Límite: $amount';
  }

  @override
  String get debt_new_title => 'Nueva Deuda';

  @override
  String get debt_edit_title => 'Editar Deuda';

  @override
  String get debt_delete_button => 'Eliminar deuda';

  @override
  String get debt_delete_dialog_title => 'Eliminar deuda';

  @override
  String get debt_delete_dialog_body =>
      '¿Estás seguro? Los movimientos asociados a esta deuda se conservarán pero quedarán sin deuda asignada.';

  @override
  String get debt_delete_tooltip => 'Eliminar';

  @override
  String get debt_name_label => 'Nombre de la deuda';

  @override
  String get debt_name_hint => 'Ej: Préstamo coche, Hipoteca…';

  @override
  String get debt_name_validation => 'Escribe un nombre';

  @override
  String get debt_choose_icon => 'Elige un icono';

  @override
  String get debt_total_label => 'Cantidad que debes';

  @override
  String get debt_total_hint => 'Ej: 5000';

  @override
  String get debt_total_required => 'Indica la cantidad';

  @override
  String get debt_total_invalid => 'La deuda total no es válida';

  @override
  String get debt_monthly_label => 'Pago mensual';

  @override
  String get debt_monthly_hint => 'Ej: 200';

  @override
  String get debt_monthly_suffix => '€/mes';

  @override
  String get debt_payment_day_label => 'Día de pago';

  @override
  String debt_payment_day_option(Object n) {
    return 'Día $n de cada mes';
  }

  @override
  String get debt_save => 'Guardar';

  @override
  String get debt_empty_title => 'No tienes deudas';

  @override
  String get debt_empty_subtitle => 'Préstamo · Hipoteca · Coche · Tarjeta';

  @override
  String get debt_total_remaining => 'Deuda Pendiente Total';

  @override
  String debt_monthly_line(Object amount, Object day) {
    return '$amount/mes — día $day';
  }

  @override
  String get debt_status_paid => '¡Pagada!';

  @override
  String debt_remaining(Object amount) {
    return 'Quedan $amount';
  }

  @override
  String debt_of_total(Object amount) {
    return 'de $amount';
  }

  @override
  String get debt_progress_done => '100% completado';

  @override
  String debt_progress_paid(Object pct) {
    return '$pct% pagado';
  }

  @override
  String get recurring_new_title => 'Nuevo Recurrente';

  @override
  String get recurring_edit_title => 'Editar Recurrente';

  @override
  String get recurring_create => 'Crear recurrente';

  @override
  String get recurring_save_changes => 'Guardar cambios';

  @override
  String get recurring_amount_label => 'Importe (€)';

  @override
  String get recurring_type_label => 'Tipo';

  @override
  String get recurring_periodicity => 'Periodicidad';

  @override
  String get recurring_start_date => 'Fecha de inicio';

  @override
  String get recurring_start_date_weekly =>
      'Fecha de inicio (día de la semana)';

  @override
  String get recurring_start_date_monthly => 'Fecha de inicio (día del mes)';

  @override
  String get recurring_select_category => 'Seleccionar Categoría';

  @override
  String get recurring_account_placeholder => 'Cuenta';

  @override
  String get recurring_dest_label => 'Destino:';

  @override
  String get recurring_dest_account => 'Cuenta';

  @override
  String get recurring_dest_jar => 'Hucha';

  @override
  String get recurring_select_jar => 'Seleccionar hucha';

  @override
  String get recurring_dest_account_placeholder => 'Cuenta destino';

  @override
  String get recurring_jar_optional => 'Hucha (opcional)';

  @override
  String get recurring_note_optional => 'Nota (opcional)';

  @override
  String get recurring_delete_button => 'Eliminar recurrente';

  @override
  String get recurring_delete_dialog_title => 'Eliminar recurrente';

  @override
  String get recurring_delete_dialog_body =>
      '¿Eliminar este movimiento recurrente?';

  @override
  String get recurring_complete_fields => 'Completa todos los campos';

  @override
  String get recurring_empty_title => 'Sin recurrentes';

  @override
  String get recurring_empty_subtitle =>
      'Crea movimientos que se\nautogeneren cada mes';

  @override
  String get recurring_status_inactive => 'Inactivo';

  @override
  String get recurring_fallback_income => 'Ingreso';

  @override
  String get recurring_fallback_expense => 'Gasto';

  @override
  String get stats_title => 'Estadísticas';

  @override
  String get stats_subtitle =>
      'Rastrea tu crecimiento financiero y hábitos de gasto.';

  @override
  String get stats_period_weekly => 'Semanal';

  @override
  String get stats_period_monthly => 'Mensual';

  @override
  String get stats_period_yearly => 'Anual';

  @override
  String get stats_net_worth => 'Valor Neto';

  @override
  String get stats_no_balance => 'Sin datos de saldo';

  @override
  String get stats_spending_by_category => 'Gasto por Categoría';

  @override
  String get stats_no_spending => 'Sin gastos en este periodo';

  @override
  String get stats_doughnut_center => 'Gasto';

  @override
  String get stats_load_error => 'Error al cargar';

  @override
  String get stats_insight_label => 'Perspectiva';

  @override
  String stats_insight_high(Object name, Object pct) {
    return '$name representa el $pct% de tus gastos. Considera revisar esta categoría.';
  }

  @override
  String stats_insight_moderate(Object name, Object pct) {
    return '$name es tu mayor gasto ($pct%). ¿Puedes reducirlo?';
  }

  @override
  String stats_insight_low(Object name, Object pct) {
    return 'Tus gastos están bien distribuidos. $name es la categoría principal con un $pct%.';
  }

  @override
  String get profile_title => 'Perfil';

  @override
  String get profile_dineroxPro => 'Dinerox Pro';

  @override
  String get profile_unlockPro => 'Desbloquear Pro';

  @override
  String get profile_unlockPro_subtitle =>
      'Cuentas y huchas ilimitadas, estadísticas, Finny…';

  @override
  String get profile_restorePurchase => 'Restaurar compra';

  @override
  String get profile_restorePurchase_subtitle =>
      'Recupera tu estado Pro si cambiaste de dispositivo';

  @override
  String get profile_finances => 'Finanzas';

  @override
  String get profile_myAccounts => 'Mis Cuentas';

  @override
  String get profile_myAccounts_subtitle => 'Gestiona dónde está tu dinero';

  @override
  String get profile_categories => 'Categorías';

  @override
  String get profile_categories_subtitle => 'Organiza tus gastos e ingresos';

  @override
  String get profile_assistant => 'Asistente';

  @override
  String get profile_finnyAdvisor => 'Asesor IA Finny';

  @override
  String get profile_finnyAdvisor_pro => 'Configura tu API key de DeepSeek';

  @override
  String get profile_finnyAdvisor_free => 'Exclusivo de Dinerox Pro';

  @override
  String get profile_settings => 'Ajustes';

  @override
  String get profile_features => 'Funcionalidades';

  @override
  String get profile_features_subtitle =>
      'Activa o desactiva secciones de la app';

  @override
  String get profile_appearance => 'Apariencia';

  @override
  String get profile_appearance_subtitle => 'Tema, idioma y moneda';

  @override
  String get profile_notifications => 'Notificaciones';

  @override
  String get profile_notifications_subtitle =>
      'Revisión nocturna y recordatorios';

  @override
  String get profile_data => 'Datos';

  @override
  String get profile_exportBackup => 'Exportar backup';

  @override
  String get profile_exportBackup_pro =>
      'Elige dónde guardar una copia de tus datos';

  @override
  String get profile_exportBackup_free => 'Exclusivo de Dinerox Pro';

  @override
  String get profile_importBackup => 'Importar backup';

  @override
  String get profile_importBackup_subtitle =>
      'Restaura tus datos desde un archivo .db';

  @override
  String get profile_info => 'Info';

  @override
  String get profile_aboutDinerox => 'Acerca de Dinerox';

  @override
  String get profile_aboutDinerox_subtitle => 'Versión, créditos y privacidad';

  @override
  String get profile_academy => 'Academia Dinerox';

  @override
  String get profile_academy_subtitle =>
      'Aprende finanzas personales, mitos y podcasts';

  @override
  String get profile_importDialog_title => 'Importar backup';

  @override
  String get profile_importDialog_body =>
      'Esto reemplazará todos tus datos actuales. Se guardará una copia de seguridad automática antes de importar.';

  @override
  String get appearance_title => 'Apariencia';

  @override
  String get appearance_theme => 'Tema';

  @override
  String get appearance_theme_light => 'Claro';

  @override
  String get appearance_theme_dark => 'Oscuro';

  @override
  String get appearance_theme_system => 'Sistema';

  @override
  String get appearance_language => 'Idioma';

  @override
  String get appearance_language_spanish => 'Español';

  @override
  String get appearance_language_english => 'English';

  @override
  String get appearance_currency => 'Moneda';

  @override
  String get notifications_title => 'Notificaciones';

  @override
  String get notifications_nightReview => 'Revisión nocturna';

  @override
  String get notifications_nightReview_enabled => 'Revisión nocturna activada';

  @override
  String get notifications_nightReview_enabledSubtitle =>
      'Cada noche te recordaremos repasar el día';

  @override
  String get notifications_nightReview_disabled => 'Desactivada';

  @override
  String get notifications_time => 'Hora';

  @override
  String get notifications_time_subtitle => 'Momento del recordatorio diario';

  @override
  String get notifications_howItWorks => 'Cómo funciona';

  @override
  String notifications_info_notification(Object time) {
    return 'A las $time recibirás una notificación';
  }

  @override
  String get notifications_info_tap =>
      'Toca la notificación para abrir la revisión';

  @override
  String get notifications_info_review =>
      'Revisa, edita o añade los movimientos del día';

  @override
  String get notifications_info_close =>
      'Cierra el día para confirmar que todo está correcto';

  @override
  String get notifications_permission_required =>
      'Se requiere permiso de notificación para activar los recordatorios diarios.';

  @override
  String get notifications_schedule_error =>
      'Error al programar el recordatorio.';

  @override
  String get notifications_reschedule_error =>
      'Error al reprogramar el recordatorio.';

  @override
  String get about_title => 'Acerca de';

  @override
  String get about_appName => 'Dinerox';

  @override
  String get about_version => 'v1.2.5';

  @override
  String get about_tagline =>
      'Gestor de finanzas personales manual.\nSin bancos, con conciencia.';

  @override
  String get about_privacy_title => 'Privacidad';

  @override
  String get about_privacy_body =>
      'Todos tus datos se guardan exclusivamente en tu dispositivo. No hay servidores. No hay terceros. Tú tienes el control total.';

  @override
  String get about_philosophy_title => 'Filosofía';

  @override
  String get about_philosophy_body =>
      'Dinerox es un espejo manual de tu realidad financiera. Tú metes los datos, la app los organiza. La entrada manual genera consciencia financiera.';

  @override
  String get about_tech_title => 'Tecnología';

  @override
  String get about_tech_body =>
      'Hecho con Flutter · SQLite (drift) · Material Design 3 · DeepSeek';

  @override
  String get featureToggles_title => 'Funcionalidades';

  @override
  String get featureToggles_dashboard => 'Pantalla de Inicio';

  @override
  String get featureToggles_dashboardPlanes => 'Atajos de Planes';

  @override
  String get featureToggles_dashboardPlanesDesc =>
      'Fila de tarjetas rápidas de Huchas, Deudas, etc.';

  @override
  String get featureToggles_cashFlow => 'Flujo de Caja';

  @override
  String get featureToggles_cashFlowDesc =>
      'Resumen mensual de ingresos y gastos';

  @override
  String get featureToggles_budget => 'Presupuesto general';

  @override
  String get featureToggles_budgetDesc =>
      'Barra de progreso del presupuesto mensual';

  @override
  String get featureToggles_finnyInsight => 'Insight de Finny';

  @override
  String get featureToggles_finnyInsightDesc =>
      'Tarjeta con análisis del asistente IA';

  @override
  String get featureToggles_plans => 'Pestaña Planes';

  @override
  String get featureToggles_jars => 'Huchas';

  @override
  String get featureToggles_jarsDesc => 'Objetivos de ahorro';

  @override
  String get featureToggles_debts => 'Deudas';

  @override
  String get featureToggles_debtsDesc => 'Seguimiento de deudas y pagos';

  @override
  String get featureToggles_budgets => 'Presupuestos';

  @override
  String get featureToggles_budgetsDesc => 'Límites de gasto por categoría';

  @override
  String get featureToggles_recurring => 'Recurrentes';

  @override
  String get featureToggles_recurringDesc => 'Movimientos que se repiten';

  @override
  String get featureToggles_footer =>
      'Desactivar una funcionalidad solo la oculta de la interfaz. Tus datos se conservan intactos.';

  @override
  String get apiKey_title => 'Asesor IA Finny';

  @override
  String get apiKey_finnyName => 'Finny';

  @override
  String get apiKey_status_configured => '✓ Configurado';

  @override
  String get apiKey_status_notConfigured => '⚠ No configurado';

  @override
  String get apiKey_label => 'API Key de DeepSeek';

  @override
  String get apiKey_hint => 'sk-...';

  @override
  String get apiKey_info =>
      'Finny usará DeepSeek como motor de IA. Necesitas tu propia API key de DeepSeek para usarlo.\n\nSin una API key configurada, Finny no funciona y ningún dato se envía a DeepSeek.\n\nPuedes obtener tu API key en: platform.deepseek.com';

  @override
  String get apiKey_saveButton => 'Guardar API key';

  @override
  String get apiKey_deleteButton => 'Eliminar API key';

  @override
  String get apiKey_privacyNote =>
      'Finny usa DeepSeek como motor de IA. Tus datos financieros se envían a DeepSeek solo cuando escribes un mensaje. Sin API key ni mensajes tuyos, no se transmite nada.';

  @override
  String get apiKey_saved => 'API key guardada';

  @override
  String get onboarding_appName => 'Dinerox';

  @override
  String get onboarding_welcomeTagline =>
      'Toma el control de tu dinero.\nSin conectar bancos. Sin complicaciones.';

  @override
  String get onboarding_start => 'Empezar';

  @override
  String get onboarding_accountQuestion => '¿Dónde tienes tu dinero ahora?';

  @override
  String get onboarding_accountSubtitle =>
      'Crea tu primera cuenta para empezar.';

  @override
  String get onboarding_accountNameLabel => 'Nombre de la cuenta';

  @override
  String get onboarding_accountNameHint => 'Ej: Trade Republic, Efectivo…';

  @override
  String get onboarding_accountNameValidation =>
      'Escribe un nombre para la cuenta';

  @override
  String get onboarding_accountIconLabel => 'Elige un icono';

  @override
  String get onboarding_accountBalanceLabel => 'Saldo actual';

  @override
  String get onboarding_accountBalanceHint => 'ej: 1500,00';

  @override
  String get onboarding_accountBalanceValidation => 'Importe no válido';

  @override
  String get onboarding_continue => 'Continuar';

  @override
  String get onboarding_readyTitle => 'Todo listo';

  @override
  String onboarding_readySubtitle(Object time) {
    return 'Cada noche a las $time te recordaremos repasar el día.';
  }

  @override
  String get onboarding_startUsing => 'Empezar a usar Dinerox';

  @override
  String get nightReview_title_today => 'Revisión del día';

  @override
  String get nightReview_title_pending => 'Revisión pendiente';

  @override
  String get nightReview_spent => 'Gastado';

  @override
  String get nightReview_income => 'Ingresado';

  @override
  String get nightReview_closingBalance => 'Saldo al cerrar el día';

  @override
  String get nightReview_addMovement_empty => 'Añadir movimiento';

  @override
  String get nightReview_addMovement_missing => 'Añadir movimiento que falta';

  @override
  String get nightReview_closeDay_empty => 'Día tranquilo, cerrar';

  @override
  String get nightReview_closeDay => 'Cerrar el día';

  @override
  String get nightReview_empty_noMovements =>
      'Hoy no has registrado movimientos.';

  @override
  String get nightReview_empty_forgotten =>
      '¿Te has olvidado de algo, o ha sido un día tranquilo?';

  @override
  String nightReview_movementsCount(Object count) {
    return 'Hoy has registrado $count movimientos';
  }

  @override
  String get nightReview_chip_reviewed => '✓ Revisado';

  @override
  String get nightReview_chip_correct => '✓ Correcto';

  @override
  String get nightReview_chip_edit => '✏️ Editar';

  @override
  String get nightReview_chip_delete => '🗑️ Borrar';

  @override
  String get nightReview_finnySays => 'Finny dice';

  @override
  String get nightReview_deleteDialog_title => 'Eliminar movimiento';

  @override
  String get nightReview_deleteDialog_body =>
      '¿Seguro que quieres eliminar este movimiento?';

  @override
  String get chat_title => 'Finny';

  @override
  String get chat_sessionsTooltip => 'Conversaciones';

  @override
  String get chat_emptyState_subtitle =>
      'Pregúntame sobre tus gastos, huchas o cualquier cosa sobre tus finanzas.';

  @override
  String get chat_suggestion_monthly => '¿Cómo voy este mes?';

  @override
  String get chat_suggestion_topSpending => '¿En qué gasto más?';

  @override
  String get chat_suggestion_jars => '¿Cómo van mis huchas?';

  @override
  String get chat_suggestion_advice => 'Dame un consejo';

  @override
  String get chat_error_noResponse => '[Error: No se pudo obtener respuesta.]';

  @override
  String get chat_error_connection =>
      '[Error: No se pudo conectar con DeepSeek.]';

  @override
  String get chat_error_loading => 'Error al cargar mensajes';

  @override
  String get chat_input_hint => 'Pregúntale a Finny...';

  @override
  String get chat_input_thinking => 'Finny está pensando...';

  @override
  String get chat_send_tooltip => 'Enviar';

  @override
  String get chat_openChat_tooltip => 'Abrir chat';

  @override
  String get sessionDrawer_title => 'Finny';

  @override
  String get sessionDrawer_subtitle => 'Asesor IA';

  @override
  String get sessionDrawer_newSession => 'Nueva conversación';

  @override
  String get sessionDrawer_empty => 'No hay conversaciones';

  @override
  String get sessionDrawer_footer => 'Tus datos se procesan con DeepSeek';

  @override
  String get sessionDrawer_deleteDialog_title => 'Eliminar conversación';

  @override
  String sessionDrawer_deleteDialog_body(Object title) {
    return '¿Seguro que quieres eliminar \"$title\"?';
  }

  @override
  String get sessionDrawer_defaultTitle => 'Nueva conversación';

  @override
  String get finnyOnboarding_title => 'Conociendo a Finny';

  @override
  String get finnyOnboarding_intro =>
      '¡Hola! Soy Finny 🐬\n\nAntes de empezar a ayudarte con tus finanzas, me gustaría conocerte un poco mejor.';

  @override
  String get finnyOnboarding_nameQuestion => '¿Cómo te llamas?';

  @override
  String get finnyOnboarding_nameHint => 'Tu nombre';

  @override
  String get finnyOnboarding_occupationQuestion => '¿A qué te dedicas?';

  @override
  String get finnyOnboarding_occupationHint =>
      'Ej: Ingeniero, estudiante, autónomo...';

  @override
  String get finnyOnboarding_incomeQuestion =>
      '¿Cuál es tu ingreso mensual aproximado?\n\nPuedes dejarlo en blanco si prefieres no decirlo.';

  @override
  String get finnyOnboarding_incomeHint => 'Ej: 2500';

  @override
  String get finnyOnboarding_incomeSuffix => '€';

  @override
  String get finnyOnboarding_personalityQuestion =>
      '¿Cómo quieres que sea mi personalidad?';

  @override
  String get finnyOnboarding_personalityDirect => 'Directo';

  @override
  String get finnyOnboarding_personalityDirectDesc =>
      'Voy al grano, sin rodeos.';

  @override
  String get finnyOnboarding_personalityWarm => 'Cálido';

  @override
  String get finnyOnboarding_personalityWarmDesc =>
      'Cercano, alentador y positivo.';

  @override
  String get finnyOnboarding_personalityAnalytical => 'Analítico';

  @override
  String get finnyOnboarding_personalityAnalyticalDesc =>
      'Detallado, con datos y cifras.';

  @override
  String get finnyOnboarding_personalityMotivational => 'Motivador';

  @override
  String get finnyOnboarding_personalityMotivationalDesc =>
      'Enérgico, te empujo a mejorar.';

  @override
  String get finnyOnboarding_goalQuestion =>
      '¿Tienes algún objetivo financiero?\n\nEj: ahorrar para un viaje, comprar una casa, jubilarte pronto...';

  @override
  String get finnyOnboarding_goalHint => 'Tu objetivo (opcional)';

  @override
  String get finnyOnboarding_concernQuestion =>
      '¿Hay algo que te preocupe de tus finanzas?\n\nAsí podré prestar especial atención a ello.';

  @override
  String get finnyOnboarding_concernHint => 'Tu preocupación (opcional)';

  @override
  String get finnyOnboarding_done =>
      '¡Perfecto! Ya te conozco mucho mejor.\n\nA partir de ahora, voy a personalizar mis respuestas para ti. ¿Empezamos?';

  @override
  String get finnyOnboarding_letsGo => 'Empezar';

  @override
  String get finnyOnboarding_next => 'Siguiente';

  @override
  String get upgrade_title => 'Dinerox Pro';

  @override
  String get upgrade_tagline => 'Paga una vez. Usa para siempre.';

  @override
  String get upgrade_price => '9,99 €';

  @override
  String get upgrade_oneTime => 'Pago único';

  @override
  String get upgrade_noSubscriptions => 'Sin suscripciones';

  @override
  String get upgrade_proFeatures => 'Lo que obtienes con Pro';

  @override
  String get upgrade_feature_accounts => 'Cuentas bancarias ilimitadas';

  @override
  String get upgrade_feature_accountsDesc => 'Gratis: solo 1';

  @override
  String get upgrade_feature_jars => 'Huchas ilimitadas';

  @override
  String get upgrade_feature_jarsDesc => 'Gratis: hasta 3';

  @override
  String get upgrade_feature_categories =>
      'Categorías personalizadas ilimitadas';

  @override
  String get upgrade_feature_categoriesDesc => 'Gratis: 10 por defecto';

  @override
  String get upgrade_feature_stats => 'Estadísticas avanzadas';

  @override
  String get upgrade_feature_statsDesc => 'Net worth, gastos por categoría';

  @override
  String get upgrade_feature_budgets => 'Presupuestos mensuales';

  @override
  String get upgrade_feature_budgetsDesc => 'Controla tus gastos por categoría';

  @override
  String get upgrade_feature_recurring => 'Movimientos recurrentes';

  @override
  String get upgrade_feature_recurringDesc =>
      'Automatiza ingresos y gastos fijos';

  @override
  String get upgrade_feature_finny => 'Asistente IA Finny';

  @override
  String get upgrade_feature_finnyDesc =>
      'Requiere API key propia de DeepSeek. Tus datos nunca se envían sin tu acción.';

  @override
  String get upgrade_feature_finnyApiNote =>
      '💡 Finny necesita una API key de DeepSeek (platform.deepseek.com). Sin ella, Finny no funciona. Tus datos solo se envían a DeepSeek cuando escribes un mensaje.';

  @override
  String get upgrade_feature_csv => 'Exportación CSV';

  @override
  String get upgrade_feature_csvDesc => 'Lleva tus datos donde quieras';

  @override
  String get upgrade_feature_podcasts => 'Podcasts Exclusivos';

  @override
  String get upgrade_feature_podcastsDesc =>
      'Escucha audio-artículos sobre inversión, inflación y mentalidad financiera';

  @override
  String get upgrade_feature_tools => 'Simuladores Avanzados';

  @override
  String get upgrade_feature_toolsDesc =>
      'Interés compuesto, Inflación y simulador de ahorro extra';

  @override
  String get upgrade_alwaysFree => 'Lo que siempre tendrás';

  @override
  String get upgrade_free_private => '100% privado';

  @override
  String get upgrade_free_privateDesc =>
      'Tus datos nunca salen del dispositivo';

  @override
  String get upgrade_free_noAds => 'Sin anuncios';

  @override
  String get upgrade_free_noAdsDesc => 'Ni en la versión gratuita';

  @override
  String get upgrade_free_nightReview => 'Revisión nocturna completa';

  @override
  String get upgrade_free_nightReviewDesc => 'En ambas versiones';

  @override
  String get upgrade_buyButton => 'Desbloquear Pro por 9,99 €';

  @override
  String get upgrade_processing => 'Procesando...';

  @override
  String get upgrade_restore => 'Restaurar compra';

  @override
  String get upgrade_dialog_exclusive =>
      'Esta funcionalidad es exclusiva de Dinerox Pro.';

  @override
  String get upgrade_dialog_priceNote => 'Pago único de 9,99 €. Para siempre.';

  @override
  String get upgrade_dialog_unlock => 'Desbloquear Pro';

  @override
  String get numpad_clear => 'C';

  @override
  String get numpad_backspace => '⌫';

  @override
  String get movement_deleted_snackbar => 'Movimiento eliminado';

  @override
  String get movement_duplicated_snackbar => 'Movimiento duplicado';

  @override
  String movement_duplicate_error(Object error) {
    return 'Error al duplicar: $error';
  }

  @override
  String get common_undo => 'Deshacer';

  @override
  String get movement_action_duplicate => 'Duplicar';

  @override
  String get movement_action_delete => 'Eliminar';

  @override
  String get onboarding_accountNameHelper =>
      'No pongas tu nombre personal. Pon dónde está el dinero (ej: Banco, Efectivo, Tarjeta)';

  @override
  String get onboarding_proWelcomeTitle => '¡Tu cuenta gratuita está lista!';

  @override
  String get onboarding_proWelcomeSubtitle =>
      'Dinerox es gratis para siempre. Puedes gestionar tu dinero de forma manual y básica de manera ilimitada. Si lo deseas, puedes ampliar a la versión Pro con un pago único para herramientas avanzadas.';

  @override
  String get onboarding_proFreeButton => 'Comenzar con la versión gratuita';

  @override
  String get onboarding_proBuyButton => 'Mejorar a Dinerox Pro';

  @override
  String get tutorial_step1_title => '¡Bienvenido a Dinerox!';

  @override
  String get tutorial_step1_desc =>
      'Este breve recorrido te enseñará a dominar tus finanzas de forma manual y sin complicaciones. ¡Vamos allá!';

  @override
  String get tutorial_step2_title => 'Inicio y Disponible';

  @override
  String get tutorial_step2_desc =>
      'Aquí verás tu dinero disponible y el flujo de caja del mes. \'Disponible\' es tu saldo total menos lo reservado para metas en tus Huchas.';

  @override
  String get tutorial_step3_title => 'Planes y Metas';

  @override
  String get tutorial_step3_desc =>
      'En esta sección puedes gestionar tus Huchas (para ahorrar con objetivos), tus Deudas (lo que debes o te deben) y Presupuestos.';

  @override
  String get tutorial_step4_title => 'Registrar un Movimiento';

  @override
  String get tutorial_step4_desc =>
      'Usa este botón para registrar gastos, ingresos o transferencias en 3 segundos. ¡Mantenerlo al día es la clave!';

  @override
  String get tutorial_step5_title => 'Estadísticas y Buscador';

  @override
  String get tutorial_step5_desc =>
      'Analiza en qué gastas con gráficos interactivos y busca transacciones antiguas con filtros avanzados (exclusivo Pro).';

  @override
  String get tutorial_step6_title => 'Ajustes y Personalización';

  @override
  String get tutorial_step6_desc =>
      'Desde tu Perfil gestiona tus Cuentas, Categorías y Backups. Configura la Revisión Nocturna para no olvidar ningún gasto y usa las Funcionalidades para activar/desactivar secciones de la app.';

  @override
  String get tutorial_step7_title => 'Finny, tu Asesor IA';

  @override
  String get tutorial_step7_desc =>
      'Finny está listo para responder tus preguntas y darte consejos personalizados (exclusivo Pro). Puedes configurar tu API key de DeepSeek aquí o hablarle desde el chat.';

  @override
  String get tutorial_next => 'Siguiente';

  @override
  String get tutorial_skip => 'Saltar tutorial';

  @override
  String get tutorial_finish => '¡Empezar!';

  @override
  String get onboarding_restore_title => '¿Tienes una copia de seguridad?';

  @override
  String get onboarding_restore_subtitle =>
      'Si ya has usado Dinerox y tienes una copia de seguridad (.db), puedes restaurarla aquí para recuperar todos tus datos.';

  @override
  String get onboarding_restore_button => 'Restaurar copia de seguridad';

  @override
  String get onboarding_restore_skip => 'Empezar de cero';

  @override
  String get onboarding_restore_success => 'Backup restaurado correctamente';

  @override
  String get onboarding_t1_title =>
      '¿Sabes exactamente en qué gastas tu dinero cada mes?';

  @override
  String get onboarding_t1_p1 => 'La mayoría de la gente no lo sabe.';

  @override
  String get onboarding_t1_p2 =>
      'Y eso les cuesta cientos de euros al año sin darse cuenta.';

  @override
  String get onboarding_t1_p3 => 'Dinerox te ayuda a cambiar eso.';

  @override
  String get onboarding_t1_button => 'Descubre cómo →';

  @override
  String get onboarding_t2_title => '¿Por qué no conectamos tu banco?';

  @override
  String get onboarding_t2_bullet_intro =>
      'Cuando metes cada gasto a mano, algo cambia en tu mente:';

  @override
  String get onboarding_t2_bullet1 =>
      'Te haces consciente de cada euro que gastas.';

  @override
  String get onboarding_t2_bullet2 =>
      'Piensas dos veces antes de gastar por impulso.';

  @override
  String get onboarding_t2_bullet3 => 'Sabes exactamente dónde va tu dinero.';

  @override
  String get onboarding_t2_bullet_outro =>
      'Otras aplicaciones premium de finanzas funcionan exactamente así. Y funciona.';

  @override
  String get onboarding_t3_title => 'Tu dinero tiene dos caras';

  @override
  String get onboarding_t3_where_title => 'DÓNDE ESTÁ (Cuentas)';

  @override
  String get onboarding_t3_where_desc =>
      'Es la ubicación física de tu dinero: tu banco, tu cartera o efectivo.';

  @override
  String get onboarding_t3_why_title => 'PARA QUÉ ES (Huchas)';

  @override
  String get onboarding_t3_why_desc =>
      'Es el propósito de ese dinero: vacaciones, fondo de emergencia o disponible.';

  @override
  String get onboarding_t3_outro =>
      'Los totales de Cuentas y Huchas SIEMPRE coinciden. Mismo dinero, dos puntos de vista.';

  @override
  String get onboarding_t4_title => 'Veamos cómo funciona';

  @override
  String get onboarding_t4_desc =>
      'Imagina que tienes 1.500 € en tu cuenta y compras un café. Toca el botón para registrarlo:';

  @override
  String get onboarding_t4_btn_register => 'Registrar un café de 2,00 €';

  @override
  String get onboarding_t4_success =>
      '¡Así de fácil! Tu saldo disponible baja a 1.498,00 € y se crea el gasto al instante.';

  @override
  String get onboarding_t5_intro_finny =>
      '¡Hola! Soy Finny, tu asesor. ¿Dónde tienes tu dinero principal? Puede ser tu banco principal, una tarjeta o efectivo.';

  @override
  String get onboarding_t5_balance_tip =>
      '💡 No tiene que ser exacto al céntimo. Podrás ajustarlo más tarde en cualquier momento.';

  @override
  String get onboarding_t5_btn_create => 'Crear cuenta y continuar →';

  @override
  String get onboarding_t6_title => 'El secreto de Dinerox: El ritual';

  @override
  String get onboarding_t6_desc =>
      'Cada noche a las 21:00, te enviaré una notificación breve para repasar el día.';

  @override
  String get onboarding_t6_p1 =>
      'Te llevará menos de 30 segundos verificar tus gastos.';

  @override
  String get onboarding_t6_p2 =>
      'Este ritual diario es lo que realmente crea el hábito y cambia tu salud financiera.';

  @override
  String get onboarding_t6_notif_title => 'Revisión nocturna 🌙';

  @override
  String get onboarding_t6_notif_body =>
      'Buenas noches. ¿Repasamos el día de hoy?';

  @override
  String get onboarding_t7_title => 'Y eso es solo el principio...';

  @override
  String get onboarding_t7_jars_title => '🏦 Huchas mentales';

  @override
  String get onboarding_t7_jars_desc =>
      'Reserva dinero para tus metas sin moverlo de tu banco.';

  @override
  String get onboarding_t7_stats_title => '📊 Estadísticas (PRO)';

  @override
  String get onboarding_t7_stats_desc =>
      'Gráficos detallados de evolución y reparto por categoría.';

  @override
  String get onboarding_t7_budgets_title => '💰 Presupuestos (PRO)';

  @override
  String get onboarding_t7_budgets_desc =>
      'Establece límites de gasto mensuales por categoría.';

  @override
  String get onboarding_t7_finny_title => '🤖 Asesor IA Finny (PRO)';

  @override
  String get onboarding_t7_finny_desc =>
      'Tu propio coach financiero disponible 24/7.';

  @override
  String get onboarding_t7_recurring_title => '🔄 Recurrentes y Deudas (PRO)';

  @override
  String get onboarding_t7_recurring_desc =>
      'Automatiza nóminas, facturas y controla préstamos.';

  @override
  String get onboarding_t8_restore_purchase =>
      '¿Ya compraste la versión Pro? Restaurar compra';

  @override
  String get onboarding_t8_skip_btn => 'Continuar gratis';

  @override
  String get onboarding_t9_title => '¡Ya estás listo!';

  @override
  String get onboarding_t9_subtitle => 'Tus primeros pasos para triunfar:';

  @override
  String get onboarding_t9_step1 => '1️⃣ Registra los gastos que hagas hoy.';

  @override
  String get onboarding_t9_step2 =>
      '2️⃣ Esta noche, abre la notificación y revisa el día.';

  @override
  String get onboarding_t9_step3 =>
      '3️⃣ En unos días, crea tu primera Hucha para una meta.';

  @override
  String get onboarding_t9_tip =>
      '💡 Los primeros 7 días son clave. Si mantienes el registro una semana, habrás creado el hábito para siempre.';

  @override
  String get onboarding_t9_finish => 'Empezar a usar Dinerox →';

  @override
  String get tutorial_spotlight_step0_title => '¡Bienvenido a Dinerox!';

  @override
  String get tutorial_spotlight_step0_desc =>
      'Tu cuenta está lista. Te enseño cómo funciona la aplicación en 30 segundos.';

  @override
  String get tutorial_spotlight_step1_title => 'Saldo disponible';

  @override
  String get tutorial_spotlight_step1_desc =>
      'Este es tu saldo disponible real. Se actualiza automáticamente con cada ingreso o gasto.';

  @override
  String get tutorial_spotlight_step2_title => 'Tus planes';

  @override
  String get tutorial_spotlight_step2_desc =>
      'Aquí se gestionan tus Huchas (metas de ahorro), tus Deudas y Presupuestos.';

  @override
  String get tutorial_spotlight_step3_title => 'Registrar movimientos';

  @override
  String get tutorial_spotlight_step3_desc =>
      'Toca el botón \'+\' para registrar un gasto, ingreso o traspaso en pocos segundos.';

  @override
  String get tutorial_spotlight_step4_title => 'Tu perfil y ajustes';

  @override
  String get tutorial_spotlight_step4_desc =>
      'Configura tus categorías, activa/desactiva funciones, exporta copias o configura a Finny.';

  @override
  String get coach_mark_jars_title => 'Crea tu primera Hucha';

  @override
  String get coach_mark_jars_desc =>
      'Toca aquí para definir una meta (ej. \'Fondo de emergencia\', \'Vacaciones\').';

  @override
  String get coach_mark_night_review_title => 'Tu primera revisión nocturna';

  @override
  String get coach_mark_night_review_desc =>
      'Revisa los gastos del día, corrígelos si hace falta y cierra el día para mantener tu historial al día.';

  @override
  String get coach_mark_stats_title => 'Estadísticas avanzadas';

  @override
  String get coach_mark_stats_desc =>
      'Aquí puedes ver la evolución de tu patrimonio neto y el reparto de tus gastos por categorías.';

  @override
  String get coach_mark_button_understood => 'Entendido';

  @override
  String get profile_financialProfile => 'Perfil Financiero';

  @override
  String get profile_financialProfile_subtitle =>
      'Configura tu salario y horas para las equivalencias';

  @override
  String get profile_financialProfile_dialogTitle => 'Perfil Financiero';

  @override
  String get profile_financialProfile_salaryLabel => 'Salario Neto Mensual (€)';

  @override
  String get profile_financialProfile_hoursLabel =>
      'Horas Laborales Mensuales (h)';

  @override
  String get profile_financialProfile_salaryHint => 'ej: 1800';

  @override
  String get profile_financialProfile_hoursHint => 'ej: 160';

  @override
  String get profile_financialProfile_invalidSalary =>
      'Introduce un salario válido';

  @override
  String get profile_financialProfile_invalidHours =>
      'Introduce un número de horas entre 1 y 730';

  @override
  String get planes_tab_tools => 'Herramientas';

  @override
  String get tools_title => 'Simuladores Financieros';

  @override
  String get tools_subtitle =>
      'Calculadoras interactivas para entender tu dinero y planificar tu futuro.';

  @override
  String get tools_compound_title => 'Interés Compuesto';

  @override
  String get tools_compound_desc => 'El efecto de invertir a largo plazo.';

  @override
  String get tools_latte_title => 'Efecto Latte';

  @override
  String get tools_latte_desc => 'El coste real de los gastos hormiga.';

  @override
  String get tools_emergency_title => 'Fondo de Emergencia';

  @override
  String get tools_emergency_desc => 'Calcula tu colchón de seguridad.';

  @override
  String get tools_debts_title => 'Amortización de Deudas';

  @override
  String get tools_debts_desc => 'Bola de nieve vs Avalancha.';

  @override
  String get tools_inflation_title => 'Inflación Acumulada';

  @override
  String get tools_inflation_desc => 'Pérdida del valor de tu ahorro.';

  @override
  String get tools_installments_title => 'Compras a Plazos';

  @override
  String get tools_installments_desc => 'Sobrecoste real de financiar.';

  @override
  String get tools_whatif_title => 'Simulador de ahorro extra';

  @override
  String get tools_whatif_desc => 'Proyecta cambios en tus finanzas.';

  @override
  String get featureToggles_tips => 'Consejos diarios';

  @override
  String get featureToggles_tipsDesc =>
      'Tarjeta de tips financieros en la pantalla de inicio';

  @override
  String get featureToggles_tools => 'Herramientas y simuladores';

  @override
  String get featureToggles_toolsDesc =>
      'Calculadoras de interés, deudas y más en Planes';

  @override
  String get planes_empty_state =>
      'Activa alguna funcionalidad\nen Ajustes > Funcionalidades';

  @override
  String get profile_user_fallback => 'Usuario';

  @override
  String get personality_direct => 'Directo y al grano';

  @override
  String get personality_warm => 'Cálido y alentador';

  @override
  String get personality_analytical => 'Analítico y detallado';

  @override
  String get personality_motivational => 'Motivador y enérgico';

  @override
  String balance_variation_cycle(Object arrow, Object pct) {
    return '$arrow$pct% este ciclo';
  }

  @override
  String get cycle_settings_title => 'Ciclo mensual';

  @override
  String get cycle_enable_toggle => 'Activar ciclo de nómina';

  @override
  String get cycle_enable_description =>
      'Tu mes financiero empieza cuando registras tu nómina';

  @override
  String get cycle_salary_category => 'Categoría salarial';

  @override
  String get cycle_cooldown_days => 'Días mínimos entre ciclos';

  @override
  String get cycle_current => 'Ciclo actual';

  @override
  String get cycle_start => 'Inicio';

  @override
  String cycle_day_count(Object day) {
    return 'Día $day de tu ciclo';
  }

  @override
  String get cycle_history => 'Historial';

  @override
  String get cycle_salary_reminder =>
      'Han pasado más de 35 días desde tu última nómina. ¿Ya has cobrado?';

  @override
  String get cycle_no_active => 'Sin ciclo activo';

  @override
  String get cycle_new_started => '¡Nuevo ciclo iniciado!';

  @override
  String cycle_current_status(Object elapsed, Object salary) {
    return 'Día $elapsed de tu ciclo • $salary cobrados';
  }
}
