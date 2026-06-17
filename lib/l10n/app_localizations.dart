import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// Generic cancel button
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get common_cancel;

  /// No description provided for @common_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get common_save;

  /// No description provided for @common_delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get common_delete;

  /// No description provided for @common_confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get common_confirm;

  /// No description provided for @common_close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get common_close;

  /// No description provided for @common_continue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get common_continue;

  /// No description provided for @common_edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get common_edit;

  /// No description provided for @common_search.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get common_search;

  /// No description provided for @common_notNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get common_notNow;

  /// No description provided for @common_optional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get common_optional;

  /// No description provided for @common_errorLoading.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar datos'**
  String get common_errorLoading;

  /// No description provided for @common_errorGeneric.
  ///
  /// In es, this message translates to:
  /// **'Error: {error}'**
  String common_errorGeneric(Object error);

  /// No description provided for @common_skip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get common_skip;

  /// No description provided for @shell_tab_home.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get shell_tab_home;

  /// No description provided for @shell_tab_plans.
  ///
  /// In es, this message translates to:
  /// **'Planes'**
  String get shell_tab_plans;

  /// No description provided for @shell_tab_add.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get shell_tab_add;

  /// No description provided for @shell_tab_stats.
  ///
  /// In es, this message translates to:
  /// **'Stats'**
  String get shell_tab_stats;

  /// No description provided for @shell_tab_profile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get shell_tab_profile;

  /// No description provided for @badge_pro.
  ///
  /// In es, this message translates to:
  /// **'PRO '**
  String get badge_pro;

  /// No description provided for @badge_pro_short.
  ///
  /// In es, this message translates to:
  /// **'PRO'**
  String get badge_pro_short;

  /// No description provided for @snackbar_movementSaved.
  ///
  /// In es, this message translates to:
  /// **'Movimiento guardado'**
  String get snackbar_movementSaved;

  /// No description provided for @snackbar_transferSaved.
  ///
  /// In es, this message translates to:
  /// **'Transferencia guardada'**
  String get snackbar_transferSaved;

  /// No description provided for @snackbar_jarCreated.
  ///
  /// In es, this message translates to:
  /// **'Hucha creada'**
  String get snackbar_jarCreated;

  /// No description provided for @snackbar_jarUpdated.
  ///
  /// In es, this message translates to:
  /// **'Hucha actualizada'**
  String get snackbar_jarUpdated;

  /// No description provided for @snackbar_jarDeleted.
  ///
  /// In es, this message translates to:
  /// **'Hucha eliminada'**
  String get snackbar_jarDeleted;

  /// No description provided for @snackbar_accountCreated.
  ///
  /// In es, this message translates to:
  /// **'Cuenta creada'**
  String get snackbar_accountCreated;

  /// No description provided for @snackbar_accountUpdated.
  ///
  /// In es, this message translates to:
  /// **'Cuenta actualizada'**
  String get snackbar_accountUpdated;

  /// No description provided for @snackbar_debtCreated.
  ///
  /// In es, this message translates to:
  /// **'Deuda creada'**
  String get snackbar_debtCreated;

  /// No description provided for @snackbar_moneyMoved.
  ///
  /// In es, this message translates to:
  /// **'Dinero movido'**
  String get snackbar_moneyMoved;

  /// No description provided for @snackbar_moneyMovedJars.
  ///
  /// In es, this message translates to:
  /// **'Dinero movido entre huchas'**
  String get snackbar_moneyMovedJars;

  /// No description provided for @snackbar_moneyMovedJar.
  ///
  /// In es, this message translates to:
  /// **'Dinero movido a la hucha'**
  String get snackbar_moneyMovedJar;

  /// No description provided for @snackbar_dayReviewed.
  ///
  /// In es, this message translates to:
  /// **'Día revisado ✓'**
  String get snackbar_dayReviewed;

  /// No description provided for @snackbar_movementDeleted.
  ///
  /// In es, this message translates to:
  /// **'Movimiento eliminado'**
  String get snackbar_movementDeleted;

  /// No description provided for @snackbar_backupSaved.
  ///
  /// In es, this message translates to:
  /// **'Backup guardado en {path}'**
  String snackbar_backupSaved(Object path);

  /// No description provided for @snackbar_backupRestored.
  ///
  /// In es, this message translates to:
  /// **'Backup restaurado. Reinicia la app para ver los cambios.'**
  String get snackbar_backupRestored;

  /// No description provided for @snackbar_backupError.
  ///
  /// In es, this message translates to:
  /// **'Error: {error}'**
  String snackbar_backupError(Object error);

  /// No description provided for @label_name.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get label_name;

  /// No description provided for @label_type.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get label_type;

  /// No description provided for @label_date.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get label_date;

  /// No description provided for @label_note.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get label_note;

  /// No description provided for @label_category.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get label_category;

  /// No description provided for @label_account.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get label_account;

  /// No description provided for @label_icon.
  ///
  /// In es, this message translates to:
  /// **'Icono'**
  String get label_icon;

  /// No description provided for @label_color.
  ///
  /// In es, this message translates to:
  /// **'Color'**
  String get label_color;

  /// No description provided for @label_amount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get label_amount;

  /// No description provided for @label_optional.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get label_optional;

  /// No description provided for @action_archive.
  ///
  /// In es, this message translates to:
  /// **'Archivar'**
  String get action_archive;

  /// No description provided for @action_unarchive.
  ///
  /// In es, this message translates to:
  /// **'Desarchivar'**
  String get action_unarchive;

  /// No description provided for @action_delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get action_delete;

  /// No description provided for @action_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get action_save;

  /// No description provided for @action_edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get action_edit;

  /// No description provided for @time_now.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get time_now;

  /// No description provided for @time_minutesAgo.
  ///
  /// In es, this message translates to:
  /// **'Hace {n} min'**
  String time_minutesAgo(Object n);

  /// No description provided for @time_hoursAgo.
  ///
  /// In es, this message translates to:
  /// **'Hace {n}h'**
  String time_hoursAgo(Object n);

  /// No description provided for @time_yesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get time_yesterday;

  /// No description provided for @time_daysAgo.
  ///
  /// In es, this message translates to:
  /// **'Hace {n} días'**
  String time_daysAgo(Object n);

  /// No description provided for @time_weeksAgo.
  ///
  /// In es, this message translates to:
  /// **'Hace {n} sem'**
  String time_weeksAgo(Object n);

  /// No description provided for @weekday_monday.
  ///
  /// In es, this message translates to:
  /// **'Lunes'**
  String get weekday_monday;

  /// No description provided for @weekday_tuesday.
  ///
  /// In es, this message translates to:
  /// **'Martes'**
  String get weekday_tuesday;

  /// No description provided for @weekday_wednesday.
  ///
  /// In es, this message translates to:
  /// **'Miércoles'**
  String get weekday_wednesday;

  /// No description provided for @weekday_thursday.
  ///
  /// In es, this message translates to:
  /// **'Jueves'**
  String get weekday_thursday;

  /// No description provided for @weekday_friday.
  ///
  /// In es, this message translates to:
  /// **'Viernes'**
  String get weekday_friday;

  /// No description provided for @weekday_saturday.
  ///
  /// In es, this message translates to:
  /// **'Sábado'**
  String get weekday_saturday;

  /// No description provided for @weekday_sunday.
  ///
  /// In es, this message translates to:
  /// **'Domingo'**
  String get weekday_sunday;

  /// No description provided for @weekday_short_mon.
  ///
  /// In es, this message translates to:
  /// **'Lu'**
  String get weekday_short_mon;

  /// No description provided for @weekday_short_tue.
  ///
  /// In es, this message translates to:
  /// **'Ma'**
  String get weekday_short_tue;

  /// No description provided for @weekday_short_wed.
  ///
  /// In es, this message translates to:
  /// **'Mi'**
  String get weekday_short_wed;

  /// No description provided for @weekday_short_thu.
  ///
  /// In es, this message translates to:
  /// **'Ju'**
  String get weekday_short_thu;

  /// No description provided for @weekday_short_fri.
  ///
  /// In es, this message translates to:
  /// **'Vi'**
  String get weekday_short_fri;

  /// No description provided for @weekday_short_sat.
  ///
  /// In es, this message translates to:
  /// **'Sa'**
  String get weekday_short_sat;

  /// No description provided for @weekday_short_sun.
  ///
  /// In es, this message translates to:
  /// **'Do'**
  String get weekday_short_sun;

  /// No description provided for @month_january.
  ///
  /// In es, this message translates to:
  /// **'Enero'**
  String get month_january;

  /// No description provided for @month_february.
  ///
  /// In es, this message translates to:
  /// **'Febrero'**
  String get month_february;

  /// No description provided for @month_march.
  ///
  /// In es, this message translates to:
  /// **'Marzo'**
  String get month_march;

  /// No description provided for @month_april.
  ///
  /// In es, this message translates to:
  /// **'Abril'**
  String get month_april;

  /// No description provided for @month_may.
  ///
  /// In es, this message translates to:
  /// **'Mayo'**
  String get month_may;

  /// No description provided for @month_june.
  ///
  /// In es, this message translates to:
  /// **'Junio'**
  String get month_june;

  /// No description provided for @month_july.
  ///
  /// In es, this message translates to:
  /// **'Julio'**
  String get month_july;

  /// No description provided for @month_august.
  ///
  /// In es, this message translates to:
  /// **'Agosto'**
  String get month_august;

  /// No description provided for @month_september.
  ///
  /// In es, this message translates to:
  /// **'Septiembre'**
  String get month_september;

  /// No description provided for @month_october.
  ///
  /// In es, this message translates to:
  /// **'Octubre'**
  String get month_october;

  /// No description provided for @month_november.
  ///
  /// In es, this message translates to:
  /// **'Noviembre'**
  String get month_november;

  /// No description provided for @month_december.
  ///
  /// In es, this message translates to:
  /// **'Diciembre'**
  String get month_december;

  /// No description provided for @month_short_jan.
  ///
  /// In es, this message translates to:
  /// **'Ene'**
  String get month_short_jan;

  /// No description provided for @month_short_feb.
  ///
  /// In es, this message translates to:
  /// **'Feb'**
  String get month_short_feb;

  /// No description provided for @month_short_mar.
  ///
  /// In es, this message translates to:
  /// **'Mar'**
  String get month_short_mar;

  /// No description provided for @month_short_apr.
  ///
  /// In es, this message translates to:
  /// **'Abr'**
  String get month_short_apr;

  /// No description provided for @month_short_may.
  ///
  /// In es, this message translates to:
  /// **'May'**
  String get month_short_may;

  /// No description provided for @month_short_jun.
  ///
  /// In es, this message translates to:
  /// **'Jun'**
  String get month_short_jun;

  /// No description provided for @month_short_jul.
  ///
  /// In es, this message translates to:
  /// **'Jul'**
  String get month_short_jul;

  /// No description provided for @month_short_aug.
  ///
  /// In es, this message translates to:
  /// **'Ago'**
  String get month_short_aug;

  /// No description provided for @month_short_sep.
  ///
  /// In es, this message translates to:
  /// **'Sep'**
  String get month_short_sep;

  /// No description provided for @month_short_oct.
  ///
  /// In es, this message translates to:
  /// **'Oct'**
  String get month_short_oct;

  /// No description provided for @month_short_nov.
  ///
  /// In es, this message translates to:
  /// **'Nov'**
  String get month_short_nov;

  /// No description provided for @month_short_dec.
  ///
  /// In es, this message translates to:
  /// **'Dic'**
  String get month_short_dec;

  /// No description provided for @month_lower_january.
  ///
  /// In es, this message translates to:
  /// **'enero'**
  String get month_lower_january;

  /// No description provided for @month_lower_february.
  ///
  /// In es, this message translates to:
  /// **'febrero'**
  String get month_lower_february;

  /// No description provided for @month_lower_march.
  ///
  /// In es, this message translates to:
  /// **'marzo'**
  String get month_lower_march;

  /// No description provided for @month_lower_april.
  ///
  /// In es, this message translates to:
  /// **'abril'**
  String get month_lower_april;

  /// No description provided for @month_lower_may.
  ///
  /// In es, this message translates to:
  /// **'mayo'**
  String get month_lower_may;

  /// No description provided for @month_lower_june.
  ///
  /// In es, this message translates to:
  /// **'junio'**
  String get month_lower_june;

  /// No description provided for @month_lower_july.
  ///
  /// In es, this message translates to:
  /// **'julio'**
  String get month_lower_july;

  /// No description provided for @month_lower_august.
  ///
  /// In es, this message translates to:
  /// **'agosto'**
  String get month_lower_august;

  /// No description provided for @month_lower_september.
  ///
  /// In es, this message translates to:
  /// **'septiembre'**
  String get month_lower_september;

  /// No description provided for @month_lower_october.
  ///
  /// In es, this message translates to:
  /// **'octubre'**
  String get month_lower_october;

  /// No description provided for @month_lower_november.
  ///
  /// In es, this message translates to:
  /// **'noviembre'**
  String get month_lower_november;

  /// No description provided for @month_lower_december.
  ///
  /// In es, this message translates to:
  /// **'diciembre'**
  String get month_lower_december;

  /// No description provided for @recurrence_daily.
  ///
  /// In es, this message translates to:
  /// **'Diario'**
  String get recurrence_daily;

  /// No description provided for @recurrence_weekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get recurrence_weekly;

  /// No description provided for @recurrence_monthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get recurrence_monthly;

  /// No description provided for @recurrence_yearly.
  ///
  /// In es, this message translates to:
  /// **'Anual'**
  String get recurrence_yearly;

  /// No description provided for @recurrence_everyDay.
  ///
  /// In es, this message translates to:
  /// **'Cada día'**
  String get recurrence_everyDay;

  /// No description provided for @recurrence_everyWeek.
  ///
  /// In es, this message translates to:
  /// **'Cada semana'**
  String get recurrence_everyWeek;

  /// No description provided for @recurrence_everyMonth.
  ///
  /// In es, this message translates to:
  /// **'Cada mes'**
  String get recurrence_everyMonth;

  /// No description provided for @recurrence_everyYear.
  ///
  /// In es, this message translates to:
  /// **'Cada año'**
  String get recurrence_everyYear;

  /// No description provided for @movement_type_expense.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get movement_type_expense;

  /// No description provided for @movement_type_income.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get movement_type_income;

  /// No description provided for @movement_type_transfer.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get movement_type_transfer;

  /// No description provided for @movement_jar_transfer_to.
  ///
  /// In es, this message translates to:
  /// **'Ingreso a hucha {jarName}'**
  String movement_jar_transfer_to(Object jarName);

  /// No description provided for @movement_jar_transfer_from.
  ///
  /// In es, this message translates to:
  /// **'Retiro de hucha {jarName}'**
  String movement_jar_transfer_from(Object jarName);

  /// No description provided for @movement_jar_transfer_between.
  ///
  /// In es, this message translates to:
  /// **'Traspaso de {fromJar} a {toJar}'**
  String movement_jar_transfer_between(Object fromJar, Object toJar);

  /// No description provided for @movement_transfer_to_account.
  ///
  /// In es, this message translates to:
  /// **'Traspaso a {accountName}'**
  String movement_transfer_to_account(Object accountName);

  /// No description provided for @movement_new_title.
  ///
  /// In es, this message translates to:
  /// **'Añadir Movimiento'**
  String get movement_new_title;

  /// No description provided for @movement_edit_title.
  ///
  /// In es, this message translates to:
  /// **'Editar Movimiento'**
  String get movement_edit_title;

  /// No description provided for @movement_detail_title.
  ///
  /// In es, this message translates to:
  /// **'Detalle'**
  String get movement_detail_title;

  /// No description provided for @movement_save_button.
  ///
  /// In es, this message translates to:
  /// **'Guardar Movimiento'**
  String get movement_save_button;

  /// No description provided for @movement_delete_button.
  ///
  /// In es, this message translates to:
  /// **'Eliminar movimiento'**
  String get movement_delete_button;

  /// No description provided for @movement_delete_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar movimiento'**
  String get movement_delete_dialog_title;

  /// No description provided for @movement_delete_confirmation.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro? Esta acción no se puede deshacer.'**
  String get movement_delete_confirmation;

  /// No description provided for @movement_amount_label.
  ///
  /// In es, this message translates to:
  /// **'Monto'**
  String get movement_amount_label;

  /// No description provided for @movement_note_hint.
  ///
  /// In es, this message translates to:
  /// **'Nota'**
  String get movement_note_hint;

  /// No description provided for @movement_select_category.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Categoría'**
  String get movement_select_category;

  /// No description provided for @movement_select_account.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Cuenta'**
  String get movement_select_account;

  /// No description provided for @movement_select_jar.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar hucha'**
  String get movement_select_jar;

  /// No description provided for @movement_source_account.
  ///
  /// In es, this message translates to:
  /// **'Cuenta origen'**
  String get movement_source_account;

  /// No description provided for @movement_dest_account.
  ///
  /// In es, this message translates to:
  /// **'Cuenta destino'**
  String get movement_dest_account;

  /// No description provided for @movement_dest_label.
  ///
  /// In es, this message translates to:
  /// **'Destino:'**
  String get movement_dest_label;

  /// No description provided for @movement_dest_account_chip.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get movement_dest_account_chip;

  /// No description provided for @movement_dest_jar_chip.
  ///
  /// In es, this message translates to:
  /// **'Hucha'**
  String get movement_dest_jar_chip;

  /// No description provided for @movement_jar_optional.
  ///
  /// In es, this message translates to:
  /// **'Hucha (opcional)'**
  String get movement_jar_optional;

  /// No description provided for @movement_roundup_toggle.
  ///
  /// In es, this message translates to:
  /// **'Redondeo'**
  String get movement_roundup_toggle;

  /// No description provided for @movement_roundup_suffix.
  ///
  /// In es, this message translates to:
  /// **' a Redondeo'**
  String get movement_roundup_suffix;

  /// No description provided for @movement_roundup_detail.
  ///
  /// In es, this message translates to:
  /// **'Se añaden {amount} a la hucha Redondeo'**
  String movement_roundup_detail(Object amount);

  /// No description provided for @movement_roundup_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Redondea al alza y guarda la diferencia'**
  String get movement_roundup_subtitle;

  /// No description provided for @movement_no_categories.
  ///
  /// In es, this message translates to:
  /// **'No hay categorías disponibles'**
  String get movement_no_categories;

  /// No description provided for @movement_transfer_jar_validation.
  ///
  /// In es, this message translates to:
  /// **'Indica el importe, la cuenta origen y la hucha destino'**
  String get movement_transfer_jar_validation;

  /// No description provided for @movement_transfer_account_validation.
  ///
  /// In es, this message translates to:
  /// **'Indica el importe y las cuentas de origen y destino'**
  String get movement_transfer_account_validation;

  /// No description provided for @movement_amount_category_validation.
  ///
  /// In es, this message translates to:
  /// **'Indica el importe y la categoría'**
  String get movement_amount_category_validation;

  /// No description provided for @movement_clipboard_paste.
  ///
  /// In es, this message translates to:
  /// **'Pegar {amount} del portapapeles'**
  String movement_clipboard_paste(Object amount);

  /// No description provided for @filter_today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get filter_today;

  /// No description provided for @filter_week.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get filter_week;

  /// No description provided for @filter_month.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get filter_month;

  /// No description provided for @filter_all.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filter_all;

  /// No description provided for @filter_date_from.
  ///
  /// In es, this message translates to:
  /// **'Desde'**
  String get filter_date_from;

  /// No description provided for @filter_date_to.
  ///
  /// In es, this message translates to:
  /// **'Hasta'**
  String get filter_date_to;

  /// No description provided for @filter_brief_dates.
  ///
  /// In es, this message translates to:
  /// **'Fechas'**
  String get filter_brief_dates;

  /// No description provided for @filter_brief_amount.
  ///
  /// In es, this message translates to:
  /// **'Importe'**
  String get filter_brief_amount;

  /// No description provided for @filter_brief_categories.
  ///
  /// In es, this message translates to:
  /// **'{n} cat.'**
  String filter_brief_categories(Object n);

  /// No description provided for @filter_brief_accounts.
  ///
  /// In es, this message translates to:
  /// **'{n} cta.'**
  String filter_brief_accounts(Object n);

  /// No description provided for @filter_brief_jars.
  ///
  /// In es, this message translates to:
  /// **'{n} hucha'**
  String filter_brief_jars(Object n);

  /// No description provided for @filter_brief_none.
  ///
  /// In es, this message translates to:
  /// **'Sin filtros'**
  String get filter_brief_none;

  /// No description provided for @filter_advanced_title.
  ///
  /// In es, this message translates to:
  /// **'Filtros avanzados'**
  String get filter_advanced_title;

  /// No description provided for @filter_search_hint.
  ///
  /// In es, this message translates to:
  /// **'Buscar en notas...'**
  String get filter_search_hint;

  /// No description provided for @filter_clear_all.
  ///
  /// In es, this message translates to:
  /// **'Limpiar todo'**
  String get filter_clear_all;

  /// No description provided for @filter_section_search.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get filter_section_search;

  /// No description provided for @filter_section_type.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get filter_section_type;

  /// No description provided for @filter_type_all.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get filter_type_all;

  /// No description provided for @filter_type_expense.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get filter_type_expense;

  /// No description provided for @filter_type_income.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get filter_type_income;

  /// No description provided for @filter_type_transfer.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get filter_type_transfer;

  /// No description provided for @filter_section_dates.
  ///
  /// In es, this message translates to:
  /// **'Fechas'**
  String get filter_section_dates;

  /// No description provided for @filter_section_amount.
  ///
  /// In es, this message translates to:
  /// **'Importe (€)'**
  String get filter_section_amount;

  /// No description provided for @filter_section_categories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get filter_section_categories;

  /// No description provided for @filter_section_accounts.
  ///
  /// In es, this message translates to:
  /// **'Cuentas'**
  String get filter_section_accounts;

  /// No description provided for @filter_section_jars.
  ///
  /// In es, this message translates to:
  /// **'Huchas'**
  String get filter_section_jars;

  /// No description provided for @filter_section_sort.
  ///
  /// In es, this message translates to:
  /// **'Ordenar por'**
  String get filter_section_sort;

  /// No description provided for @filter_sort_recent.
  ///
  /// In es, this message translates to:
  /// **'Más reciente'**
  String get filter_sort_recent;

  /// No description provided for @filter_sort_oldest.
  ///
  /// In es, this message translates to:
  /// **'Más antiguo'**
  String get filter_sort_oldest;

  /// No description provided for @filter_sort_amount_desc.
  ///
  /// In es, this message translates to:
  /// **'Mayor importe'**
  String get filter_sort_amount_desc;

  /// No description provided for @filter_sort_amount_asc.
  ///
  /// In es, this message translates to:
  /// **'Menor importe'**
  String get filter_sort_amount_asc;

  /// No description provided for @filter_apply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar filtros'**
  String get filter_apply;

  /// No description provided for @filter_min_non_negative.
  ///
  /// In es, this message translates to:
  /// **'El importe mínimo no puede ser negativo'**
  String get filter_min_non_negative;

  /// No description provided for @filter_max_non_negative.
  ///
  /// In es, this message translates to:
  /// **'El importe máximo no puede ser negativo'**
  String get filter_max_non_negative;

  /// No description provided for @filter_min_gt_max.
  ///
  /// In es, this message translates to:
  /// **'El importe mínimo no puede ser mayor que el máximo'**
  String get filter_min_gt_max;

  /// No description provided for @filter_amount_min_label.
  ///
  /// In es, this message translates to:
  /// **'Mín.'**
  String get filter_amount_min_label;

  /// No description provided for @filter_amount_max_label.
  ///
  /// In es, this message translates to:
  /// **'Máx.'**
  String get filter_amount_max_label;

  /// No description provided for @explorer_title.
  ///
  /// In es, this message translates to:
  /// **'Explorar movimientos'**
  String get explorer_title;

  /// No description provided for @explorer_no_results.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados con estos filtros'**
  String get explorer_no_results;

  /// No description provided for @explorer_no_movements.
  ///
  /// In es, this message translates to:
  /// **'No hay movimientos registrados'**
  String get explorer_no_movements;

  /// No description provided for @explorer_movement_count.
  ///
  /// In es, this message translates to:
  /// **'{n} mov.'**
  String explorer_movement_count(Object n);

  /// No description provided for @explorer_show_more.
  ///
  /// In es, this message translates to:
  /// **'Ver más ({n} restantes)'**
  String explorer_show_more(Object n);

  /// No description provided for @explorer_chip_search.
  ///
  /// In es, this message translates to:
  /// **'Buscar: \"{text}\"'**
  String explorer_chip_search(Object text);

  /// No description provided for @explorer_chip_from.
  ///
  /// In es, this message translates to:
  /// **'Desde {date}'**
  String explorer_chip_from(Object date);

  /// No description provided for @explorer_chip_to.
  ///
  /// In es, this message translates to:
  /// **'Hasta {date}'**
  String explorer_chip_to(Object date);

  /// No description provided for @explorer_chip_accounts.
  ///
  /// In es, this message translates to:
  /// **'{n} cta.'**
  String explorer_chip_accounts(Object n);

  /// No description provided for @explorer_chip_jars.
  ///
  /// In es, this message translates to:
  /// **'{n} hucha'**
  String explorer_chip_jars(Object n);

  /// No description provided for @explorer_amount_range_both.
  ///
  /// In es, this message translates to:
  /// **'€{min} - €{max}'**
  String explorer_amount_range_both(Object max, Object min);

  /// No description provided for @explorer_amount_range_min.
  ///
  /// In es, this message translates to:
  /// **'≥ €{min}'**
  String explorer_amount_range_min(Object min);

  /// No description provided for @explorer_amount_range_max.
  ///
  /// In es, this message translates to:
  /// **'≤ €{max}'**
  String explorer_amount_range_max(Object max);

  /// No description provided for @category_type_both.
  ///
  /// In es, this message translates to:
  /// **'Ambos'**
  String get category_type_both;

  /// No description provided for @category_picker_title.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get category_picker_title;

  /// No description provided for @category_new_title.
  ///
  /// In es, this message translates to:
  /// **'Nueva categoría'**
  String get category_new_title;

  /// No description provided for @category_edit_title.
  ///
  /// In es, this message translates to:
  /// **'Editar categoría'**
  String get category_edit_title;

  /// No description provided for @category_create_button.
  ///
  /// In es, this message translates to:
  /// **'Crear categoría'**
  String get category_create_button;

  /// No description provided for @category_save_changes.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get category_save_changes;

  /// No description provided for @category_delete_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar categoría'**
  String get category_delete_dialog_title;

  /// No description provided for @category_delete_dialog_body.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar esta categoría?'**
  String get category_delete_dialog_body;

  /// No description provided for @categories_list_title.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get categories_list_title;

  /// No description provided for @categories_section_expenses.
  ///
  /// In es, this message translates to:
  /// **'Gastos'**
  String get categories_section_expenses;

  /// No description provided for @categories_section_incomes.
  ///
  /// In es, this message translates to:
  /// **'Ingresos'**
  String get categories_section_incomes;

  /// No description provided for @categories_section_both.
  ///
  /// In es, this message translates to:
  /// **'Ambos'**
  String get categories_section_both;

  /// No description provided for @categories_empty_title.
  ///
  /// In es, this message translates to:
  /// **'No hay categorías'**
  String get categories_empty_title;

  /// No description provided for @categories_empty_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Añade categorías para organizar tus gastos'**
  String get categories_empty_subtitle;

  /// No description provided for @categories_load_error.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar'**
  String get categories_load_error;

  /// No description provided for @category_default_food.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get category_default_food;

  /// No description provided for @category_default_transport.
  ///
  /// In es, this message translates to:
  /// **'Transporte'**
  String get category_default_transport;

  /// No description provided for @category_default_housing.
  ///
  /// In es, this message translates to:
  /// **'Vivienda'**
  String get category_default_housing;

  /// No description provided for @category_default_leisure.
  ///
  /// In es, this message translates to:
  /// **'Ocio'**
  String get category_default_leisure;

  /// No description provided for @category_default_health.
  ///
  /// In es, this message translates to:
  /// **'Salud'**
  String get category_default_health;

  /// No description provided for @category_default_education.
  ///
  /// In es, this message translates to:
  /// **'Formación'**
  String get category_default_education;

  /// No description provided for @category_default_shopping.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get category_default_shopping;

  /// No description provided for @category_default_salary.
  ///
  /// In es, this message translates to:
  /// **'Nómina'**
  String get category_default_salary;

  /// No description provided for @category_default_otherIncome.
  ///
  /// In es, this message translates to:
  /// **'Otros ingresos'**
  String get category_default_otherIncome;

  /// No description provided for @category_default_transfer.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get category_default_transfer;

  /// No description provided for @dashboard_title.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get dashboard_title;

  /// No description provided for @dashboard_recent_movements.
  ///
  /// In es, this message translates to:
  /// **'Movimientos recientes'**
  String get dashboard_recent_movements;

  /// No description provided for @dashboard_see_all.
  ///
  /// In es, this message translates to:
  /// **'Ver todo'**
  String get dashboard_see_all;

  /// No description provided for @dashboard_empty_title.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay movimientos'**
  String get dashboard_empty_title;

  /// No description provided for @dashboard_empty_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza a registrar tus gastos\ne ingresos diarios'**
  String get dashboard_empty_subtitle;

  /// No description provided for @dashboard_empty_add_first.
  ///
  /// In es, this message translates to:
  /// **'Añadir tu primer movimiento'**
  String get dashboard_empty_add_first;

  /// No description provided for @balance_available_label.
  ///
  /// In es, this message translates to:
  /// **'SALDO DISPONIBLE'**
  String get balance_available_label;

  /// No description provided for @balance_variation_month.
  ///
  /// In es, this message translates to:
  /// **'{arrow}{pct}% este mes'**
  String balance_variation_month(Object arrow, Object pct);

  /// No description provided for @balance_accounts_section.
  ///
  /// In es, this message translates to:
  /// **'Cuentas'**
  String get balance_accounts_section;

  /// No description provided for @cash_flow_title.
  ///
  /// In es, this message translates to:
  /// **'Flujo de Caja'**
  String get cash_flow_title;

  /// No description provided for @cash_flow_income.
  ///
  /// In es, this message translates to:
  /// **'Ganado este mes'**
  String get cash_flow_income;

  /// No description provided for @cash_flow_expense.
  ///
  /// In es, this message translates to:
  /// **'Gastado este mes'**
  String get cash_flow_expense;

  /// No description provided for @cash_flow_net.
  ///
  /// In es, this message translates to:
  /// **'Neto'**
  String get cash_flow_net;

  /// No description provided for @quick_access_title.
  ///
  /// In es, this message translates to:
  /// **'Tus planes'**
  String get quick_access_title;

  /// No description provided for @quick_access_jars.
  ///
  /// In es, this message translates to:
  /// **'Huchas'**
  String get quick_access_jars;

  /// No description provided for @quick_access_jars_metric.
  ///
  /// In es, this message translates to:
  /// **'{active} activas · {total}'**
  String quick_access_jars_metric(Object active, Object total);

  /// No description provided for @quick_access_debts.
  ///
  /// In es, this message translates to:
  /// **'Deudas'**
  String get quick_access_debts;

  /// No description provided for @quick_access_debts_metric.
  ///
  /// In es, this message translates to:
  /// **'{active} deudas · {remaining}'**
  String quick_access_debts_metric(Object active, Object remaining);

  /// No description provided for @quick_access_budgets.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get quick_access_budgets;

  /// No description provided for @quick_access_budgets_metric.
  ///
  /// In es, this message translates to:
  /// **'{over} de {total} excedidos'**
  String quick_access_budgets_metric(Object over, Object total);

  /// No description provided for @quick_access_recurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrentes'**
  String get quick_access_recurring;

  /// No description provided for @quick_access_recurring_metric.
  ///
  /// In es, this message translates to:
  /// **'{active} activos'**
  String quick_access_recurring_metric(Object active);

  /// No description provided for @planes_title.
  ///
  /// In es, this message translates to:
  /// **'Planes'**
  String get planes_title;

  /// No description provided for @planes_tab_jars.
  ///
  /// In es, this message translates to:
  /// **'Huchas'**
  String get planes_tab_jars;

  /// No description provided for @planes_tab_debts.
  ///
  /// In es, this message translates to:
  /// **'Deudas'**
  String get planes_tab_debts;

  /// No description provided for @planes_tab_budgets.
  ///
  /// In es, this message translates to:
  /// **'Presup.'**
  String get planes_tab_budgets;

  /// No description provided for @planes_tab_recurring.
  ///
  /// In es, this message translates to:
  /// **'Recurr.'**
  String get planes_tab_recurring;

  /// No description provided for @finny_name.
  ///
  /// In es, this message translates to:
  /// **'Finny'**
  String get finny_name;

  /// No description provided for @finny_insight_title.
  ///
  /// In es, this message translates to:
  /// **'Finny dice'**
  String get finny_insight_title;

  /// No description provided for @finny_insight_talk.
  ///
  /// In es, this message translates to:
  /// **'Hablar con Finny'**
  String get finny_insight_talk;

  /// No description provided for @finny_locked_description.
  ///
  /// In es, this message translates to:
  /// **'Asistente IA para analizar tus finanzas. Exclusivo de Dinerox Pro.\nRequiere tu propia API key de DeepSeek. Tus datos solo se envían cuando escribes un mensaje.'**
  String get finny_locked_description;

  /// No description provided for @finny_locked_unlock.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear Pro'**
  String get finny_locked_unlock;

  /// No description provided for @unreviewed_banner_single.
  ///
  /// In es, this message translates to:
  /// **'Tienes 1 día sin revisar'**
  String get unreviewed_banner_single;

  /// No description provided for @unreviewed_banner_plural.
  ///
  /// In es, this message translates to:
  /// **'Tienes {count} días sin revisar'**
  String unreviewed_banner_plural(Object count);

  /// No description provided for @unreviewed_banner_last.
  ///
  /// In es, this message translates to:
  /// **'Último: {weekday} {day}'**
  String unreviewed_banner_last(Object day, Object weekday);

  /// No description provided for @unreviewed_banner_review.
  ///
  /// In es, this message translates to:
  /// **'¿Repasamos?'**
  String get unreviewed_banner_review;

  /// No description provided for @movements_list_title.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get movements_list_title;

  /// No description provided for @movements_list_empty.
  ///
  /// In es, this message translates to:
  /// **'Sin movimientos'**
  String get movements_list_empty;

  /// No description provided for @movements_date_today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get movements_date_today;

  /// No description provided for @movements_date_yesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get movements_date_yesterday;

  /// No description provided for @account_new_title.
  ///
  /// In es, this message translates to:
  /// **'Nueva Cuenta'**
  String get account_new_title;

  /// No description provided for @account_edit_title.
  ///
  /// In es, this message translates to:
  /// **'Editar Cuenta'**
  String get account_edit_title;

  /// No description provided for @account_name_label.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la cuenta'**
  String get account_name_label;

  /// No description provided for @account_name_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Trade Republic, Efectivo…'**
  String get account_name_hint;

  /// No description provided for @account_name_validation.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre'**
  String get account_name_validation;

  /// No description provided for @account_balance_label.
  ///
  /// In es, this message translates to:
  /// **'Saldo actual'**
  String get account_balance_label;

  /// No description provided for @account_balance_hint.
  ///
  /// In es, this message translates to:
  /// **'ej: 1500'**
  String get account_balance_hint;

  /// No description provided for @account_choose_icon.
  ///
  /// In es, this message translates to:
  /// **'Elige un icono'**
  String get account_choose_icon;

  /// No description provided for @account_archive_button.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get account_archive_button;

  /// No description provided for @account_archive_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar cuenta'**
  String get account_archive_dialog_title;

  /// No description provided for @account_archive_dialog_body.
  ///
  /// In es, this message translates to:
  /// **'Se eliminará la cuenta y TODOS sus movimientos y traspasos de forma permanente. Esta acción no se puede deshacer.'**
  String get account_archive_dialog_body;

  /// No description provided for @account_archived_chip.
  ///
  /// In es, this message translates to:
  /// **'Eliminada'**
  String get account_archived_chip;

  /// No description provided for @accounts_list_title.
  ///
  /// In es, this message translates to:
  /// **'Mis Cuentas'**
  String get accounts_list_title;

  /// No description provided for @accounts_list_empty_title.
  ///
  /// In es, this message translates to:
  /// **'No hay cuentas'**
  String get accounts_list_empty_title;

  /// No description provided for @accounts_list_empty_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera cuenta para empezar'**
  String get accounts_list_empty_subtitle;

  /// No description provided for @accounts_list_archived_header.
  ///
  /// In es, this message translates to:
  /// **'Eliminadas'**
  String get accounts_list_archived_header;

  /// No description provided for @account_picker_title.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar cuenta'**
  String get account_picker_title;

  /// No description provided for @account_balance_current.
  ///
  /// In es, this message translates to:
  /// **'Saldo actual en la app'**
  String get account_balance_current;

  /// No description provided for @account_reconcile_button.
  ///
  /// In es, this message translates to:
  /// **'Cuadrar saldo'**
  String get account_reconcile_button;

  /// No description provided for @account_reconcile_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Cuadrar saldo'**
  String get account_reconcile_dialog_title;

  /// No description provided for @account_reconcile_dialog_body.
  ///
  /// In es, this message translates to:
  /// **'Introduce el saldo real de esta cuenta. Se creará un movimiento de cuadre automático para ajustar la diferencia.'**
  String get account_reconcile_dialog_body;

  /// No description provided for @account_reconcile_target_label.
  ///
  /// In es, this message translates to:
  /// **'Saldo real (en tu banco)'**
  String get account_reconcile_target_label;

  /// No description provided for @account_reconcile_success.
  ///
  /// In es, this message translates to:
  /// **'Saldo cuadrado correctamente'**
  String get account_reconcile_success;

  /// No description provided for @movement_type_adjustment.
  ///
  /// In es, this message translates to:
  /// **'Cuadre'**
  String get movement_type_adjustment;

  /// No description provided for @filter_type_adjustment.
  ///
  /// In es, this message translates to:
  /// **'Cuadre'**
  String get filter_type_adjustment;

  /// No description provided for @movement_adjustment_note.
  ///
  /// In es, this message translates to:
  /// **'Ajuste de saldo'**
  String get movement_adjustment_note;

  /// No description provided for @movement_adjustment_edit_disabled.
  ///
  /// In es, this message translates to:
  /// **'Los movimientos de cuadre no se pueden editar. Si necesitas corregir el saldo, elimina este ajuste y realiza uno nuevo desde la pantalla de la cuenta.'**
  String get movement_adjustment_edit_disabled;

  /// No description provided for @jar_new_title.
  ///
  /// In es, this message translates to:
  /// **'Nueva Hucha'**
  String get jar_new_title;

  /// No description provided for @jar_edit_title.
  ///
  /// In es, this message translates to:
  /// **'Editar Hucha'**
  String get jar_edit_title;

  /// No description provided for @jar_name_label.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la hucha'**
  String get jar_name_label;

  /// No description provided for @jar_name_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Viaje Japón, Fondo Emergencia…'**
  String get jar_name_hint;

  /// No description provided for @jar_name_validation.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre'**
  String get jar_name_validation;

  /// No description provided for @jar_choose_icon.
  ///
  /// In es, this message translates to:
  /// **'Elige un icono'**
  String get jar_choose_icon;

  /// No description provided for @jar_goal_label.
  ///
  /// In es, this message translates to:
  /// **'Objetivo de ahorro'**
  String get jar_goal_label;

  /// No description provided for @jar_goal_date_label.
  ///
  /// In es, this message translates to:
  /// **'Fecha objetivo'**
  String get jar_goal_date_label;

  /// No description provided for @jar_goal_date_past.
  ///
  /// In es, this message translates to:
  /// **'Finalizaba el {date}'**
  String jar_goal_date_past(Object date);

  /// No description provided for @jar_goal_date_today.
  ///
  /// In es, this message translates to:
  /// **'Finaliza hoy'**
  String get jar_goal_date_today;

  /// No description provided for @jar_goal_date_one.
  ///
  /// In es, this message translates to:
  /// **'Queda 1 día ({date})'**
  String jar_goal_date_one(Object date);

  /// No description provided for @jar_goal_date_days.
  ///
  /// In es, this message translates to:
  /// **'Quedan {n} días ({date})'**
  String jar_goal_date_days(Object date, Object n);

  /// No description provided for @jar_exclude_title.
  ///
  /// In es, this message translates to:
  /// **'Excluir del Saldo Disponible'**
  String get jar_exclude_title;

  /// No description provided for @jar_exclude_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Si se activa, este dinero no aparecerá como disponible para gastar'**
  String get jar_exclude_subtitle;

  /// No description provided for @jar_excluded_chip.
  ///
  /// In es, this message translates to:
  /// **'Excluida del disponible'**
  String get jar_excluded_chip;

  /// No description provided for @jar_delete_button.
  ///
  /// In es, this message translates to:
  /// **'Eliminar hucha'**
  String get jar_delete_button;

  /// No description provided for @jar_delete_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar hucha'**
  String get jar_delete_dialog_title;

  /// No description provided for @jar_delete_dialog_body.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro? Los movimientos asociados a esta hucha se conservarán pero quedarán sin hucha asignada.'**
  String get jar_delete_dialog_body;

  /// No description provided for @jar_move_money_button.
  ///
  /// In es, this message translates to:
  /// **'Mover dinero'**
  String get jar_move_money_button;

  /// No description provided for @jar_detail_movements.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get jar_detail_movements;

  /// No description provided for @jar_detail_empty.
  ///
  /// In es, this message translates to:
  /// **'No hay movimientos en esta hucha'**
  String get jar_detail_empty;

  /// No description provided for @jar_picker_title.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar hucha'**
  String get jar_picker_title;

  /// No description provided for @jar_picker_none.
  ///
  /// In es, this message translates to:
  /// **'Ninguna'**
  String get jar_picker_none;

  /// No description provided for @jar_picker_empty.
  ///
  /// In es, this message translates to:
  /// **'No hay huchas'**
  String get jar_picker_empty;

  /// No description provided for @jars_list_title.
  ///
  /// In es, this message translates to:
  /// **'Huchas'**
  String get jars_list_title;

  /// No description provided for @jars_list_empty_title.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera hucha'**
  String get jars_list_empty_title;

  /// No description provided for @jars_list_empty_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Fondo de emergencia · Vacaciones · Casa'**
  String get jars_list_empty_subtitle;

  /// No description provided for @jars_list_total_savings.
  ///
  /// In es, this message translates to:
  /// **'Ahorros Totales'**
  String get jars_list_total_savings;

  /// No description provided for @jars_list_percent_of_total.
  ///
  /// In es, this message translates to:
  /// **'{pct}% del total'**
  String jars_list_percent_of_total(Object pct);

  /// No description provided for @jars_list_of_goal.
  ///
  /// In es, this message translates to:
  /// **'de {amount}'**
  String jars_list_of_goal(Object amount);

  /// No description provided for @movemoney_title.
  ///
  /// In es, this message translates to:
  /// **'Mover dinero'**
  String get movemoney_title;

  /// No description provided for @movemoney_from.
  ///
  /// In es, this message translates to:
  /// **'De'**
  String get movemoney_from;

  /// No description provided for @movemoney_to.
  ///
  /// In es, this message translates to:
  /// **'A'**
  String get movemoney_to;

  /// No description provided for @movemoney_note.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get movemoney_note;

  /// No description provided for @movemoney_save.
  ///
  /// In es, this message translates to:
  /// **'Mover dinero'**
  String get movemoney_save;

  /// No description provided for @movemoney_no_accounts.
  ///
  /// In es, this message translates to:
  /// **'No hay cuentas disponibles'**
  String get movemoney_no_accounts;

  /// No description provided for @movemoney_insufficient.
  ///
  /// In es, this message translates to:
  /// **'Saldo insuficiente en \"{name}\". Disponible: {balance}'**
  String movemoney_insufficient(Object balance, Object name);

  /// No description provided for @movemoney_disponible.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get movemoney_disponible;

  /// No description provided for @movemoney_chip_jar.
  ///
  /// In es, this message translates to:
  /// **'Hucha'**
  String get movemoney_chip_jar;

  /// No description provided for @budget_new_title.
  ///
  /// In es, this message translates to:
  /// **'Nuevo Presupuesto'**
  String get budget_new_title;

  /// No description provided for @budget_edit_title.
  ///
  /// In es, this message translates to:
  /// **'Editar Presupuesto'**
  String get budget_edit_title;

  /// No description provided for @budget_create.
  ///
  /// In es, this message translates to:
  /// **'Crear presupuesto'**
  String get budget_create;

  /// No description provided for @budget_save_changes.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get budget_save_changes;

  /// No description provided for @budget_category_label.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get budget_category_label;

  /// No description provided for @budget_monthly_limit.
  ///
  /// In es, this message translates to:
  /// **'Límite mensual (€)'**
  String get budget_monthly_limit;

  /// No description provided for @budget_required.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get budget_required;

  /// No description provided for @budget_select_category.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una categoría'**
  String get budget_select_category;

  /// No description provided for @budget_invalid_amount.
  ///
  /// In es, this message translates to:
  /// **'Introduce un importe válido'**
  String get budget_invalid_amount;

  /// No description provided for @budgets_list_title.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get budgets_list_title;

  /// No description provided for @budget_overview_title.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get budget_overview_title;

  /// No description provided for @budget_unknown_category.
  ///
  /// In es, this message translates to:
  /// **'Categoría'**
  String get budget_unknown_category;

  /// No description provided for @budget_overview_and_more.
  ///
  /// In es, this message translates to:
  /// **'Y {n} más...'**
  String budget_overview_and_more(Object n);

  /// No description provided for @budget_empty_title.
  ///
  /// In es, this message translates to:
  /// **'Sin presupuestos'**
  String get budget_empty_title;

  /// No description provided for @budget_empty_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Establece límites mensuales\npara cada categoría'**
  String get budget_empty_subtitle;

  /// No description provided for @budget_delete_button.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get budget_delete_button;

  /// No description provided for @budget_delete_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar presupuesto'**
  String get budget_delete_dialog_title;

  /// No description provided for @budget_delete_dialog_body.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar el presupuesto de esta categoría?'**
  String get budget_delete_dialog_body;

  /// No description provided for @budget_card_spent.
  ///
  /// In es, this message translates to:
  /// **'Gastado: {amount}'**
  String budget_card_spent(Object amount);

  /// No description provided for @budget_card_limit.
  ///
  /// In es, this message translates to:
  /// **'Límite: {amount}'**
  String budget_card_limit(Object amount);

  /// No description provided for @debt_new_title.
  ///
  /// In es, this message translates to:
  /// **'Nueva Deuda'**
  String get debt_new_title;

  /// No description provided for @debt_edit_title.
  ///
  /// In es, this message translates to:
  /// **'Editar Deuda'**
  String get debt_edit_title;

  /// No description provided for @debt_delete_button.
  ///
  /// In es, this message translates to:
  /// **'Eliminar deuda'**
  String get debt_delete_button;

  /// No description provided for @debt_delete_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar deuda'**
  String get debt_delete_dialog_title;

  /// No description provided for @debt_delete_dialog_body.
  ///
  /// In es, this message translates to:
  /// **'¿Estás seguro? Los movimientos asociados a esta deuda se conservarán pero quedarán sin deuda asignada.'**
  String get debt_delete_dialog_body;

  /// No description provided for @debt_delete_tooltip.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get debt_delete_tooltip;

  /// No description provided for @debt_name_label.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la deuda'**
  String get debt_name_label;

  /// No description provided for @debt_name_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Préstamo coche, Hipoteca…'**
  String get debt_name_hint;

  /// No description provided for @debt_name_validation.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre'**
  String get debt_name_validation;

  /// No description provided for @debt_choose_icon.
  ///
  /// In es, this message translates to:
  /// **'Elige un icono'**
  String get debt_choose_icon;

  /// No description provided for @debt_total_label.
  ///
  /// In es, this message translates to:
  /// **'Cantidad que debes'**
  String get debt_total_label;

  /// No description provided for @debt_total_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej: 5000'**
  String get debt_total_hint;

  /// No description provided for @debt_total_required.
  ///
  /// In es, this message translates to:
  /// **'Indica la cantidad'**
  String get debt_total_required;

  /// No description provided for @debt_total_invalid.
  ///
  /// In es, this message translates to:
  /// **'La deuda total no es válida'**
  String get debt_total_invalid;

  /// No description provided for @debt_monthly_label.
  ///
  /// In es, this message translates to:
  /// **'Pago mensual'**
  String get debt_monthly_label;

  /// No description provided for @debt_monthly_hint.
  ///
  /// In es, this message translates to:
  /// **'Ej: 200'**
  String get debt_monthly_hint;

  /// No description provided for @debt_monthly_suffix.
  ///
  /// In es, this message translates to:
  /// **'€/mes'**
  String get debt_monthly_suffix;

  /// No description provided for @debt_payment_day_label.
  ///
  /// In es, this message translates to:
  /// **'Día de pago'**
  String get debt_payment_day_label;

  /// No description provided for @debt_payment_day_option.
  ///
  /// In es, this message translates to:
  /// **'Día {n} de cada mes'**
  String debt_payment_day_option(Object n);

  /// No description provided for @debt_save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get debt_save;

  /// No description provided for @debt_empty_title.
  ///
  /// In es, this message translates to:
  /// **'No tienes deudas'**
  String get debt_empty_title;

  /// No description provided for @debt_empty_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Préstamo · Hipoteca · Coche · Tarjeta'**
  String get debt_empty_subtitle;

  /// No description provided for @debt_total_remaining.
  ///
  /// In es, this message translates to:
  /// **'Deuda Pendiente Total'**
  String get debt_total_remaining;

  /// No description provided for @debt_monthly_line.
  ///
  /// In es, this message translates to:
  /// **'{amount}/mes — día {day}'**
  String debt_monthly_line(Object amount, Object day);

  /// No description provided for @debt_status_paid.
  ///
  /// In es, this message translates to:
  /// **'¡Pagada!'**
  String get debt_status_paid;

  /// No description provided for @debt_remaining.
  ///
  /// In es, this message translates to:
  /// **'Quedan {amount}'**
  String debt_remaining(Object amount);

  /// No description provided for @debt_of_total.
  ///
  /// In es, this message translates to:
  /// **'de {amount}'**
  String debt_of_total(Object amount);

  /// No description provided for @debt_progress_done.
  ///
  /// In es, this message translates to:
  /// **'100% completado'**
  String get debt_progress_done;

  /// No description provided for @debt_progress_paid.
  ///
  /// In es, this message translates to:
  /// **'{pct}% pagado'**
  String debt_progress_paid(Object pct);

  /// No description provided for @recurring_new_title.
  ///
  /// In es, this message translates to:
  /// **'Nuevo Recurrente'**
  String get recurring_new_title;

  /// No description provided for @recurring_edit_title.
  ///
  /// In es, this message translates to:
  /// **'Editar Recurrente'**
  String get recurring_edit_title;

  /// No description provided for @recurring_create.
  ///
  /// In es, this message translates to:
  /// **'Crear recurrente'**
  String get recurring_create;

  /// No description provided for @recurring_save_changes.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get recurring_save_changes;

  /// No description provided for @recurring_amount_label.
  ///
  /// In es, this message translates to:
  /// **'Importe (€)'**
  String get recurring_amount_label;

  /// No description provided for @recurring_type_label.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get recurring_type_label;

  /// No description provided for @recurring_periodicity.
  ///
  /// In es, this message translates to:
  /// **'Periodicidad'**
  String get recurring_periodicity;

  /// No description provided for @recurring_start_date.
  ///
  /// In es, this message translates to:
  /// **'Fecha de inicio'**
  String get recurring_start_date;

  /// No description provided for @recurring_start_date_weekly.
  ///
  /// In es, this message translates to:
  /// **'Fecha de inicio (día de la semana)'**
  String get recurring_start_date_weekly;

  /// No description provided for @recurring_start_date_monthly.
  ///
  /// In es, this message translates to:
  /// **'Fecha de inicio (día del mes)'**
  String get recurring_start_date_monthly;

  /// No description provided for @recurring_select_category.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar Categoría'**
  String get recurring_select_category;

  /// No description provided for @recurring_account_placeholder.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get recurring_account_placeholder;

  /// No description provided for @recurring_dest_label.
  ///
  /// In es, this message translates to:
  /// **'Destino:'**
  String get recurring_dest_label;

  /// No description provided for @recurring_dest_account.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get recurring_dest_account;

  /// No description provided for @recurring_dest_jar.
  ///
  /// In es, this message translates to:
  /// **'Hucha'**
  String get recurring_dest_jar;

  /// No description provided for @recurring_select_jar.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar hucha'**
  String get recurring_select_jar;

  /// No description provided for @recurring_dest_account_placeholder.
  ///
  /// In es, this message translates to:
  /// **'Cuenta destino'**
  String get recurring_dest_account_placeholder;

  /// No description provided for @recurring_jar_optional.
  ///
  /// In es, this message translates to:
  /// **'Hucha (opcional)'**
  String get recurring_jar_optional;

  /// No description provided for @recurring_note_optional.
  ///
  /// In es, this message translates to:
  /// **'Nota (opcional)'**
  String get recurring_note_optional;

  /// No description provided for @recurring_delete_button.
  ///
  /// In es, this message translates to:
  /// **'Eliminar recurrente'**
  String get recurring_delete_button;

  /// No description provided for @recurring_delete_dialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar recurrente'**
  String get recurring_delete_dialog_title;

  /// No description provided for @recurring_delete_dialog_body.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este movimiento recurrente?'**
  String get recurring_delete_dialog_body;

  /// No description provided for @recurring_complete_fields.
  ///
  /// In es, this message translates to:
  /// **'Completa todos los campos'**
  String get recurring_complete_fields;

  /// No description provided for @recurring_empty_title.
  ///
  /// In es, this message translates to:
  /// **'Sin recurrentes'**
  String get recurring_empty_title;

  /// No description provided for @recurring_empty_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea movimientos que se\nautogeneren cada mes'**
  String get recurring_empty_subtitle;

  /// No description provided for @recurring_status_inactive.
  ///
  /// In es, this message translates to:
  /// **'Inactivo'**
  String get recurring_status_inactive;

  /// No description provided for @recurring_fallback_income.
  ///
  /// In es, this message translates to:
  /// **'Ingreso'**
  String get recurring_fallback_income;

  /// No description provided for @recurring_fallback_expense.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get recurring_fallback_expense;

  /// No description provided for @stats_title.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas'**
  String get stats_title;

  /// No description provided for @stats_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Rastrea tu crecimiento financiero y hábitos de gasto.'**
  String get stats_subtitle;

  /// No description provided for @stats_period_weekly.
  ///
  /// In es, this message translates to:
  /// **'Semanal'**
  String get stats_period_weekly;

  /// No description provided for @stats_period_monthly.
  ///
  /// In es, this message translates to:
  /// **'Mensual'**
  String get stats_period_monthly;

  /// No description provided for @stats_period_yearly.
  ///
  /// In es, this message translates to:
  /// **'Anual'**
  String get stats_period_yearly;

  /// No description provided for @stats_net_worth.
  ///
  /// In es, this message translates to:
  /// **'Valor Neto'**
  String get stats_net_worth;

  /// No description provided for @stats_no_balance.
  ///
  /// In es, this message translates to:
  /// **'Sin datos de saldo'**
  String get stats_no_balance;

  /// No description provided for @stats_spending_by_category.
  ///
  /// In es, this message translates to:
  /// **'Gasto por Categoría'**
  String get stats_spending_by_category;

  /// No description provided for @stats_no_spending.
  ///
  /// In es, this message translates to:
  /// **'Sin gastos en este periodo'**
  String get stats_no_spending;

  /// No description provided for @stats_doughnut_center.
  ///
  /// In es, this message translates to:
  /// **'Gasto'**
  String get stats_doughnut_center;

  /// No description provided for @stats_load_error.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar'**
  String get stats_load_error;

  /// No description provided for @stats_insight_label.
  ///
  /// In es, this message translates to:
  /// **'Perspectiva'**
  String get stats_insight_label;

  /// No description provided for @stats_insight_high.
  ///
  /// In es, this message translates to:
  /// **'{name} representa el {pct}% de tus gastos. Considera revisar esta categoría.'**
  String stats_insight_high(Object name, Object pct);

  /// No description provided for @stats_insight_moderate.
  ///
  /// In es, this message translates to:
  /// **'{name} es tu mayor gasto ({pct}%). ¿Puedes reducirlo?'**
  String stats_insight_moderate(Object name, Object pct);

  /// No description provided for @stats_insight_low.
  ///
  /// In es, this message translates to:
  /// **'Tus gastos están bien distribuidos. {name} es la categoría principal con un {pct}%.'**
  String stats_insight_low(Object name, Object pct);

  /// No description provided for @profile_title.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profile_title;

  /// No description provided for @profile_dineroxPro.
  ///
  /// In es, this message translates to:
  /// **'Dinerox Pro'**
  String get profile_dineroxPro;

  /// No description provided for @profile_unlockPro.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear Pro'**
  String get profile_unlockPro;

  /// No description provided for @profile_unlockPro_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuentas y huchas ilimitadas, estadísticas, Finny…'**
  String get profile_unlockPro_subtitle;

  /// No description provided for @profile_restorePurchase.
  ///
  /// In es, this message translates to:
  /// **'Restaurar compra'**
  String get profile_restorePurchase;

  /// No description provided for @profile_restorePurchase_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Recupera tu estado Pro si cambiaste de dispositivo'**
  String get profile_restorePurchase_subtitle;

  /// No description provided for @profile_finances.
  ///
  /// In es, this message translates to:
  /// **'Finanzas'**
  String get profile_finances;

  /// No description provided for @profile_myAccounts.
  ///
  /// In es, this message translates to:
  /// **'Mis Cuentas'**
  String get profile_myAccounts;

  /// No description provided for @profile_myAccounts_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Gestiona dónde está tu dinero'**
  String get profile_myAccounts_subtitle;

  /// No description provided for @profile_categories.
  ///
  /// In es, this message translates to:
  /// **'Categorías'**
  String get profile_categories;

  /// No description provided for @profile_categories_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Organiza tus gastos e ingresos'**
  String get profile_categories_subtitle;

  /// No description provided for @profile_assistant.
  ///
  /// In es, this message translates to:
  /// **'Asistente'**
  String get profile_assistant;

  /// No description provided for @profile_finnyAdvisor.
  ///
  /// In es, this message translates to:
  /// **'Asesor IA Finny'**
  String get profile_finnyAdvisor;

  /// No description provided for @profile_finnyAdvisor_pro.
  ///
  /// In es, this message translates to:
  /// **'Configura tu API key de DeepSeek'**
  String get profile_finnyAdvisor_pro;

  /// No description provided for @profile_finnyAdvisor_free.
  ///
  /// In es, this message translates to:
  /// **'Exclusivo de Dinerox Pro'**
  String get profile_finnyAdvisor_free;

  /// No description provided for @profile_settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get profile_settings;

  /// No description provided for @profile_features.
  ///
  /// In es, this message translates to:
  /// **'Funcionalidades'**
  String get profile_features;

  /// No description provided for @profile_features_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Activa o desactiva secciones de la app'**
  String get profile_features_subtitle;

  /// No description provided for @profile_appearance.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get profile_appearance;

  /// No description provided for @profile_appearance_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Tema, idioma y moneda'**
  String get profile_appearance_subtitle;

  /// No description provided for @profile_notifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get profile_notifications;

  /// No description provided for @profile_notifications_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Revisión nocturna y recordatorios'**
  String get profile_notifications_subtitle;

  /// No description provided for @profile_data.
  ///
  /// In es, this message translates to:
  /// **'Datos'**
  String get profile_data;

  /// No description provided for @profile_exportBackup.
  ///
  /// In es, this message translates to:
  /// **'Exportar backup'**
  String get profile_exportBackup;

  /// No description provided for @profile_exportBackup_pro.
  ///
  /// In es, this message translates to:
  /// **'Elige dónde guardar una copia de tus datos'**
  String get profile_exportBackup_pro;

  /// No description provided for @profile_exportBackup_free.
  ///
  /// In es, this message translates to:
  /// **'Exclusivo de Dinerox Pro'**
  String get profile_exportBackup_free;

  /// No description provided for @profile_importBackup.
  ///
  /// In es, this message translates to:
  /// **'Importar backup'**
  String get profile_importBackup;

  /// No description provided for @profile_importBackup_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Restaura tus datos desde un archivo .db'**
  String get profile_importBackup_subtitle;

  /// No description provided for @profile_info.
  ///
  /// In es, this message translates to:
  /// **'Info'**
  String get profile_info;

  /// No description provided for @profile_aboutDinerox.
  ///
  /// In es, this message translates to:
  /// **'Acerca de Dinerox'**
  String get profile_aboutDinerox;

  /// No description provided for @profile_aboutDinerox_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Versión, créditos y privacidad'**
  String get profile_aboutDinerox_subtitle;

  /// No description provided for @profile_academy.
  ///
  /// In es, this message translates to:
  /// **'Academia Dinerox'**
  String get profile_academy;

  /// No description provided for @profile_academy_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Aprende finanzas personales, mitos y podcasts'**
  String get profile_academy_subtitle;

  /// No description provided for @profile_importDialog_title.
  ///
  /// In es, this message translates to:
  /// **'Importar backup'**
  String get profile_importDialog_title;

  /// No description provided for @profile_importDialog_body.
  ///
  /// In es, this message translates to:
  /// **'Esto reemplazará todos tus datos actuales. Se guardará una copia de seguridad automática antes de importar.'**
  String get profile_importDialog_body;

  /// No description provided for @appearance_title.
  ///
  /// In es, this message translates to:
  /// **'Apariencia'**
  String get appearance_title;

  /// No description provided for @appearance_theme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get appearance_theme;

  /// No description provided for @appearance_theme_light.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get appearance_theme_light;

  /// No description provided for @appearance_theme_dark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get appearance_theme_dark;

  /// No description provided for @appearance_theme_system.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get appearance_theme_system;

  /// No description provided for @appearance_language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get appearance_language;

  /// No description provided for @appearance_language_spanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get appearance_language_spanish;

  /// No description provided for @appearance_language_english.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get appearance_language_english;

  /// No description provided for @appearance_currency.
  ///
  /// In es, this message translates to:
  /// **'Moneda'**
  String get appearance_currency;

  /// No description provided for @notifications_title.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notifications_title;

  /// No description provided for @notifications_nightReview.
  ///
  /// In es, this message translates to:
  /// **'Revisión nocturna'**
  String get notifications_nightReview;

  /// No description provided for @notifications_nightReview_enabled.
  ///
  /// In es, this message translates to:
  /// **'Revisión nocturna activada'**
  String get notifications_nightReview_enabled;

  /// No description provided for @notifications_nightReview_enabledSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cada noche te recordaremos repasar el día'**
  String get notifications_nightReview_enabledSubtitle;

  /// No description provided for @notifications_nightReview_disabled.
  ///
  /// In es, this message translates to:
  /// **'Desactivada'**
  String get notifications_nightReview_disabled;

  /// No description provided for @notifications_time.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get notifications_time;

  /// No description provided for @notifications_time_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Momento del recordatorio diario'**
  String get notifications_time_subtitle;

  /// No description provided for @notifications_howItWorks.
  ///
  /// In es, this message translates to:
  /// **'Cómo funciona'**
  String get notifications_howItWorks;

  /// No description provided for @notifications_info_notification.
  ///
  /// In es, this message translates to:
  /// **'A las {time} recibirás una notificación'**
  String notifications_info_notification(Object time);

  /// No description provided for @notifications_info_tap.
  ///
  /// In es, this message translates to:
  /// **'Toca la notificación para abrir la revisión'**
  String get notifications_info_tap;

  /// No description provided for @notifications_info_review.
  ///
  /// In es, this message translates to:
  /// **'Revisa, edita o añade los movimientos del día'**
  String get notifications_info_review;

  /// No description provided for @notifications_info_close.
  ///
  /// In es, this message translates to:
  /// **'Cierra el día para confirmar que todo está correcto'**
  String get notifications_info_close;

  /// No description provided for @notifications_permission_required.
  ///
  /// In es, this message translates to:
  /// **'Se requiere permiso de notificación para activar los recordatorios diarios.'**
  String get notifications_permission_required;

  /// No description provided for @notifications_schedule_error.
  ///
  /// In es, this message translates to:
  /// **'Error al programar el recordatorio.'**
  String get notifications_schedule_error;

  /// No description provided for @notifications_reschedule_error.
  ///
  /// In es, this message translates to:
  /// **'Error al reprogramar el recordatorio.'**
  String get notifications_reschedule_error;

  /// No description provided for @about_title.
  ///
  /// In es, this message translates to:
  /// **'Acerca de'**
  String get about_title;

  /// No description provided for @about_appName.
  ///
  /// In es, this message translates to:
  /// **'Dinerox'**
  String get about_appName;

  /// No description provided for @about_version.
  ///
  /// In es, this message translates to:
  /// **'v1.2.5'**
  String get about_version;

  /// No description provided for @about_tagline.
  ///
  /// In es, this message translates to:
  /// **'Gestor de finanzas personales manual.\nSin bancos, con conciencia.'**
  String get about_tagline;

  /// No description provided for @about_privacy_title.
  ///
  /// In es, this message translates to:
  /// **'Privacidad'**
  String get about_privacy_title;

  /// No description provided for @about_privacy_body.
  ///
  /// In es, this message translates to:
  /// **'Todos tus datos se guardan exclusivamente en tu dispositivo. No hay servidores. No hay terceros. Tú tienes el control total.'**
  String get about_privacy_body;

  /// No description provided for @about_philosophy_title.
  ///
  /// In es, this message translates to:
  /// **'Filosofía'**
  String get about_philosophy_title;

  /// No description provided for @about_philosophy_body.
  ///
  /// In es, this message translates to:
  /// **'Dinerox es un espejo manual de tu realidad financiera. Tú metes los datos, la app los organiza. La entrada manual genera consciencia financiera.'**
  String get about_philosophy_body;

  /// No description provided for @about_tech_title.
  ///
  /// In es, this message translates to:
  /// **'Tecnología'**
  String get about_tech_title;

  /// No description provided for @about_tech_body.
  ///
  /// In es, this message translates to:
  /// **'Hecho con Flutter · SQLite (drift) · Material Design 3 · DeepSeek'**
  String get about_tech_body;

  /// No description provided for @featureToggles_title.
  ///
  /// In es, this message translates to:
  /// **'Funcionalidades'**
  String get featureToggles_title;

  /// No description provided for @featureToggles_dashboard.
  ///
  /// In es, this message translates to:
  /// **'Pantalla de Inicio'**
  String get featureToggles_dashboard;

  /// No description provided for @featureToggles_dashboardPlanes.
  ///
  /// In es, this message translates to:
  /// **'Atajos de Planes'**
  String get featureToggles_dashboardPlanes;

  /// No description provided for @featureToggles_dashboardPlanesDesc.
  ///
  /// In es, this message translates to:
  /// **'Fila de tarjetas rápidas de Huchas, Deudas, etc.'**
  String get featureToggles_dashboardPlanesDesc;

  /// No description provided for @featureToggles_cashFlow.
  ///
  /// In es, this message translates to:
  /// **'Flujo de Caja'**
  String get featureToggles_cashFlow;

  /// No description provided for @featureToggles_cashFlowDesc.
  ///
  /// In es, this message translates to:
  /// **'Resumen mensual de ingresos y gastos'**
  String get featureToggles_cashFlowDesc;

  /// No description provided for @featureToggles_budget.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto general'**
  String get featureToggles_budget;

  /// No description provided for @featureToggles_budgetDesc.
  ///
  /// In es, this message translates to:
  /// **'Barra de progreso del presupuesto mensual'**
  String get featureToggles_budgetDesc;

  /// No description provided for @featureToggles_finnyInsight.
  ///
  /// In es, this message translates to:
  /// **'Insight de Finny'**
  String get featureToggles_finnyInsight;

  /// No description provided for @featureToggles_finnyInsightDesc.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta con análisis del asistente IA'**
  String get featureToggles_finnyInsightDesc;

  /// No description provided for @featureToggles_plans.
  ///
  /// In es, this message translates to:
  /// **'Pestaña Planes'**
  String get featureToggles_plans;

  /// No description provided for @featureToggles_jars.
  ///
  /// In es, this message translates to:
  /// **'Huchas'**
  String get featureToggles_jars;

  /// No description provided for @featureToggles_jarsDesc.
  ///
  /// In es, this message translates to:
  /// **'Objetivos de ahorro'**
  String get featureToggles_jarsDesc;

  /// No description provided for @featureToggles_debts.
  ///
  /// In es, this message translates to:
  /// **'Deudas'**
  String get featureToggles_debts;

  /// No description provided for @featureToggles_debtsDesc.
  ///
  /// In es, this message translates to:
  /// **'Seguimiento de deudas y pagos'**
  String get featureToggles_debtsDesc;

  /// No description provided for @featureToggles_budgets.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos'**
  String get featureToggles_budgets;

  /// No description provided for @featureToggles_budgetsDesc.
  ///
  /// In es, this message translates to:
  /// **'Límites de gasto por categoría'**
  String get featureToggles_budgetsDesc;

  /// No description provided for @featureToggles_recurring.
  ///
  /// In es, this message translates to:
  /// **'Recurrentes'**
  String get featureToggles_recurring;

  /// No description provided for @featureToggles_recurringDesc.
  ///
  /// In es, this message translates to:
  /// **'Movimientos que se repiten'**
  String get featureToggles_recurringDesc;

  /// No description provided for @featureToggles_footer.
  ///
  /// In es, this message translates to:
  /// **'Desactivar una funcionalidad solo la oculta de la interfaz. Tus datos se conservan intactos.'**
  String get featureToggles_footer;

  /// No description provided for @apiKey_title.
  ///
  /// In es, this message translates to:
  /// **'Asesor IA Finny'**
  String get apiKey_title;

  /// No description provided for @apiKey_finnyName.
  ///
  /// In es, this message translates to:
  /// **'Finny'**
  String get apiKey_finnyName;

  /// No description provided for @apiKey_status_configured.
  ///
  /// In es, this message translates to:
  /// **'✓ Configurado'**
  String get apiKey_status_configured;

  /// No description provided for @apiKey_status_notConfigured.
  ///
  /// In es, this message translates to:
  /// **'⚠ No configurado'**
  String get apiKey_status_notConfigured;

  /// No description provided for @apiKey_label.
  ///
  /// In es, this message translates to:
  /// **'API Key de DeepSeek'**
  String get apiKey_label;

  /// No description provided for @apiKey_hint.
  ///
  /// In es, this message translates to:
  /// **'sk-...'**
  String get apiKey_hint;

  /// No description provided for @apiKey_info.
  ///
  /// In es, this message translates to:
  /// **'Finny usará DeepSeek como motor de IA. Necesitas tu propia API key de DeepSeek para usarlo.\n\nSin una API key configurada, Finny no funciona y ningún dato se envía a DeepSeek.\n\nPuedes obtener tu API key en: platform.deepseek.com'**
  String get apiKey_info;

  /// No description provided for @apiKey_saveButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar API key'**
  String get apiKey_saveButton;

  /// No description provided for @apiKey_deleteButton.
  ///
  /// In es, this message translates to:
  /// **'Eliminar API key'**
  String get apiKey_deleteButton;

  /// No description provided for @apiKey_privacyNote.
  ///
  /// In es, this message translates to:
  /// **'Finny usa DeepSeek como motor de IA. Tus datos financieros se envían a DeepSeek solo cuando escribes un mensaje. Sin API key ni mensajes tuyos, no se transmite nada.'**
  String get apiKey_privacyNote;

  /// No description provided for @apiKey_saved.
  ///
  /// In es, this message translates to:
  /// **'API key guardada'**
  String get apiKey_saved;

  /// No description provided for @onboarding_appName.
  ///
  /// In es, this message translates to:
  /// **'Dinerox'**
  String get onboarding_appName;

  /// No description provided for @onboarding_welcomeTagline.
  ///
  /// In es, this message translates to:
  /// **'Toma el control de tu dinero.\nSin conectar bancos. Sin complicaciones.'**
  String get onboarding_welcomeTagline;

  /// No description provided for @onboarding_start.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get onboarding_start;

  /// No description provided for @onboarding_accountQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde tienes tu dinero ahora?'**
  String get onboarding_accountQuestion;

  /// No description provided for @onboarding_accountSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera cuenta para empezar.'**
  String get onboarding_accountSubtitle;

  /// No description provided for @onboarding_accountNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la cuenta'**
  String get onboarding_accountNameLabel;

  /// No description provided for @onboarding_accountNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Trade Republic, Efectivo…'**
  String get onboarding_accountNameHint;

  /// No description provided for @onboarding_accountNameValidation.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para la cuenta'**
  String get onboarding_accountNameValidation;

  /// No description provided for @onboarding_accountIconLabel.
  ///
  /// In es, this message translates to:
  /// **'Elige un icono'**
  String get onboarding_accountIconLabel;

  /// No description provided for @onboarding_accountBalanceLabel.
  ///
  /// In es, this message translates to:
  /// **'Saldo actual'**
  String get onboarding_accountBalanceLabel;

  /// No description provided for @onboarding_accountBalanceHint.
  ///
  /// In es, this message translates to:
  /// **'ej: 1500,00'**
  String get onboarding_accountBalanceHint;

  /// No description provided for @onboarding_accountBalanceValidation.
  ///
  /// In es, this message translates to:
  /// **'Importe no válido'**
  String get onboarding_accountBalanceValidation;

  /// No description provided for @onboarding_continue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get onboarding_continue;

  /// No description provided for @onboarding_readyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todo listo'**
  String get onboarding_readyTitle;

  /// No description provided for @onboarding_readySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cada noche a las {time} te recordaremos repasar el día.'**
  String onboarding_readySubtitle(Object time);

  /// No description provided for @onboarding_startUsing.
  ///
  /// In es, this message translates to:
  /// **'Empezar a usar Dinerox'**
  String get onboarding_startUsing;

  /// No description provided for @nightReview_title_today.
  ///
  /// In es, this message translates to:
  /// **'Revisión del día'**
  String get nightReview_title_today;

  /// No description provided for @nightReview_title_pending.
  ///
  /// In es, this message translates to:
  /// **'Revisión pendiente'**
  String get nightReview_title_pending;

  /// No description provided for @nightReview_spent.
  ///
  /// In es, this message translates to:
  /// **'Gastado'**
  String get nightReview_spent;

  /// No description provided for @nightReview_income.
  ///
  /// In es, this message translates to:
  /// **'Ingresado'**
  String get nightReview_income;

  /// No description provided for @nightReview_closingBalance.
  ///
  /// In es, this message translates to:
  /// **'Saldo al cerrar el día'**
  String get nightReview_closingBalance;

  /// No description provided for @nightReview_addMovement_empty.
  ///
  /// In es, this message translates to:
  /// **'Añadir movimiento'**
  String get nightReview_addMovement_empty;

  /// No description provided for @nightReview_addMovement_missing.
  ///
  /// In es, this message translates to:
  /// **'Añadir movimiento que falta'**
  String get nightReview_addMovement_missing;

  /// No description provided for @nightReview_closeDay_empty.
  ///
  /// In es, this message translates to:
  /// **'Día tranquilo, cerrar'**
  String get nightReview_closeDay_empty;

  /// No description provided for @nightReview_closeDay.
  ///
  /// In es, this message translates to:
  /// **'Cerrar el día'**
  String get nightReview_closeDay;

  /// No description provided for @nightReview_empty_noMovements.
  ///
  /// In es, this message translates to:
  /// **'Hoy no has registrado movimientos.'**
  String get nightReview_empty_noMovements;

  /// No description provided for @nightReview_empty_forgotten.
  ///
  /// In es, this message translates to:
  /// **'¿Te has olvidado de algo, o ha sido un día tranquilo?'**
  String get nightReview_empty_forgotten;

  /// No description provided for @nightReview_movementsCount.
  ///
  /// In es, this message translates to:
  /// **'Hoy has registrado {count} movimientos'**
  String nightReview_movementsCount(Object count);

  /// No description provided for @nightReview_chip_reviewed.
  ///
  /// In es, this message translates to:
  /// **'✓ Revisado'**
  String get nightReview_chip_reviewed;

  /// No description provided for @nightReview_chip_correct.
  ///
  /// In es, this message translates to:
  /// **'✓ Correcto'**
  String get nightReview_chip_correct;

  /// No description provided for @nightReview_chip_edit.
  ///
  /// In es, this message translates to:
  /// **'✏️ Editar'**
  String get nightReview_chip_edit;

  /// No description provided for @nightReview_chip_delete.
  ///
  /// In es, this message translates to:
  /// **'🗑️ Borrar'**
  String get nightReview_chip_delete;

  /// No description provided for @nightReview_finnySays.
  ///
  /// In es, this message translates to:
  /// **'Finny dice'**
  String get nightReview_finnySays;

  /// No description provided for @nightReview_deleteDialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar movimiento'**
  String get nightReview_deleteDialog_title;

  /// No description provided for @nightReview_deleteDialog_body.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar este movimiento?'**
  String get nightReview_deleteDialog_body;

  /// No description provided for @chat_title.
  ///
  /// In es, this message translates to:
  /// **'Finny'**
  String get chat_title;

  /// No description provided for @chat_sessionsTooltip.
  ///
  /// In es, this message translates to:
  /// **'Conversaciones'**
  String get chat_sessionsTooltip;

  /// No description provided for @chat_emptyState_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Pregúntame sobre tus gastos, huchas o cualquier cosa sobre tus finanzas.'**
  String get chat_emptyState_subtitle;

  /// No description provided for @chat_suggestion_monthly.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo voy este mes?'**
  String get chat_suggestion_monthly;

  /// No description provided for @chat_suggestion_topSpending.
  ///
  /// In es, this message translates to:
  /// **'¿En qué gasto más?'**
  String get chat_suggestion_topSpending;

  /// No description provided for @chat_suggestion_jars.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo van mis huchas?'**
  String get chat_suggestion_jars;

  /// No description provided for @chat_suggestion_advice.
  ///
  /// In es, this message translates to:
  /// **'Dame un consejo'**
  String get chat_suggestion_advice;

  /// No description provided for @chat_error_noResponse.
  ///
  /// In es, this message translates to:
  /// **'[Error: No se pudo obtener respuesta.]'**
  String get chat_error_noResponse;

  /// No description provided for @chat_error_connection.
  ///
  /// In es, this message translates to:
  /// **'[Error: No se pudo conectar con DeepSeek.]'**
  String get chat_error_connection;

  /// No description provided for @chat_error_loading.
  ///
  /// In es, this message translates to:
  /// **'Error al cargar mensajes'**
  String get chat_error_loading;

  /// No description provided for @chat_input_hint.
  ///
  /// In es, this message translates to:
  /// **'Pregúntale a Finny...'**
  String get chat_input_hint;

  /// No description provided for @chat_input_thinking.
  ///
  /// In es, this message translates to:
  /// **'Finny está pensando...'**
  String get chat_input_thinking;

  /// No description provided for @chat_send_tooltip.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get chat_send_tooltip;

  /// No description provided for @chat_openChat_tooltip.
  ///
  /// In es, this message translates to:
  /// **'Abrir chat'**
  String get chat_openChat_tooltip;

  /// No description provided for @sessionDrawer_title.
  ///
  /// In es, this message translates to:
  /// **'Finny'**
  String get sessionDrawer_title;

  /// No description provided for @sessionDrawer_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Asesor IA'**
  String get sessionDrawer_subtitle;

  /// No description provided for @sessionDrawer_newSession.
  ///
  /// In es, this message translates to:
  /// **'Nueva conversación'**
  String get sessionDrawer_newSession;

  /// No description provided for @sessionDrawer_empty.
  ///
  /// In es, this message translates to:
  /// **'No hay conversaciones'**
  String get sessionDrawer_empty;

  /// No description provided for @sessionDrawer_footer.
  ///
  /// In es, this message translates to:
  /// **'Tus datos se procesan con DeepSeek'**
  String get sessionDrawer_footer;

  /// No description provided for @sessionDrawer_deleteDialog_title.
  ///
  /// In es, this message translates to:
  /// **'Eliminar conversación'**
  String get sessionDrawer_deleteDialog_title;

  /// No description provided for @sessionDrawer_deleteDialog_body.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar \"{title}\"?'**
  String sessionDrawer_deleteDialog_body(Object title);

  /// No description provided for @sessionDrawer_defaultTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva conversación'**
  String get sessionDrawer_defaultTitle;

  /// No description provided for @finnyOnboarding_title.
  ///
  /// In es, this message translates to:
  /// **'Conociendo a Finny'**
  String get finnyOnboarding_title;

  /// No description provided for @finnyOnboarding_intro.
  ///
  /// In es, this message translates to:
  /// **'¡Hola! Soy Finny 🐬\n\nAntes de empezar a ayudarte con tus finanzas, me gustaría conocerte un poco mejor.'**
  String get finnyOnboarding_intro;

  /// No description provided for @finnyOnboarding_nameQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te llamas?'**
  String get finnyOnboarding_nameQuestion;

  /// No description provided for @finnyOnboarding_nameHint.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get finnyOnboarding_nameHint;

  /// No description provided for @finnyOnboarding_occupationQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿A qué te dedicas?'**
  String get finnyOnboarding_occupationQuestion;

  /// No description provided for @finnyOnboarding_occupationHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Ingeniero, estudiante, autónomo...'**
  String get finnyOnboarding_occupationHint;

  /// No description provided for @finnyOnboarding_incomeQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Cuál es tu ingreso mensual aproximado?\n\nPuedes dejarlo en blanco si prefieres no decirlo.'**
  String get finnyOnboarding_incomeQuestion;

  /// No description provided for @finnyOnboarding_incomeHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: 2500'**
  String get finnyOnboarding_incomeHint;

  /// No description provided for @finnyOnboarding_incomeSuffix.
  ///
  /// In es, this message translates to:
  /// **'€'**
  String get finnyOnboarding_incomeSuffix;

  /// No description provided for @finnyOnboarding_personalityQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo quieres que sea mi personalidad?'**
  String get finnyOnboarding_personalityQuestion;

  /// No description provided for @finnyOnboarding_personalityDirect.
  ///
  /// In es, this message translates to:
  /// **'Directo'**
  String get finnyOnboarding_personalityDirect;

  /// No description provided for @finnyOnboarding_personalityDirectDesc.
  ///
  /// In es, this message translates to:
  /// **'Voy al grano, sin rodeos.'**
  String get finnyOnboarding_personalityDirectDesc;

  /// No description provided for @finnyOnboarding_personalityWarm.
  ///
  /// In es, this message translates to:
  /// **'Cálido'**
  String get finnyOnboarding_personalityWarm;

  /// No description provided for @finnyOnboarding_personalityWarmDesc.
  ///
  /// In es, this message translates to:
  /// **'Cercano, alentador y positivo.'**
  String get finnyOnboarding_personalityWarmDesc;

  /// No description provided for @finnyOnboarding_personalityAnalytical.
  ///
  /// In es, this message translates to:
  /// **'Analítico'**
  String get finnyOnboarding_personalityAnalytical;

  /// No description provided for @finnyOnboarding_personalityAnalyticalDesc.
  ///
  /// In es, this message translates to:
  /// **'Detallado, con datos y cifras.'**
  String get finnyOnboarding_personalityAnalyticalDesc;

  /// No description provided for @finnyOnboarding_personalityMotivational.
  ///
  /// In es, this message translates to:
  /// **'Motivador'**
  String get finnyOnboarding_personalityMotivational;

  /// No description provided for @finnyOnboarding_personalityMotivationalDesc.
  ///
  /// In es, this message translates to:
  /// **'Enérgico, te empujo a mejorar.'**
  String get finnyOnboarding_personalityMotivationalDesc;

  /// No description provided for @finnyOnboarding_goalQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Tienes algún objetivo financiero?\n\nEj: ahorrar para un viaje, comprar una casa, jubilarte pronto...'**
  String get finnyOnboarding_goalQuestion;

  /// No description provided for @finnyOnboarding_goalHint.
  ///
  /// In es, this message translates to:
  /// **'Tu objetivo (opcional)'**
  String get finnyOnboarding_goalHint;

  /// No description provided for @finnyOnboarding_concernQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Hay algo que te preocupe de tus finanzas?\n\nAsí podré prestar especial atención a ello.'**
  String get finnyOnboarding_concernQuestion;

  /// No description provided for @finnyOnboarding_concernHint.
  ///
  /// In es, this message translates to:
  /// **'Tu preocupación (opcional)'**
  String get finnyOnboarding_concernHint;

  /// No description provided for @finnyOnboarding_done.
  ///
  /// In es, this message translates to:
  /// **'¡Perfecto! Ya te conozco mucho mejor.\n\nA partir de ahora, voy a personalizar mis respuestas para ti. ¿Empezamos?'**
  String get finnyOnboarding_done;

  /// No description provided for @finnyOnboarding_letsGo.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get finnyOnboarding_letsGo;

  /// No description provided for @finnyOnboarding_next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get finnyOnboarding_next;

  /// No description provided for @upgrade_title.
  ///
  /// In es, this message translates to:
  /// **'Dinerox Pro'**
  String get upgrade_title;

  /// No description provided for @upgrade_tagline.
  ///
  /// In es, this message translates to:
  /// **'Paga una vez. Usa para siempre.'**
  String get upgrade_tagline;

  /// No description provided for @upgrade_price.
  ///
  /// In es, this message translates to:
  /// **'9,99 €'**
  String get upgrade_price;

  /// No description provided for @upgrade_oneTime.
  ///
  /// In es, this message translates to:
  /// **'Pago único'**
  String get upgrade_oneTime;

  /// No description provided for @upgrade_noSubscriptions.
  ///
  /// In es, this message translates to:
  /// **'Sin suscripciones'**
  String get upgrade_noSubscriptions;

  /// No description provided for @upgrade_proFeatures.
  ///
  /// In es, this message translates to:
  /// **'Lo que obtienes con Pro'**
  String get upgrade_proFeatures;

  /// No description provided for @upgrade_feature_accounts.
  ///
  /// In es, this message translates to:
  /// **'Cuentas bancarias ilimitadas'**
  String get upgrade_feature_accounts;

  /// No description provided for @upgrade_feature_accountsDesc.
  ///
  /// In es, this message translates to:
  /// **'Gratis: solo 1'**
  String get upgrade_feature_accountsDesc;

  /// No description provided for @upgrade_feature_jars.
  ///
  /// In es, this message translates to:
  /// **'Huchas ilimitadas'**
  String get upgrade_feature_jars;

  /// No description provided for @upgrade_feature_jarsDesc.
  ///
  /// In es, this message translates to:
  /// **'Gratis: hasta 3'**
  String get upgrade_feature_jarsDesc;

  /// No description provided for @upgrade_feature_categories.
  ///
  /// In es, this message translates to:
  /// **'Categorías personalizadas ilimitadas'**
  String get upgrade_feature_categories;

  /// No description provided for @upgrade_feature_categoriesDesc.
  ///
  /// In es, this message translates to:
  /// **'Gratis: 10 por defecto'**
  String get upgrade_feature_categoriesDesc;

  /// No description provided for @upgrade_feature_stats.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas avanzadas'**
  String get upgrade_feature_stats;

  /// No description provided for @upgrade_feature_statsDesc.
  ///
  /// In es, this message translates to:
  /// **'Net worth, gastos por categoría'**
  String get upgrade_feature_statsDesc;

  /// No description provided for @upgrade_feature_budgets.
  ///
  /// In es, this message translates to:
  /// **'Presupuestos mensuales'**
  String get upgrade_feature_budgets;

  /// No description provided for @upgrade_feature_budgetsDesc.
  ///
  /// In es, this message translates to:
  /// **'Controla tus gastos por categoría'**
  String get upgrade_feature_budgetsDesc;

  /// No description provided for @upgrade_feature_recurring.
  ///
  /// In es, this message translates to:
  /// **'Movimientos recurrentes'**
  String get upgrade_feature_recurring;

  /// No description provided for @upgrade_feature_recurringDesc.
  ///
  /// In es, this message translates to:
  /// **'Automatiza ingresos y gastos fijos'**
  String get upgrade_feature_recurringDesc;

  /// No description provided for @upgrade_feature_finny.
  ///
  /// In es, this message translates to:
  /// **'Asistente IA Finny'**
  String get upgrade_feature_finny;

  /// No description provided for @upgrade_feature_finnyDesc.
  ///
  /// In es, this message translates to:
  /// **'Requiere API key propia de DeepSeek. Tus datos nunca se envían sin tu acción.'**
  String get upgrade_feature_finnyDesc;

  /// No description provided for @upgrade_feature_finnyApiNote.
  ///
  /// In es, this message translates to:
  /// **'💡 Finny necesita una API key de DeepSeek (platform.deepseek.com). Sin ella, Finny no funciona. Tus datos solo se envían a DeepSeek cuando escribes un mensaje.'**
  String get upgrade_feature_finnyApiNote;

  /// No description provided for @upgrade_feature_csv.
  ///
  /// In es, this message translates to:
  /// **'Exportación CSV'**
  String get upgrade_feature_csv;

  /// No description provided for @upgrade_feature_csvDesc.
  ///
  /// In es, this message translates to:
  /// **'Lleva tus datos donde quieras'**
  String get upgrade_feature_csvDesc;

  /// No description provided for @upgrade_feature_podcasts.
  ///
  /// In es, this message translates to:
  /// **'Podcasts Exclusivos'**
  String get upgrade_feature_podcasts;

  /// No description provided for @upgrade_feature_podcastsDesc.
  ///
  /// In es, this message translates to:
  /// **'Escucha audio-artículos sobre inversión, inflación y mentalidad financiera'**
  String get upgrade_feature_podcastsDesc;

  /// No description provided for @upgrade_feature_tools.
  ///
  /// In es, this message translates to:
  /// **'Simuladores Avanzados'**
  String get upgrade_feature_tools;

  /// No description provided for @upgrade_feature_toolsDesc.
  ///
  /// In es, this message translates to:
  /// **'Interés compuesto, Inflación y simulador de ahorro extra'**
  String get upgrade_feature_toolsDesc;

  /// No description provided for @upgrade_alwaysFree.
  ///
  /// In es, this message translates to:
  /// **'Lo que siempre tendrás'**
  String get upgrade_alwaysFree;

  /// No description provided for @upgrade_free_private.
  ///
  /// In es, this message translates to:
  /// **'100% privado'**
  String get upgrade_free_private;

  /// No description provided for @upgrade_free_privateDesc.
  ///
  /// In es, this message translates to:
  /// **'Tus datos nunca salen del dispositivo'**
  String get upgrade_free_privateDesc;

  /// No description provided for @upgrade_free_noAds.
  ///
  /// In es, this message translates to:
  /// **'Sin anuncios'**
  String get upgrade_free_noAds;

  /// No description provided for @upgrade_free_noAdsDesc.
  ///
  /// In es, this message translates to:
  /// **'Ni en la versión gratuita'**
  String get upgrade_free_noAdsDesc;

  /// No description provided for @upgrade_free_nightReview.
  ///
  /// In es, this message translates to:
  /// **'Revisión nocturna completa'**
  String get upgrade_free_nightReview;

  /// No description provided for @upgrade_free_nightReviewDesc.
  ///
  /// In es, this message translates to:
  /// **'En ambas versiones'**
  String get upgrade_free_nightReviewDesc;

  /// No description provided for @upgrade_buyButton.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear Pro por 9,99 €'**
  String get upgrade_buyButton;

  /// No description provided for @upgrade_processing.
  ///
  /// In es, this message translates to:
  /// **'Procesando...'**
  String get upgrade_processing;

  /// No description provided for @upgrade_restore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar compra'**
  String get upgrade_restore;

  /// No description provided for @upgrade_dialog_exclusive.
  ///
  /// In es, this message translates to:
  /// **'Esta funcionalidad es exclusiva de Dinerox Pro.'**
  String get upgrade_dialog_exclusive;

  /// No description provided for @upgrade_dialog_priceNote.
  ///
  /// In es, this message translates to:
  /// **'Pago único de 9,99 €. Para siempre.'**
  String get upgrade_dialog_priceNote;

  /// No description provided for @upgrade_dialog_unlock.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear Pro'**
  String get upgrade_dialog_unlock;

  /// No description provided for @numpad_clear.
  ///
  /// In es, this message translates to:
  /// **'C'**
  String get numpad_clear;

  /// No description provided for @numpad_backspace.
  ///
  /// In es, this message translates to:
  /// **'⌫'**
  String get numpad_backspace;

  /// No description provided for @movement_deleted_snackbar.
  ///
  /// In es, this message translates to:
  /// **'Movimiento eliminado'**
  String get movement_deleted_snackbar;

  /// No description provided for @movement_duplicated_snackbar.
  ///
  /// In es, this message translates to:
  /// **'Movimiento duplicado'**
  String get movement_duplicated_snackbar;

  /// No description provided for @movement_duplicate_error.
  ///
  /// In es, this message translates to:
  /// **'Error al duplicar: {error}'**
  String movement_duplicate_error(Object error);

  /// No description provided for @common_undo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get common_undo;

  /// No description provided for @movement_action_duplicate.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get movement_action_duplicate;

  /// No description provided for @movement_action_delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get movement_action_delete;

  /// No description provided for @onboarding_accountNameHelper.
  ///
  /// In es, this message translates to:
  /// **'No pongas tu nombre personal. Pon dónde está el dinero (ej: Banco, Efectivo, Tarjeta)'**
  String get onboarding_accountNameHelper;

  /// No description provided for @onboarding_proWelcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Tu cuenta gratuita está lista!'**
  String get onboarding_proWelcomeTitle;

  /// No description provided for @onboarding_proWelcomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Dinerox es gratis para siempre. Puedes gestionar tu dinero de forma manual y básica de manera ilimitada. Si lo deseas, puedes ampliar a la versión Pro con un pago único para herramientas avanzadas.'**
  String get onboarding_proWelcomeSubtitle;

  /// No description provided for @onboarding_proFreeButton.
  ///
  /// In es, this message translates to:
  /// **'Comenzar con la versión gratuita'**
  String get onboarding_proFreeButton;

  /// No description provided for @onboarding_proBuyButton.
  ///
  /// In es, this message translates to:
  /// **'Mejorar a Dinerox Pro'**
  String get onboarding_proBuyButton;

  /// No description provided for @tutorial_step1_title.
  ///
  /// In es, this message translates to:
  /// **'¡Bienvenido a Dinerox!'**
  String get tutorial_step1_title;

  /// No description provided for @tutorial_step1_desc.
  ///
  /// In es, this message translates to:
  /// **'Este breve recorrido te enseñará a dominar tus finanzas de forma manual y sin complicaciones. ¡Vamos allá!'**
  String get tutorial_step1_desc;

  /// No description provided for @tutorial_step2_title.
  ///
  /// In es, this message translates to:
  /// **'Inicio y Disponible'**
  String get tutorial_step2_title;

  /// No description provided for @tutorial_step2_desc.
  ///
  /// In es, this message translates to:
  /// **'Aquí verás tu dinero disponible y el flujo de caja del mes. \'Disponible\' es tu saldo total menos lo reservado para metas en tus Huchas.'**
  String get tutorial_step2_desc;

  /// No description provided for @tutorial_step3_title.
  ///
  /// In es, this message translates to:
  /// **'Planes y Metas'**
  String get tutorial_step3_title;

  /// No description provided for @tutorial_step3_desc.
  ///
  /// In es, this message translates to:
  /// **'En esta sección puedes gestionar tus Huchas (para ahorrar con objetivos), tus Deudas (lo que debes o te deben) y Presupuestos.'**
  String get tutorial_step3_desc;

  /// No description provided for @tutorial_step4_title.
  ///
  /// In es, this message translates to:
  /// **'Registrar un Movimiento'**
  String get tutorial_step4_title;

  /// No description provided for @tutorial_step4_desc.
  ///
  /// In es, this message translates to:
  /// **'Usa este botón para registrar gastos, ingresos o transferencias en 3 segundos. ¡Mantenerlo al día es la clave!'**
  String get tutorial_step4_desc;

  /// No description provided for @tutorial_step5_title.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas y Buscador'**
  String get tutorial_step5_title;

  /// No description provided for @tutorial_step5_desc.
  ///
  /// In es, this message translates to:
  /// **'Analiza en qué gastas con gráficos interactivos y busca transacciones antiguas con filtros avanzados (exclusivo Pro).'**
  String get tutorial_step5_desc;

  /// No description provided for @tutorial_step6_title.
  ///
  /// In es, this message translates to:
  /// **'Ajustes y Personalización'**
  String get tutorial_step6_title;

  /// No description provided for @tutorial_step6_desc.
  ///
  /// In es, this message translates to:
  /// **'Desde tu Perfil gestiona tus Cuentas, Categorías y Backups. Configura la Revisión Nocturna para no olvidar ningún gasto y usa las Funcionalidades para activar/desactivar secciones de la app.'**
  String get tutorial_step6_desc;

  /// No description provided for @tutorial_step7_title.
  ///
  /// In es, this message translates to:
  /// **'Finny, tu Asesor IA'**
  String get tutorial_step7_title;

  /// No description provided for @tutorial_step7_desc.
  ///
  /// In es, this message translates to:
  /// **'Finny está listo para responder tus preguntas y darte consejos personalizados (exclusivo Pro). Puedes configurar tu API key de DeepSeek aquí o hablarle desde el chat.'**
  String get tutorial_step7_desc;

  /// No description provided for @tutorial_next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get tutorial_next;

  /// No description provided for @tutorial_skip.
  ///
  /// In es, this message translates to:
  /// **'Saltar tutorial'**
  String get tutorial_skip;

  /// No description provided for @tutorial_finish.
  ///
  /// In es, this message translates to:
  /// **'¡Empezar!'**
  String get tutorial_finish;

  /// No description provided for @onboarding_restore_title.
  ///
  /// In es, this message translates to:
  /// **'¿Tienes una copia de seguridad?'**
  String get onboarding_restore_title;

  /// No description provided for @onboarding_restore_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Si ya has usado Dinerox y tienes una copia de seguridad (.db), puedes restaurarla aquí para recuperar todos tus datos.'**
  String get onboarding_restore_subtitle;

  /// No description provided for @onboarding_restore_button.
  ///
  /// In es, this message translates to:
  /// **'Restaurar copia de seguridad'**
  String get onboarding_restore_button;

  /// No description provided for @onboarding_restore_skip.
  ///
  /// In es, this message translates to:
  /// **'Empezar de cero'**
  String get onboarding_restore_skip;

  /// No description provided for @onboarding_restore_success.
  ///
  /// In es, this message translates to:
  /// **'Backup restaurado correctamente'**
  String get onboarding_restore_success;

  /// No description provided for @onboarding_t1_title.
  ///
  /// In es, this message translates to:
  /// **'¿Sabes exactamente en qué gastas tu dinero cada mes?'**
  String get onboarding_t1_title;

  /// No description provided for @onboarding_t1_p1.
  ///
  /// In es, this message translates to:
  /// **'La mayoría de la gente no lo sabe.'**
  String get onboarding_t1_p1;

  /// No description provided for @onboarding_t1_p2.
  ///
  /// In es, this message translates to:
  /// **'Y eso les cuesta cientos de euros al año sin darse cuenta.'**
  String get onboarding_t1_p2;

  /// No description provided for @onboarding_t1_p3.
  ///
  /// In es, this message translates to:
  /// **'Dinerox te ayuda a cambiar eso.'**
  String get onboarding_t1_p3;

  /// No description provided for @onboarding_t1_button.
  ///
  /// In es, this message translates to:
  /// **'Descubre cómo →'**
  String get onboarding_t1_button;

  /// No description provided for @onboarding_t2_title.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué no conectamos tu banco?'**
  String get onboarding_t2_title;

  /// No description provided for @onboarding_t2_bullet_intro.
  ///
  /// In es, this message translates to:
  /// **'Cuando metes cada gasto a mano, algo cambia en tu mente:'**
  String get onboarding_t2_bullet_intro;

  /// No description provided for @onboarding_t2_bullet1.
  ///
  /// In es, this message translates to:
  /// **'Te haces consciente de cada euro que gastas.'**
  String get onboarding_t2_bullet1;

  /// No description provided for @onboarding_t2_bullet2.
  ///
  /// In es, this message translates to:
  /// **'Piensas dos veces antes de gastar por impulso.'**
  String get onboarding_t2_bullet2;

  /// No description provided for @onboarding_t2_bullet3.
  ///
  /// In es, this message translates to:
  /// **'Sabes exactamente dónde va tu dinero.'**
  String get onboarding_t2_bullet3;

  /// No description provided for @onboarding_t2_bullet_outro.
  ///
  /// In es, this message translates to:
  /// **'Otras aplicaciones premium de finanzas funcionan exactamente así. Y funciona.'**
  String get onboarding_t2_bullet_outro;

  /// No description provided for @onboarding_t3_title.
  ///
  /// In es, this message translates to:
  /// **'Tu dinero tiene dos caras'**
  String get onboarding_t3_title;

  /// No description provided for @onboarding_t3_where_title.
  ///
  /// In es, this message translates to:
  /// **'DÓNDE ESTÁ (Cuentas)'**
  String get onboarding_t3_where_title;

  /// No description provided for @onboarding_t3_where_desc.
  ///
  /// In es, this message translates to:
  /// **'Es la ubicación física de tu dinero: tu banco, tu cartera o efectivo.'**
  String get onboarding_t3_where_desc;

  /// No description provided for @onboarding_t3_why_title.
  ///
  /// In es, this message translates to:
  /// **'PARA QUÉ ES (Huchas)'**
  String get onboarding_t3_why_title;

  /// No description provided for @onboarding_t3_why_desc.
  ///
  /// In es, this message translates to:
  /// **'Es el propósito de ese dinero: vacaciones, fondo de emergencia o disponible.'**
  String get onboarding_t3_why_desc;

  /// No description provided for @onboarding_t3_outro.
  ///
  /// In es, this message translates to:
  /// **'Los totales de Cuentas y Huchas SIEMPRE coinciden. Mismo dinero, dos puntos de vista.'**
  String get onboarding_t3_outro;

  /// No description provided for @onboarding_t4_title.
  ///
  /// In es, this message translates to:
  /// **'Veamos cómo funciona'**
  String get onboarding_t4_title;

  /// No description provided for @onboarding_t4_desc.
  ///
  /// In es, this message translates to:
  /// **'Imagina que tienes 1.500 € en tu cuenta y compras un café. Toca el botón para registrarlo:'**
  String get onboarding_t4_desc;

  /// No description provided for @onboarding_t4_btn_register.
  ///
  /// In es, this message translates to:
  /// **'Registrar un café de 2,00 €'**
  String get onboarding_t4_btn_register;

  /// No description provided for @onboarding_t4_success.
  ///
  /// In es, this message translates to:
  /// **'¡Así de fácil! Tu saldo disponible baja a 1.498,00 € y se crea el gasto al instante.'**
  String get onboarding_t4_success;

  /// No description provided for @onboarding_t5_intro_finny.
  ///
  /// In es, this message translates to:
  /// **'¡Hola! Soy Finny, tu asesor. ¿Dónde tienes tu dinero principal? Puede ser tu banco principal, una tarjeta o efectivo.'**
  String get onboarding_t5_intro_finny;

  /// No description provided for @onboarding_t5_balance_tip.
  ///
  /// In es, this message translates to:
  /// **'💡 No tiene que ser exacto al céntimo. Podrás ajustarlo más tarde en cualquier momento.'**
  String get onboarding_t5_balance_tip;

  /// No description provided for @onboarding_t5_btn_create.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta y continuar →'**
  String get onboarding_t5_btn_create;

  /// No description provided for @onboarding_t6_title.
  ///
  /// In es, this message translates to:
  /// **'El secreto de Dinerox: El ritual'**
  String get onboarding_t6_title;

  /// No description provided for @onboarding_t6_desc.
  ///
  /// In es, this message translates to:
  /// **'Cada noche a las 21:00, te enviaré una notificación breve para repasar el día.'**
  String get onboarding_t6_desc;

  /// No description provided for @onboarding_t6_p1.
  ///
  /// In es, this message translates to:
  /// **'Te llevará menos de 30 segundos verificar tus gastos.'**
  String get onboarding_t6_p1;

  /// No description provided for @onboarding_t6_p2.
  ///
  /// In es, this message translates to:
  /// **'Este ritual diario es lo que realmente crea el hábito y cambia tu salud financiera.'**
  String get onboarding_t6_p2;

  /// No description provided for @onboarding_t6_notif_title.
  ///
  /// In es, this message translates to:
  /// **'Revisión nocturna 🌙'**
  String get onboarding_t6_notif_title;

  /// No description provided for @onboarding_t6_notif_body.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches. ¿Repasamos el día de hoy?'**
  String get onboarding_t6_notif_body;

  /// No description provided for @onboarding_t7_title.
  ///
  /// In es, this message translates to:
  /// **'Y eso es solo el principio...'**
  String get onboarding_t7_title;

  /// No description provided for @onboarding_t7_jars_title.
  ///
  /// In es, this message translates to:
  /// **'🏦 Huchas mentales'**
  String get onboarding_t7_jars_title;

  /// No description provided for @onboarding_t7_jars_desc.
  ///
  /// In es, this message translates to:
  /// **'Reserva dinero para tus metas sin moverlo de tu banco.'**
  String get onboarding_t7_jars_desc;

  /// No description provided for @onboarding_t7_stats_title.
  ///
  /// In es, this message translates to:
  /// **'📊 Estadísticas (PRO)'**
  String get onboarding_t7_stats_title;

  /// No description provided for @onboarding_t7_stats_desc.
  ///
  /// In es, this message translates to:
  /// **'Gráficos detallados de evolución y reparto por categoría.'**
  String get onboarding_t7_stats_desc;

  /// No description provided for @onboarding_t7_budgets_title.
  ///
  /// In es, this message translates to:
  /// **'💰 Presupuestos (PRO)'**
  String get onboarding_t7_budgets_title;

  /// No description provided for @onboarding_t7_budgets_desc.
  ///
  /// In es, this message translates to:
  /// **'Establece límites de gasto mensuales por categoría.'**
  String get onboarding_t7_budgets_desc;

  /// No description provided for @onboarding_t7_finny_title.
  ///
  /// In es, this message translates to:
  /// **'🤖 Asesor IA Finny (PRO)'**
  String get onboarding_t7_finny_title;

  /// No description provided for @onboarding_t7_finny_desc.
  ///
  /// In es, this message translates to:
  /// **'Tu propio coach financiero disponible 24/7.'**
  String get onboarding_t7_finny_desc;

  /// No description provided for @onboarding_t7_recurring_title.
  ///
  /// In es, this message translates to:
  /// **'🔄 Recurrentes y Deudas (PRO)'**
  String get onboarding_t7_recurring_title;

  /// No description provided for @onboarding_t7_recurring_desc.
  ///
  /// In es, this message translates to:
  /// **'Automatiza nóminas, facturas y controla préstamos.'**
  String get onboarding_t7_recurring_desc;

  /// No description provided for @onboarding_t8_restore_purchase.
  ///
  /// In es, this message translates to:
  /// **'¿Ya compraste la versión Pro? Restaurar compra'**
  String get onboarding_t8_restore_purchase;

  /// No description provided for @onboarding_t8_skip_btn.
  ///
  /// In es, this message translates to:
  /// **'Continuar gratis'**
  String get onboarding_t8_skip_btn;

  /// No description provided for @onboarding_t9_title.
  ///
  /// In es, this message translates to:
  /// **'¡Ya estás listo!'**
  String get onboarding_t9_title;

  /// No description provided for @onboarding_t9_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Tus primeros pasos para triunfar:'**
  String get onboarding_t9_subtitle;

  /// No description provided for @onboarding_t9_step1.
  ///
  /// In es, this message translates to:
  /// **'1️⃣ Registra los gastos que hagas hoy.'**
  String get onboarding_t9_step1;

  /// No description provided for @onboarding_t9_step2.
  ///
  /// In es, this message translates to:
  /// **'2️⃣ Esta noche, abre la notificación y revisa el día.'**
  String get onboarding_t9_step2;

  /// No description provided for @onboarding_t9_step3.
  ///
  /// In es, this message translates to:
  /// **'3️⃣ En unos días, crea tu primera Hucha para una meta.'**
  String get onboarding_t9_step3;

  /// No description provided for @onboarding_t9_tip.
  ///
  /// In es, this message translates to:
  /// **'💡 Los primeros 7 días son clave. Si mantienes el registro una semana, habrás creado el hábito para siempre.'**
  String get onboarding_t9_tip;

  /// No description provided for @onboarding_t9_finish.
  ///
  /// In es, this message translates to:
  /// **'Empezar a usar Dinerox →'**
  String get onboarding_t9_finish;

  /// No description provided for @tutorial_spotlight_step0_title.
  ///
  /// In es, this message translates to:
  /// **'¡Bienvenido a Dinerox!'**
  String get tutorial_spotlight_step0_title;

  /// No description provided for @tutorial_spotlight_step0_desc.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta está lista. Te enseño cómo funciona la aplicación en 30 segundos.'**
  String get tutorial_spotlight_step0_desc;

  /// No description provided for @tutorial_spotlight_step1_title.
  ///
  /// In es, this message translates to:
  /// **'Saldo disponible'**
  String get tutorial_spotlight_step1_title;

  /// No description provided for @tutorial_spotlight_step1_desc.
  ///
  /// In es, this message translates to:
  /// **'Este es tu saldo disponible real. Se actualiza automáticamente con cada ingreso o gasto.'**
  String get tutorial_spotlight_step1_desc;

  /// No description provided for @tutorial_spotlight_step2_title.
  ///
  /// In es, this message translates to:
  /// **'Tus planes'**
  String get tutorial_spotlight_step2_title;

  /// No description provided for @tutorial_spotlight_step2_desc.
  ///
  /// In es, this message translates to:
  /// **'Aquí se gestionan tus Huchas (metas de ahorro), tus Deudas y Presupuestos.'**
  String get tutorial_spotlight_step2_desc;

  /// No description provided for @tutorial_spotlight_step3_title.
  ///
  /// In es, this message translates to:
  /// **'Registrar movimientos'**
  String get tutorial_spotlight_step3_title;

  /// No description provided for @tutorial_spotlight_step3_desc.
  ///
  /// In es, this message translates to:
  /// **'Toca el botón \'+\' para registrar un gasto, ingreso o traspaso en pocos segundos.'**
  String get tutorial_spotlight_step3_desc;

  /// No description provided for @tutorial_spotlight_step4_title.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil y ajustes'**
  String get tutorial_spotlight_step4_title;

  /// No description provided for @tutorial_spotlight_step4_desc.
  ///
  /// In es, this message translates to:
  /// **'Configura tus categorías, activa/desactiva funciones, exporta copias o configura a Finny.'**
  String get tutorial_spotlight_step4_desc;

  /// No description provided for @coach_mark_jars_title.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera Hucha'**
  String get coach_mark_jars_title;

  /// No description provided for @coach_mark_jars_desc.
  ///
  /// In es, this message translates to:
  /// **'Toca aquí para definir una meta (ej. \'Fondo de emergencia\', \'Vacaciones\').'**
  String get coach_mark_jars_desc;

  /// No description provided for @coach_mark_night_review_title.
  ///
  /// In es, this message translates to:
  /// **'Tu primera revisión nocturna'**
  String get coach_mark_night_review_title;

  /// No description provided for @coach_mark_night_review_desc.
  ///
  /// In es, this message translates to:
  /// **'Revisa los gastos del día, corrígelos si hace falta y cierra el día para mantener tu historial al día.'**
  String get coach_mark_night_review_desc;

  /// No description provided for @coach_mark_stats_title.
  ///
  /// In es, this message translates to:
  /// **'Estadísticas avanzadas'**
  String get coach_mark_stats_title;

  /// No description provided for @coach_mark_stats_desc.
  ///
  /// In es, this message translates to:
  /// **'Aquí puedes ver la evolución de tu patrimonio neto y el reparto de tus gastos por categorías.'**
  String get coach_mark_stats_desc;

  /// No description provided for @coach_mark_button_understood.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get coach_mark_button_understood;

  /// No description provided for @profile_financialProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil Financiero'**
  String get profile_financialProfile;

  /// No description provided for @profile_financialProfile_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Configura tu salario y horas para las equivalencias'**
  String get profile_financialProfile_subtitle;

  /// No description provided for @profile_financialProfile_dialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil Financiero'**
  String get profile_financialProfile_dialogTitle;

  /// No description provided for @profile_financialProfile_salaryLabel.
  ///
  /// In es, this message translates to:
  /// **'Salario Neto Mensual (€)'**
  String get profile_financialProfile_salaryLabel;

  /// No description provided for @profile_financialProfile_hoursLabel.
  ///
  /// In es, this message translates to:
  /// **'Horas Laborales Mensuales (h)'**
  String get profile_financialProfile_hoursLabel;

  /// No description provided for @profile_financialProfile_salaryHint.
  ///
  /// In es, this message translates to:
  /// **'ej: 1800'**
  String get profile_financialProfile_salaryHint;

  /// No description provided for @profile_financialProfile_hoursHint.
  ///
  /// In es, this message translates to:
  /// **'ej: 160'**
  String get profile_financialProfile_hoursHint;

  /// No description provided for @profile_financialProfile_invalidSalary.
  ///
  /// In es, this message translates to:
  /// **'Introduce un salario válido'**
  String get profile_financialProfile_invalidSalary;

  /// No description provided for @profile_financialProfile_invalidHours.
  ///
  /// In es, this message translates to:
  /// **'Introduce un número de horas entre 1 y 730'**
  String get profile_financialProfile_invalidHours;

  /// No description provided for @planes_tab_tools.
  ///
  /// In es, this message translates to:
  /// **'Herramientas'**
  String get planes_tab_tools;

  /// No description provided for @tools_title.
  ///
  /// In es, this message translates to:
  /// **'Simuladores Financieros'**
  String get tools_title;

  /// No description provided for @tools_subtitle.
  ///
  /// In es, this message translates to:
  /// **'Calculadoras interactivas para entender tu dinero y planificar tu futuro.'**
  String get tools_subtitle;

  /// No description provided for @tools_compound_title.
  ///
  /// In es, this message translates to:
  /// **'Interés Compuesto'**
  String get tools_compound_title;

  /// No description provided for @tools_compound_desc.
  ///
  /// In es, this message translates to:
  /// **'El efecto de invertir a largo plazo.'**
  String get tools_compound_desc;

  /// No description provided for @tools_latte_title.
  ///
  /// In es, this message translates to:
  /// **'Efecto Latte'**
  String get tools_latte_title;

  /// No description provided for @tools_latte_desc.
  ///
  /// In es, this message translates to:
  /// **'El coste real de los gastos hormiga.'**
  String get tools_latte_desc;

  /// No description provided for @tools_emergency_title.
  ///
  /// In es, this message translates to:
  /// **'Fondo de Emergencia'**
  String get tools_emergency_title;

  /// No description provided for @tools_emergency_desc.
  ///
  /// In es, this message translates to:
  /// **'Calcula tu colchón de seguridad.'**
  String get tools_emergency_desc;

  /// No description provided for @tools_debts_title.
  ///
  /// In es, this message translates to:
  /// **'Amortización de Deudas'**
  String get tools_debts_title;

  /// No description provided for @tools_debts_desc.
  ///
  /// In es, this message translates to:
  /// **'Bola de nieve vs Avalancha.'**
  String get tools_debts_desc;

  /// No description provided for @tools_inflation_title.
  ///
  /// In es, this message translates to:
  /// **'Inflación Acumulada'**
  String get tools_inflation_title;

  /// No description provided for @tools_inflation_desc.
  ///
  /// In es, this message translates to:
  /// **'Pérdida del valor de tu ahorro.'**
  String get tools_inflation_desc;

  /// No description provided for @tools_installments_title.
  ///
  /// In es, this message translates to:
  /// **'Compras a Plazos'**
  String get tools_installments_title;

  /// No description provided for @tools_installments_desc.
  ///
  /// In es, this message translates to:
  /// **'Sobrecoste real de financiar.'**
  String get tools_installments_desc;

  /// No description provided for @tools_whatif_title.
  ///
  /// In es, this message translates to:
  /// **'Simulador de ahorro extra'**
  String get tools_whatif_title;

  /// No description provided for @tools_whatif_desc.
  ///
  /// In es, this message translates to:
  /// **'Proyecta cambios en tus finanzas.'**
  String get tools_whatif_desc;

  /// No description provided for @featureToggles_tips.
  ///
  /// In es, this message translates to:
  /// **'Consejos diarios'**
  String get featureToggles_tips;

  /// No description provided for @featureToggles_tipsDesc.
  ///
  /// In es, this message translates to:
  /// **'Tarjeta de tips financieros en la pantalla de inicio'**
  String get featureToggles_tipsDesc;

  /// No description provided for @featureToggles_tools.
  ///
  /// In es, this message translates to:
  /// **'Herramientas y simuladores'**
  String get featureToggles_tools;

  /// No description provided for @featureToggles_toolsDesc.
  ///
  /// In es, this message translates to:
  /// **'Calculadoras de interés, deudas y más en Planes'**
  String get featureToggles_toolsDesc;

  /// No description provided for @planes_empty_state.
  ///
  /// In es, this message translates to:
  /// **'Activa alguna funcionalidad\nen Ajustes > Funcionalidades'**
  String get planes_empty_state;

  /// No description provided for @profile_user_fallback.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get profile_user_fallback;

  /// No description provided for @personality_direct.
  ///
  /// In es, this message translates to:
  /// **'Directo y al grano'**
  String get personality_direct;

  /// No description provided for @personality_warm.
  ///
  /// In es, this message translates to:
  /// **'Cálido y alentador'**
  String get personality_warm;

  /// No description provided for @personality_analytical.
  ///
  /// In es, this message translates to:
  /// **'Analítico y detallado'**
  String get personality_analytical;

  /// No description provided for @personality_motivational.
  ///
  /// In es, this message translates to:
  /// **'Motivador y enérgico'**
  String get personality_motivational;

  /// No description provided for @balance_variation_cycle.
  ///
  /// In es, this message translates to:
  /// **'{arrow}{pct}% este ciclo'**
  String balance_variation_cycle(Object arrow, Object pct);

  /// No description provided for @cycle_settings_title.
  ///
  /// In es, this message translates to:
  /// **'Ciclo mensual'**
  String get cycle_settings_title;

  /// No description provided for @cycle_enable_toggle.
  ///
  /// In es, this message translates to:
  /// **'Activar ciclo de nómina'**
  String get cycle_enable_toggle;

  /// No description provided for @cycle_enable_description.
  ///
  /// In es, this message translates to:
  /// **'Tu mes financiero empieza cuando registras tu nómina'**
  String get cycle_enable_description;

  /// No description provided for @cycle_salary_category.
  ///
  /// In es, this message translates to:
  /// **'Categoría salarial'**
  String get cycle_salary_category;

  /// No description provided for @cycle_cooldown_days.
  ///
  /// In es, this message translates to:
  /// **'Días mínimos entre ciclos'**
  String get cycle_cooldown_days;

  /// No description provided for @cycle_current.
  ///
  /// In es, this message translates to:
  /// **'Ciclo actual'**
  String get cycle_current;

  /// No description provided for @cycle_start.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get cycle_start;

  /// No description provided for @cycle_day_count.
  ///
  /// In es, this message translates to:
  /// **'Día {day} de tu ciclo'**
  String cycle_day_count(Object day);

  /// No description provided for @cycle_history.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get cycle_history;

  /// No description provided for @cycle_salary_reminder.
  ///
  /// In es, this message translates to:
  /// **'Han pasado más de 35 días desde tu última nómina. ¿Ya has cobrado?'**
  String get cycle_salary_reminder;

  /// No description provided for @cycle_no_active.
  ///
  /// In es, this message translates to:
  /// **'Sin ciclo activo'**
  String get cycle_no_active;

  /// No description provided for @cycle_new_started.
  ///
  /// In es, this message translates to:
  /// **'¡Nuevo ciclo iniciado!'**
  String get cycle_new_started;

  /// No description provided for @cycle_current_status.
  ///
  /// In es, this message translates to:
  /// **'Día {elapsed} de tu ciclo • {salary} cobrados'**
  String cycle_current_status(Object elapsed, Object salary);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
