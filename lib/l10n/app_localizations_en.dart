// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_save => 'Save';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_confirm => 'Confirm';

  @override
  String get common_close => 'Close';

  @override
  String get common_continue => 'Continue';

  @override
  String get common_edit => 'Edit';

  @override
  String get common_search => 'Search';

  @override
  String get common_notNow => 'Not now';

  @override
  String get common_optional => 'Optional';

  @override
  String get common_errorLoading => 'Error loading data';

  @override
  String common_errorGeneric(Object error) {
    return 'Error: $error';
  }

  @override
  String get common_skip => 'Skip';

  @override
  String get shell_tab_home => 'Home';

  @override
  String get shell_tab_plans => 'Plans';

  @override
  String get shell_tab_add => 'Add';

  @override
  String get shell_tab_stats => 'Stats';

  @override
  String get shell_tab_profile => 'Profile';

  @override
  String get badge_pro => 'PRO ';

  @override
  String get badge_pro_short => 'PRO';

  @override
  String get snackbar_movementSaved => 'Movement saved';

  @override
  String get snackbar_transferSaved => 'Transfer saved';

  @override
  String get snackbar_jarCreated => 'Jar created';

  @override
  String get snackbar_jarUpdated => 'Jar updated';

  @override
  String get snackbar_jarDeleted => 'Jar deleted';

  @override
  String get snackbar_accountCreated => 'Account created';

  @override
  String get snackbar_accountUpdated => 'Account updated';

  @override
  String get snackbar_debtCreated => 'Debt created';

  @override
  String get snackbar_moneyMoved => 'Money moved';

  @override
  String get snackbar_moneyMovedJars => 'Money moved between jars';

  @override
  String get snackbar_moneyMovedJar => 'Money moved to jar';

  @override
  String get snackbar_dayReviewed => 'Day reviewed ✓';

  @override
  String get snackbar_movementDeleted => 'Movement deleted';

  @override
  String snackbar_backupSaved(Object path) {
    return 'Backup saved to $path';
  }

  @override
  String get snackbar_backupRestored =>
      'Backup restored. Restart the app to see changes.';

  @override
  String snackbar_backupError(Object error) {
    return 'Error: $error';
  }

  @override
  String get label_name => 'Name';

  @override
  String get label_type => 'Type';

  @override
  String get label_date => 'Date';

  @override
  String get label_note => 'Note';

  @override
  String get label_category => 'Category';

  @override
  String get label_account => 'Account';

  @override
  String get label_icon => 'Icon';

  @override
  String get label_color => 'Color';

  @override
  String get label_amount => 'Amount';

  @override
  String get label_optional => 'Optional';

  @override
  String get action_archive => 'Archive';

  @override
  String get action_unarchive => 'Unarchive';

  @override
  String get action_delete => 'Delete';

  @override
  String get action_save => 'Save';

  @override
  String get action_edit => 'Edit';

  @override
  String get time_now => 'Now';

  @override
  String time_minutesAgo(Object n) {
    return '$n min ago';
  }

  @override
  String time_hoursAgo(Object n) {
    return '${n}h ago';
  }

  @override
  String get time_yesterday => 'Yesterday';

  @override
  String time_daysAgo(Object n) {
    return '$n days ago';
  }

  @override
  String time_weeksAgo(Object n) {
    return '$n wk ago';
  }

  @override
  String get weekday_monday => 'Monday';

  @override
  String get weekday_tuesday => 'Tuesday';

  @override
  String get weekday_wednesday => 'Wednesday';

  @override
  String get weekday_thursday => 'Thursday';

  @override
  String get weekday_friday => 'Friday';

  @override
  String get weekday_saturday => 'Saturday';

  @override
  String get weekday_sunday => 'Sunday';

  @override
  String get weekday_short_mon => 'Mon';

  @override
  String get weekday_short_tue => 'Tue';

  @override
  String get weekday_short_wed => 'Wed';

  @override
  String get weekday_short_thu => 'Thu';

  @override
  String get weekday_short_fri => 'Fri';

  @override
  String get weekday_short_sat => 'Sat';

  @override
  String get weekday_short_sun => 'Sun';

  @override
  String get month_january => 'January';

  @override
  String get month_february => 'February';

  @override
  String get month_march => 'March';

  @override
  String get month_april => 'April';

  @override
  String get month_may => 'May';

  @override
  String get month_june => 'June';

  @override
  String get month_july => 'July';

  @override
  String get month_august => 'August';

  @override
  String get month_september => 'September';

  @override
  String get month_october => 'October';

  @override
  String get month_november => 'November';

  @override
  String get month_december => 'December';

  @override
  String get month_short_jan => 'Jan';

  @override
  String get month_short_feb => 'Feb';

  @override
  String get month_short_mar => 'Mar';

  @override
  String get month_short_apr => 'Apr';

  @override
  String get month_short_may => 'May';

  @override
  String get month_short_jun => 'Jun';

  @override
  String get month_short_jul => 'Jul';

  @override
  String get month_short_aug => 'Aug';

  @override
  String get month_short_sep => 'Sep';

  @override
  String get month_short_oct => 'Oct';

  @override
  String get month_short_nov => 'Nov';

  @override
  String get month_short_dec => 'Dec';

  @override
  String get month_lower_january => 'january';

  @override
  String get month_lower_february => 'february';

  @override
  String get month_lower_march => 'march';

  @override
  String get month_lower_april => 'april';

  @override
  String get month_lower_may => 'may';

  @override
  String get month_lower_june => 'june';

  @override
  String get month_lower_july => 'july';

  @override
  String get month_lower_august => 'august';

  @override
  String get month_lower_september => 'september';

  @override
  String get month_lower_october => 'october';

  @override
  String get month_lower_november => 'november';

  @override
  String get month_lower_december => 'december';

  @override
  String get recurrence_daily => 'Daily';

  @override
  String get recurrence_weekly => 'Weekly';

  @override
  String get recurrence_monthly => 'Monthly';

  @override
  String get recurrence_yearly => 'Yearly';

  @override
  String get recurrence_everyDay => 'Every day';

  @override
  String get recurrence_everyWeek => 'Every week';

  @override
  String get recurrence_everyMonth => 'Every month';

  @override
  String get recurrence_everyYear => 'Every year';

  @override
  String get movement_type_expense => 'Expense';

  @override
  String get movement_type_income => 'Income';

  @override
  String get movement_type_transfer => 'Transfer';

  @override
  String movement_jar_transfer_to(Object jarName) {
    return 'Saved to jar $jarName';
  }

  @override
  String movement_jar_transfer_from(Object jarName) {
    return 'Withdrawn from jar $jarName';
  }

  @override
  String movement_jar_transfer_between(Object fromJar, Object toJar) {
    return 'Transfer from $fromJar to $toJar';
  }

  @override
  String movement_transfer_to_account(Object accountName) {
    return 'Transfer to $accountName';
  }

  @override
  String get movement_new_title => 'Add Movement';

  @override
  String get movement_edit_title => 'Edit Movement';

  @override
  String get movement_detail_title => 'Detail';

  @override
  String get movement_save_button => 'Save Movement';

  @override
  String get movement_delete_button => 'Delete movement';

  @override
  String get movement_delete_dialog_title => 'Delete movement';

  @override
  String get movement_delete_confirmation =>
      'Are you sure? This action cannot be undone.';

  @override
  String get movement_amount_label => 'Amount';

  @override
  String get movement_note_hint => 'Note';

  @override
  String get movement_select_category => 'Select Category';

  @override
  String get movement_select_account => 'Select Account';

  @override
  String get movement_select_jar => 'Select jar';

  @override
  String get movement_source_account => 'Source account';

  @override
  String get movement_dest_account => 'Destination account';

  @override
  String get movement_dest_label => 'Destination:';

  @override
  String get movement_dest_account_chip => 'Account';

  @override
  String get movement_dest_jar_chip => 'Jar';

  @override
  String get movement_jar_optional => 'Jar (optional)';

  @override
  String get movement_roundup_toggle => 'Round-up';

  @override
  String get movement_roundup_suffix => ' to Round-up';

  @override
  String movement_roundup_detail(Object amount) {
    return '$amount added to the Round-up jar';
  }

  @override
  String get movement_roundup_subtitle => 'Rounds up and saves the difference';

  @override
  String get movement_no_categories => 'No categories available';

  @override
  String get movement_transfer_jar_validation =>
      'Enter the amount, source account, and destination jar';

  @override
  String get movement_transfer_account_validation =>
      'Enter the amount and source/destination accounts';

  @override
  String get movement_amount_category_validation =>
      'Enter the amount and category';

  @override
  String movement_clipboard_paste(Object amount) {
    return 'Paste $amount from clipboard';
  }

  @override
  String get filter_today => 'Today';

  @override
  String get filter_week => 'Week';

  @override
  String get filter_month => 'Month';

  @override
  String get filter_all => 'All';

  @override
  String get filter_date_from => 'From';

  @override
  String get filter_date_to => 'To';

  @override
  String get filter_brief_dates => 'Dates';

  @override
  String get filter_brief_amount => 'Amount';

  @override
  String filter_brief_categories(Object n) {
    return '$n cat.';
  }

  @override
  String filter_brief_accounts(Object n) {
    return '$n acc.';
  }

  @override
  String filter_brief_jars(Object n) {
    return '$n jar';
  }

  @override
  String get filter_brief_none => 'No filters';

  @override
  String get filter_advanced_title => 'Advanced Filters';

  @override
  String get filter_search_hint => 'Search notes...';

  @override
  String get filter_clear_all => 'Clear all';

  @override
  String get filter_section_search => 'Search';

  @override
  String get filter_section_type => 'Type';

  @override
  String get filter_type_all => 'All';

  @override
  String get filter_type_expense => 'Expense';

  @override
  String get filter_type_income => 'Income';

  @override
  String get filter_type_transfer => 'Transfer';

  @override
  String get filter_section_dates => 'Dates';

  @override
  String get filter_section_amount => 'Amount (€)';

  @override
  String get filter_section_categories => 'Categories';

  @override
  String get filter_section_accounts => 'Accounts';

  @override
  String get filter_section_jars => 'Jars';

  @override
  String get filter_section_sort => 'Sort by';

  @override
  String get filter_sort_recent => 'Most recent';

  @override
  String get filter_sort_oldest => 'Oldest';

  @override
  String get filter_sort_amount_desc => 'Highest amount';

  @override
  String get filter_sort_amount_asc => 'Lowest amount';

  @override
  String get filter_apply => 'Apply filters';

  @override
  String get filter_min_non_negative => 'Minimum amount cannot be negative';

  @override
  String get filter_max_non_negative => 'Maximum amount cannot be negative';

  @override
  String get filter_min_gt_max => 'Minimum cannot be greater than maximum';

  @override
  String get filter_amount_min_label => 'Min';

  @override
  String get filter_amount_max_label => 'Max';

  @override
  String get explorer_title => 'Explore movements';

  @override
  String get explorer_no_results => 'No results with these filters';

  @override
  String get explorer_no_movements => 'No movements recorded';

  @override
  String explorer_movement_count(Object n) {
    return '$n mov.';
  }

  @override
  String explorer_show_more(Object n) {
    return 'Show more ($n remaining)';
  }

  @override
  String explorer_chip_search(Object text) {
    return 'Search: \"$text\"';
  }

  @override
  String explorer_chip_from(Object date) {
    return 'From $date';
  }

  @override
  String explorer_chip_to(Object date) {
    return 'To $date';
  }

  @override
  String explorer_chip_accounts(Object n) {
    return '$n acc.';
  }

  @override
  String explorer_chip_jars(Object n) {
    return '$n jar';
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
  String get category_type_both => 'Both';

  @override
  String get category_picker_title => 'Category';

  @override
  String get category_new_title => 'New Category';

  @override
  String get category_edit_title => 'Edit Category';

  @override
  String get category_create_button => 'Create category';

  @override
  String get category_save_changes => 'Save changes';

  @override
  String get category_delete_dialog_title => 'Delete category';

  @override
  String get category_delete_dialog_body =>
      'Are you sure you want to delete this category?';

  @override
  String get categories_list_title => 'Categories';

  @override
  String get categories_section_expenses => 'Expenses';

  @override
  String get categories_section_incomes => 'Incomes';

  @override
  String get categories_section_both => 'Both';

  @override
  String get categories_empty_title => 'No categories';

  @override
  String get categories_empty_subtitle =>
      'Add categories to organize your expenses';

  @override
  String get categories_load_error => 'Error loading';

  @override
  String get category_default_food => 'Food';

  @override
  String get category_default_transport => 'Transport';

  @override
  String get category_default_housing => 'Housing';

  @override
  String get category_default_leisure => 'Leisure';

  @override
  String get category_default_health => 'Health';

  @override
  String get category_default_education => 'Education';

  @override
  String get category_default_shopping => 'Shopping';

  @override
  String get category_default_salary => 'Salary';

  @override
  String get category_default_otherIncome => 'Other income';

  @override
  String get category_default_transfer => 'Transfer';

  @override
  String get dashboard_title => 'Home';

  @override
  String get dashboard_recent_movements => 'Recent movements';

  @override
  String get dashboard_see_all => 'See all';

  @override
  String get dashboard_empty_title => 'No movements yet';

  @override
  String get dashboard_empty_subtitle =>
      'Start tracking your daily\nexpenses and income';

  @override
  String get dashboard_empty_add_first => 'Add your first movement';

  @override
  String get balance_available_label => 'AVAILABLE BALANCE';

  @override
  String balance_variation_month(Object arrow, Object pct) {
    return '$arrow$pct% this month';
  }

  @override
  String get balance_accounts_section => 'Accounts';

  @override
  String get cash_flow_title => 'Cash Flow';

  @override
  String get cash_flow_income => 'Earned this month';

  @override
  String get cash_flow_expense => 'Spent this month';

  @override
  String get cash_flow_net => 'Net';

  @override
  String get quick_access_title => 'Your plans';

  @override
  String get quick_access_jars => 'Jars';

  @override
  String quick_access_jars_metric(Object active, Object total) {
    return '$active active · $total';
  }

  @override
  String get quick_access_debts => 'Debts';

  @override
  String quick_access_debts_metric(Object active, Object remaining) {
    return '$active debts · $remaining';
  }

  @override
  String get quick_access_budgets => 'Budgets';

  @override
  String quick_access_budgets_metric(Object over, Object total) {
    return '$over of $total exceeded';
  }

  @override
  String get quick_access_recurring => 'Recurring';

  @override
  String quick_access_recurring_metric(Object active) {
    return '$active active';
  }

  @override
  String get planes_title => 'Plans';

  @override
  String get planes_tab_jars => 'Jars';

  @override
  String get planes_tab_debts => 'Debts';

  @override
  String get planes_tab_budgets => 'Budgets';

  @override
  String get planes_tab_recurring => 'Recurring';

  @override
  String get finny_name => 'Finny';

  @override
  String get finny_insight_title => 'Finny says';

  @override
  String get finny_insight_talk => 'Talk to Finny';

  @override
  String get finny_locked_description =>
      'Your AI assistant to analyze your finances. Exclusive to Dinerox Pro.';

  @override
  String get finny_locked_unlock => 'Unlock Pro';

  @override
  String get unreviewed_banner_single => 'You have 1 unreviewed day';

  @override
  String unreviewed_banner_plural(Object count) {
    return 'You have $count unreviewed days';
  }

  @override
  String unreviewed_banner_last(Object day, Object weekday) {
    return 'Last: $weekday $day';
  }

  @override
  String get unreviewed_banner_review => 'Let\'s review?';

  @override
  String get movements_list_title => 'Movements';

  @override
  String get movements_list_empty => 'No movements';

  @override
  String get movements_date_today => 'Today';

  @override
  String get movements_date_yesterday => 'Yesterday';

  @override
  String get account_new_title => 'New Account';

  @override
  String get account_edit_title => 'Edit Account';

  @override
  String get account_name_label => 'Account name';

  @override
  String get account_name_hint => 'e.g. Trade Republic, Cash…';

  @override
  String get account_name_validation => 'Enter a name';

  @override
  String get account_balance_label => 'Current balance';

  @override
  String get account_balance_hint => 'e.g. 1500';

  @override
  String get account_choose_icon => 'Choose an icon';

  @override
  String get account_archive_button => 'Delete account';

  @override
  String get account_archive_dialog_title => 'Delete account';

  @override
  String get account_archive_dialog_body =>
      'The account and ALL its movements and transfers will be permanently deleted. This action cannot be undone.';

  @override
  String get account_archived_chip => 'Deleted';

  @override
  String get accounts_list_title => 'My Accounts';

  @override
  String get accounts_list_empty_title => 'No accounts';

  @override
  String get accounts_list_empty_subtitle =>
      'Create your first account to get started';

  @override
  String get accounts_list_archived_header => 'Deleted';

  @override
  String get account_picker_title => 'Select account';

  @override
  String get account_balance_current => 'Current balance in app';

  @override
  String get account_reconcile_button => 'Reconcile balance';

  @override
  String get account_reconcile_dialog_title => 'Reconcile balance';

  @override
  String get account_reconcile_dialog_body =>
      'Enter the real balance of this account. An automatic adjustment movement will be created to adjust the difference.';

  @override
  String get account_reconcile_target_label => 'Real balance (in your bank)';

  @override
  String get account_reconcile_success => 'Balance reconciled successfully';

  @override
  String get movement_type_adjustment => 'Adjustment';

  @override
  String get filter_type_adjustment => 'Adjustment';

  @override
  String get movement_adjustment_note => 'Balance adjustment';

  @override
  String get movement_adjustment_edit_disabled =>
      'Adjustment movements cannot be edited. If you need to correct the balance, delete this adjustment and perform a new one from the account screen.';

  @override
  String get jar_new_title => 'New Jar';

  @override
  String get jar_edit_title => 'Edit Jar';

  @override
  String get jar_name_label => 'Jar name';

  @override
  String get jar_name_hint => 'e.g. Japan Trip, Emergency Fund…';

  @override
  String get jar_name_validation => 'Enter a name';

  @override
  String get jar_choose_icon => 'Choose an icon';

  @override
  String get jar_goal_label => 'Savings goal';

  @override
  String get jar_goal_date_label => 'Goal date';

  @override
  String jar_goal_date_past(Object date) {
    return 'Ended $date';
  }

  @override
  String get jar_goal_date_today => 'Ends today';

  @override
  String jar_goal_date_one(Object date) {
    return '1 day left ($date)';
  }

  @override
  String jar_goal_date_days(Object date, Object n) {
    return '$n days left ($date)';
  }

  @override
  String get jar_exclude_title => 'Exclude from Available Balance';

  @override
  String get jar_exclude_subtitle =>
      'If enabled, this money won\'t appear as available to spend';

  @override
  String get jar_excluded_chip => 'Excluded from available';

  @override
  String get jar_delete_button => 'Delete jar';

  @override
  String get jar_delete_dialog_title => 'Delete jar';

  @override
  String get jar_delete_dialog_body =>
      'Are you sure? Movements linked to this jar will be kept but unlinked.';

  @override
  String get jar_move_money_button => 'Move money';

  @override
  String get jar_detail_movements => 'Movements';

  @override
  String get jar_detail_empty => 'No movements in this jar';

  @override
  String get jar_picker_title => 'Select jar';

  @override
  String get jar_picker_none => 'None';

  @override
  String get jar_picker_empty => 'No jars';

  @override
  String get jars_list_title => 'Jars';

  @override
  String get jars_list_empty_title => 'Create your first jar';

  @override
  String get jars_list_empty_subtitle => 'Emergency fund · Vacations · Home';

  @override
  String get jars_list_total_savings => 'Total Savings';

  @override
  String jars_list_percent_of_total(Object pct) {
    return '$pct% of total';
  }

  @override
  String jars_list_of_goal(Object amount) {
    return 'of $amount';
  }

  @override
  String get movemoney_title => 'Move money';

  @override
  String get movemoney_from => 'From';

  @override
  String get movemoney_to => 'To';

  @override
  String get movemoney_note => 'Note (optional)';

  @override
  String get movemoney_save => 'Move money';

  @override
  String get movemoney_no_accounts => 'No accounts available';

  @override
  String movemoney_insufficient(Object balance, Object name) {
    return 'Insufficient balance in \"$name\". Available: $balance';
  }

  @override
  String get movemoney_disponible => 'Available';

  @override
  String get movemoney_chip_jar => 'Jar';

  @override
  String get budget_new_title => 'New Budget';

  @override
  String get budget_edit_title => 'Edit Budget';

  @override
  String get budget_create => 'Create budget';

  @override
  String get budget_save_changes => 'Save changes';

  @override
  String get budget_category_label => 'Category';

  @override
  String get budget_monthly_limit => 'Monthly limit (€)';

  @override
  String get budget_required => 'Required';

  @override
  String get budget_select_category => 'Select a category';

  @override
  String get budget_invalid_amount => 'Enter a valid amount';

  @override
  String get budgets_list_title => 'Budgets';

  @override
  String get budget_overview_title => 'Budgets';

  @override
  String get budget_unknown_category => 'Category';

  @override
  String budget_overview_and_more(Object n) {
    return 'And $n more...';
  }

  @override
  String get budget_empty_title => 'No budgets';

  @override
  String get budget_empty_subtitle => 'Set monthly limits\nfor each category';

  @override
  String get budget_delete_button => 'Delete';

  @override
  String get budget_delete_dialog_title => 'Delete budget';

  @override
  String get budget_delete_dialog_body =>
      'Delete the budget for this category?';

  @override
  String budget_card_spent(Object amount) {
    return 'Spent: $amount';
  }

  @override
  String budget_card_limit(Object amount) {
    return 'Limit: $amount';
  }

  @override
  String get debt_new_title => 'New Debt';

  @override
  String get debt_edit_title => 'Edit Debt';

  @override
  String get debt_delete_button => 'Delete debt';

  @override
  String get debt_delete_dialog_title => 'Delete debt';

  @override
  String get debt_delete_dialog_body =>
      'Are you sure? Movements linked to this debt will be kept but unlinked.';

  @override
  String get debt_delete_tooltip => 'Delete';

  @override
  String get debt_name_label => 'Debt name';

  @override
  String get debt_name_hint => 'e.g. Car loan, Mortgage…';

  @override
  String get debt_name_validation => 'Enter a name';

  @override
  String get debt_choose_icon => 'Choose an icon';

  @override
  String get debt_total_label => 'Amount you owe';

  @override
  String get debt_total_hint => 'e.g. 5000';

  @override
  String get debt_total_required => 'Enter the amount';

  @override
  String get debt_total_invalid => 'The total debt is invalid';

  @override
  String get debt_monthly_label => 'Monthly payment';

  @override
  String get debt_monthly_hint => 'e.g. 200';

  @override
  String get debt_monthly_suffix => '€/month';

  @override
  String get debt_payment_day_label => 'Payment day';

  @override
  String debt_payment_day_option(Object n) {
    return 'Day $n of each month';
  }

  @override
  String get debt_save => 'Save';

  @override
  String get debt_empty_title => 'No debts';

  @override
  String get debt_empty_subtitle => 'Loan · Mortgage · Car · Card';

  @override
  String get debt_total_remaining => 'Total Outstanding Debt';

  @override
  String debt_monthly_line(Object amount, Object day) {
    return '$amount/month — day $day';
  }

  @override
  String get debt_status_paid => 'Paid off!';

  @override
  String debt_remaining(Object amount) {
    return '$amount left';
  }

  @override
  String debt_of_total(Object amount) {
    return 'of $amount';
  }

  @override
  String get debt_progress_done => '100% complete';

  @override
  String debt_progress_paid(Object pct) {
    return '$pct% paid';
  }

  @override
  String get recurring_new_title => 'New Recurring';

  @override
  String get recurring_edit_title => 'Edit Recurring';

  @override
  String get recurring_create => 'Create recurring';

  @override
  String get recurring_save_changes => 'Save changes';

  @override
  String get recurring_amount_label => 'Amount (€)';

  @override
  String get recurring_type_label => 'Type';

  @override
  String get recurring_periodicity => 'Frequency';

  @override
  String get recurring_start_date => 'Start date';

  @override
  String get recurring_start_date_weekly => 'Start date (day of the week)';

  @override
  String get recurring_start_date_monthly => 'Start date (day of the month)';

  @override
  String get recurring_select_category => 'Select Category';

  @override
  String get recurring_account_placeholder => 'Account';

  @override
  String get recurring_dest_label => 'Destination:';

  @override
  String get recurring_dest_account => 'Account';

  @override
  String get recurring_dest_jar => 'Jar';

  @override
  String get recurring_select_jar => 'Select jar';

  @override
  String get recurring_dest_account_placeholder => 'Destination account';

  @override
  String get recurring_jar_optional => 'Jar (optional)';

  @override
  String get recurring_note_optional => 'Note (optional)';

  @override
  String get recurring_delete_button => 'Delete recurring';

  @override
  String get recurring_delete_dialog_title => 'Delete recurring';

  @override
  String get recurring_delete_dialog_body => 'Delete this recurring movement?';

  @override
  String get recurring_complete_fields => 'Complete all fields';

  @override
  String get recurring_empty_title => 'No recurring';

  @override
  String get recurring_empty_subtitle =>
      'Create movements that are\nauto-generated each month';

  @override
  String get recurring_status_inactive => 'Inactive';

  @override
  String get recurring_fallback_income => 'Income';

  @override
  String get recurring_fallback_expense => 'Expense';

  @override
  String get stats_title => 'Statistics';

  @override
  String get stats_subtitle =>
      'Track your financial growth and spending habits.';

  @override
  String get stats_period_weekly => 'Weekly';

  @override
  String get stats_period_monthly => 'Monthly';

  @override
  String get stats_period_yearly => 'Yearly';

  @override
  String get stats_net_worth => 'Net Worth';

  @override
  String get stats_no_balance => 'No balance data';

  @override
  String get stats_spending_by_category => 'Spending by Category';

  @override
  String get stats_no_spending => 'No spending in this period';

  @override
  String get stats_doughnut_center => 'Spent';

  @override
  String get stats_load_error => 'Error loading';

  @override
  String get stats_insight_label => 'Insight';

  @override
  String stats_insight_high(Object name, Object pct) {
    return '$name represents $pct% of your spending. Consider reviewing this category.';
  }

  @override
  String stats_insight_moderate(Object name, Object pct) {
    return '$name is your top expense ($pct%). Can you reduce it?';
  }

  @override
  String stats_insight_low(Object name, Object pct) {
    return 'Your spending is well distributed. $name is the main category at $pct%.';
  }

  @override
  String get profile_title => 'Profile';

  @override
  String get profile_dineroxPro => 'Dinerox Pro';

  @override
  String get profile_unlockPro => 'Unlock Pro';

  @override
  String get profile_unlockPro_subtitle =>
      'Unlimited accounts and jars, statistics, Finny…';

  @override
  String get profile_restorePurchase => 'Restore purchase';

  @override
  String get profile_restorePurchase_subtitle =>
      'Restore your Pro status if you changed devices';

  @override
  String get profile_finances => 'Finances';

  @override
  String get profile_myAccounts => 'My Accounts';

  @override
  String get profile_myAccounts_subtitle => 'Manage where your money is';

  @override
  String get profile_categories => 'Categories';

  @override
  String get profile_categories_subtitle => 'Organize your expenses and income';

  @override
  String get profile_assistant => 'Assistant';

  @override
  String get profile_finnyAdvisor => 'Finny AI Advisor';

  @override
  String get profile_finnyAdvisor_pro => 'Configure your DeepSeek API key';

  @override
  String get profile_finnyAdvisor_free => 'Exclusive to Dinerox Pro';

  @override
  String get profile_settings => 'Settings';

  @override
  String get profile_features => 'Features';

  @override
  String get profile_features_subtitle => 'Enable or disable app sections';

  @override
  String get profile_appearance => 'Appearance';

  @override
  String get profile_appearance_subtitle => 'Theme, language and currency';

  @override
  String get profile_notifications => 'Notifications';

  @override
  String get profile_notifications_subtitle => 'Night review and reminders';

  @override
  String get profile_data => 'Data';

  @override
  String get profile_exportBackup => 'Export backup';

  @override
  String get profile_exportBackup_pro =>
      'Choose where to save a copy of your data';

  @override
  String get profile_exportBackup_free => 'Exclusive to Dinerox Pro';

  @override
  String get profile_importBackup => 'Import backup';

  @override
  String get profile_importBackup_subtitle =>
      'Restore your data from a .db file';

  @override
  String get profile_info => 'Info';

  @override
  String get profile_aboutDinerox => 'About Dinerox';

  @override
  String get profile_aboutDinerox_subtitle => 'Version, credits and privacy';

  @override
  String get profile_academy => 'Dinerox Academy';

  @override
  String get profile_academy_subtitle =>
      'Learn personal finance, myths and podcasts';

  @override
  String get profile_importDialog_title => 'Import backup';

  @override
  String get profile_importDialog_body =>
      'This will replace all your current data. An automatic backup will be saved before importing.';

  @override
  String get appearance_title => 'Appearance';

  @override
  String get appearance_theme => 'Theme';

  @override
  String get appearance_theme_light => 'Light';

  @override
  String get appearance_theme_dark => 'Dark';

  @override
  String get appearance_theme_system => 'System';

  @override
  String get appearance_language => 'Language';

  @override
  String get appearance_language_spanish => 'Español';

  @override
  String get appearance_language_english => 'English';

  @override
  String get appearance_currency => 'Currency';

  @override
  String get notifications_title => 'Notifications';

  @override
  String get notifications_nightReview => 'Night review';

  @override
  String get notifications_nightReview_enabled => 'Night review enabled';

  @override
  String get notifications_nightReview_enabledSubtitle =>
      'We\'ll remind you to review each night';

  @override
  String get notifications_nightReview_disabled => 'Disabled';

  @override
  String get notifications_time => 'Time';

  @override
  String get notifications_time_subtitle => 'Daily reminder time';

  @override
  String get notifications_howItWorks => 'How it works';

  @override
  String notifications_info_notification(Object time) {
    return 'At $time you\'ll receive a notification';
  }

  @override
  String get notifications_info_tap =>
      'Tap the notification to open the review';

  @override
  String get notifications_info_review =>
      'Review, edit or add the day\'s movements';

  @override
  String get notifications_info_close =>
      'Close the day to confirm everything is correct';

  @override
  String get notifications_permission_required =>
      'Notification permission is required to enable daily reminders.';

  @override
  String get notifications_schedule_error => 'Failed to schedule reminder.';

  @override
  String get notifications_reschedule_error => 'Failed to reschedule reminder.';

  @override
  String get about_title => 'About';

  @override
  String get about_appName => 'Dinerox';

  @override
  String get about_version => 'v1.2.5';

  @override
  String get about_tagline =>
      'Manual personal finance manager.\nNo banks, with awareness.';

  @override
  String get about_privacy_title => 'Privacy';

  @override
  String get about_privacy_body =>
      'All your data is stored exclusively on your device. No servers. No third parties. You are in full control.';

  @override
  String get about_philosophy_title => 'Philosophy';

  @override
  String get about_philosophy_body =>
      'Dinerox is a manual mirror of your financial reality. You enter the data, the app organizes it. Manual entry builds financial awareness.';

  @override
  String get about_tech_title => 'Technology';

  @override
  String get about_tech_body =>
      'Built with Flutter · SQLite (drift) · Material Design 3 · DeepSeek';

  @override
  String get featureToggles_title => 'Features';

  @override
  String get featureToggles_dashboard => 'Home Screen';

  @override
  String get featureToggles_dashboardPlanes => 'Plan Shortcuts';

  @override
  String get featureToggles_dashboardPlanesDesc =>
      'Quick-access cards for Jars, Debts, etc.';

  @override
  String get featureToggles_cashFlow => 'Cash Flow';

  @override
  String get featureToggles_cashFlowDesc =>
      'Monthly income and expense summary';

  @override
  String get featureToggles_budget => 'Overall Budget';

  @override
  String get featureToggles_budgetDesc => 'Monthly budget progress bar';

  @override
  String get featureToggles_finnyInsight => 'Finny Insight';

  @override
  String get featureToggles_finnyInsightDesc =>
      'Card with AI assistant analysis';

  @override
  String get featureToggles_plans => 'Plans Tab';

  @override
  String get featureToggles_jars => 'Jars';

  @override
  String get featureToggles_jarsDesc => 'Savings goals';

  @override
  String get featureToggles_debts => 'Debts';

  @override
  String get featureToggles_debtsDesc => 'Debt and payment tracking';

  @override
  String get featureToggles_budgets => 'Budgets';

  @override
  String get featureToggles_budgetsDesc => 'Spending limits by category';

  @override
  String get featureToggles_recurring => 'Recurring';

  @override
  String get featureToggles_recurringDesc => 'Repeating movements';

  @override
  String get featureToggles_footer =>
      'Disabling a feature only hides it from the interface. Your data is preserved intact.';

  @override
  String get apiKey_title => 'Finny AI Advisor';

  @override
  String get apiKey_finnyName => 'Finny';

  @override
  String get apiKey_status_configured => '✓ Configured';

  @override
  String get apiKey_status_notConfigured => '⚠ Not configured';

  @override
  String get apiKey_label => 'DeepSeek API Key';

  @override
  String get apiKey_hint => 'sk-...';

  @override
  String get apiKey_info =>
      'Finny will use DeepSeek as its AI engine. You need your own DeepSeek API key to use it.\n\nWithout a configured API key, Finny won\'t work and no data is sent to DeepSeek.\n\nGet your API key at: platform.deepseek.com';

  @override
  String get apiKey_saveButton => 'Save API key';

  @override
  String get apiKey_deleteButton => 'Delete API key';

  @override
  String get apiKey_privacyNote =>
      'Finny uses DeepSeek as its AI engine. Your financial data is sent to DeepSeek only when you write a message. Without an API key or your messages, nothing is transmitted.';

  @override
  String get apiKey_saved => 'API key saved';

  @override
  String get onboarding_appName => 'Dinerox';

  @override
  String get onboarding_welcomeTagline =>
      'Take control of your money.\nNo bank connections. No complications.';

  @override
  String get onboarding_start => 'Get started';

  @override
  String get onboarding_accountQuestion => 'Where is your money right now?';

  @override
  String get onboarding_accountSubtitle =>
      'Create your first account to get started.';

  @override
  String get onboarding_accountNameLabel => 'Account name';

  @override
  String get onboarding_accountNameHint => 'e.g. Trade Republic, Cash…';

  @override
  String get onboarding_accountNameValidation => 'Enter a name for the account';

  @override
  String get onboarding_accountIconLabel => 'Choose an icon';

  @override
  String get onboarding_accountBalanceLabel => 'Current balance';

  @override
  String get onboarding_accountBalanceHint => 'e.g. 1500.00';

  @override
  String get onboarding_accountBalanceValidation => 'Invalid amount';

  @override
  String get onboarding_continue => 'Continue';

  @override
  String get onboarding_readyTitle => 'All set';

  @override
  String onboarding_readySubtitle(Object time) {
    return 'Every night at $time we\'ll remind you to review the day.';
  }

  @override
  String get onboarding_startUsing => 'Start using Dinerox';

  @override
  String get nightReview_title_today => 'Day Review';

  @override
  String get nightReview_title_pending => 'Pending Review';

  @override
  String get nightReview_spent => 'Spent';

  @override
  String get nightReview_income => 'Income';

  @override
  String get nightReview_closingBalance => 'Closing balance';

  @override
  String get nightReview_addMovement_empty => 'Add movement';

  @override
  String get nightReview_addMovement_missing => 'Add missing movement';

  @override
  String get nightReview_closeDay_empty => 'Quiet day, close';

  @override
  String get nightReview_closeDay => 'Close the day';

  @override
  String get nightReview_empty_noMovements =>
      'You haven\'t recorded any movements today.';

  @override
  String get nightReview_empty_forgotten =>
      'Did you forget something, or was it a quiet day?';

  @override
  String nightReview_movementsCount(Object count) {
    return 'You have recorded $count movements today';
  }

  @override
  String get nightReview_chip_reviewed => '✓ Reviewed';

  @override
  String get nightReview_chip_correct => '✓ Correct';

  @override
  String get nightReview_chip_edit => '✏️ Edit';

  @override
  String get nightReview_chip_delete => '🗑️ Delete';

  @override
  String get nightReview_finnySays => 'Finny says';

  @override
  String get nightReview_deleteDialog_title => 'Delete movement';

  @override
  String get nightReview_deleteDialog_body =>
      'Are you sure you want to delete this movement?';

  @override
  String get chat_title => 'Finny';

  @override
  String get chat_sessionsTooltip => 'Conversations';

  @override
  String get chat_emptyState_subtitle =>
      'Ask me about your expenses, jars, or anything about your finances.';

  @override
  String get chat_suggestion_monthly => 'How am I doing this month?';

  @override
  String get chat_suggestion_topSpending => 'What do I spend the most on?';

  @override
  String get chat_suggestion_jars => 'How are my jars doing?';

  @override
  String get chat_suggestion_advice => 'Give me some advice';

  @override
  String get chat_error_noResponse => '[Error: Could not get a response.]';

  @override
  String get chat_error_connection => '[Error: Could not connect to DeepSeek.]';

  @override
  String get chat_error_loading => 'Error loading messages';

  @override
  String get chat_input_hint => 'Ask Finny...';

  @override
  String get chat_input_thinking => 'Finny is thinking...';

  @override
  String get chat_send_tooltip => 'Send';

  @override
  String get chat_openChat_tooltip => 'Open chat';

  @override
  String get sessionDrawer_title => 'Finny';

  @override
  String get sessionDrawer_subtitle => 'AI Advisor';

  @override
  String get sessionDrawer_newSession => 'New conversation';

  @override
  String get sessionDrawer_empty => 'No conversations';

  @override
  String get sessionDrawer_footer => 'Your data is processed with DeepSeek';

  @override
  String get sessionDrawer_deleteDialog_title => 'Delete conversation';

  @override
  String sessionDrawer_deleteDialog_body(Object title) {
    return 'Are you sure you want to delete \"$title\"?';
  }

  @override
  String get sessionDrawer_defaultTitle => 'New conversation';

  @override
  String get finnyOnboarding_title => 'Getting to know Finny';

  @override
  String get finnyOnboarding_intro =>
      'Hi! I\'m Finny 🐬\n\nBefore I start helping you with your finances, I\'d like to get to know you a little better.';

  @override
  String get finnyOnboarding_nameQuestion => 'What\'s your name?';

  @override
  String get finnyOnboarding_nameHint => 'Your name';

  @override
  String get finnyOnboarding_occupationQuestion => 'What do you do?';

  @override
  String get finnyOnboarding_occupationHint =>
      'e.g. Engineer, student, freelancer...';

  @override
  String get finnyOnboarding_incomeQuestion =>
      'What\'s your approximate monthly income?\n\nYou can leave it blank if you prefer not to say.';

  @override
  String get finnyOnboarding_incomeHint => 'e.g. 2500';

  @override
  String get finnyOnboarding_incomeSuffix => '€';

  @override
  String get finnyOnboarding_personalityQuestion =>
      'How would you like my personality to be?';

  @override
  String get finnyOnboarding_personalityDirect => 'Direct';

  @override
  String get finnyOnboarding_personalityDirectDesc =>
      'I get straight to the point, no frills.';

  @override
  String get finnyOnboarding_personalityWarm => 'Warm';

  @override
  String get finnyOnboarding_personalityWarmDesc =>
      'Friendly, encouraging and positive.';

  @override
  String get finnyOnboarding_personalityAnalytical => 'Analytical';

  @override
  String get finnyOnboarding_personalityAnalyticalDesc =>
      'Detailed, with data and figures.';

  @override
  String get finnyOnboarding_personalityMotivational => 'Motivational';

  @override
  String get finnyOnboarding_personalityMotivationalDesc =>
      'Energetic, I\'ll push you to improve.';

  @override
  String get finnyOnboarding_goalQuestion =>
      'Do you have any financial goal?\n\ne.g. save for a trip, buy a house, retire early...';

  @override
  String get finnyOnboarding_goalHint => 'Your goal (optional)';

  @override
  String get finnyOnboarding_concernQuestion =>
      'Is there anything worrying you about your finances?\n\nThat way I can pay special attention to it.';

  @override
  String get finnyOnboarding_concernHint => 'Your concern (optional)';

  @override
  String get finnyOnboarding_done =>
      'Perfect! Now I know you much better.\n\nFrom now on, I\'ll personalize my answers for you. Shall we start?';

  @override
  String get finnyOnboarding_letsGo => 'Let\'s go';

  @override
  String get finnyOnboarding_next => 'Next';

  @override
  String get upgrade_title => 'Dinerox Pro';

  @override
  String get upgrade_tagline => 'Pay once. Use forever.';

  @override
  String get upgrade_price => '€9.99';

  @override
  String get upgrade_oneTime => 'One-time payment';

  @override
  String get upgrade_noSubscriptions => 'No subscriptions';

  @override
  String get upgrade_proFeatures => 'What you get with Pro';

  @override
  String get upgrade_feature_accounts => 'Unlimited bank accounts';

  @override
  String get upgrade_feature_accountsDesc => 'Free: only 1';

  @override
  String get upgrade_feature_jars => 'Unlimited jars';

  @override
  String get upgrade_feature_jarsDesc => 'Free: up to 3';

  @override
  String get upgrade_feature_categories => 'Unlimited custom categories';

  @override
  String get upgrade_feature_categoriesDesc => 'Free: 10 defaults';

  @override
  String get upgrade_feature_stats => 'Advanced statistics';

  @override
  String get upgrade_feature_statsDesc => 'Net worth, spending by category';

  @override
  String get upgrade_feature_budgets => 'Monthly budgets';

  @override
  String get upgrade_feature_budgetsDesc => 'Control your spending by category';

  @override
  String get upgrade_feature_recurring => 'Recurring movements';

  @override
  String get upgrade_feature_recurringDesc =>
      'Automate fixed income and expenses';

  @override
  String get upgrade_feature_finny => 'Finny AI Assistant';

  @override
  String get upgrade_feature_finnyDesc =>
      'Requires your own DeepSeek API key. Your data is never sent without your action.';

  @override
  String get upgrade_feature_finnyApiNote =>
      '💡 Finny needs a DeepSeek API key (platform.deepseek.com). Without it, Finny won\'t work. Your data is only sent to DeepSeek when you write a message.';

  @override
  String get upgrade_feature_csv => 'CSV Export';

  @override
  String get upgrade_feature_csvDesc => 'Take your data wherever you want';

  @override
  String get upgrade_feature_podcasts => 'Exclusive Podcasts';

  @override
  String get upgrade_feature_podcastsDesc =>
      'Listen to audio articles on investing, inflation, and financial mindset';

  @override
  String get upgrade_feature_tools => 'Advanced Simulators';

  @override
  String get upgrade_feature_toolsDesc =>
      'Compound interest, Inflation, and Extra savings simulator';

  @override
  String get upgrade_alwaysFree => 'What you\'ll always have';

  @override
  String get upgrade_free_private => '100% private';

  @override
  String get upgrade_free_privateDesc => 'Your data never leaves your device';

  @override
  String get upgrade_free_noAds => 'No ads';

  @override
  String get upgrade_free_noAdsDesc => 'Not even in the free version';

  @override
  String get upgrade_free_nightReview => 'Full night review';

  @override
  String get upgrade_free_nightReviewDesc => 'In both versions';

  @override
  String get upgrade_buyButton => 'Unlock Pro for €9.99';

  @override
  String get upgrade_processing => 'Processing...';

  @override
  String get upgrade_restore => 'Restore purchase';

  @override
  String get upgrade_dialog_exclusive =>
      'This feature is exclusive to Dinerox Pro.';

  @override
  String get upgrade_dialog_priceNote => 'One-time payment of €9.99. Forever.';

  @override
  String get upgrade_dialog_unlock => 'Unlock Pro';

  @override
  String get numpad_clear => 'C';

  @override
  String get numpad_backspace => '⌫';

  @override
  String get movement_deleted_snackbar => 'Movement deleted';

  @override
  String get movement_duplicated_snackbar => 'Movement duplicated';

  @override
  String movement_duplicate_error(Object error) {
    return 'Error duplicating: $error';
  }

  @override
  String get common_undo => 'Undo';

  @override
  String get movement_action_duplicate => 'Duplicate';

  @override
  String get movement_action_delete => 'Delete';

  @override
  String get onboarding_accountNameHelper =>
      'Don\'t enter your personal name. Enter where the money is (e.g. Bank, Cash, Card)';

  @override
  String get onboarding_proWelcomeTitle => 'Your free account is ready!';

  @override
  String get onboarding_proWelcomeSubtitle =>
      'Dinerox is free forever. You can manage your money manually and basic tools unlimitedly. If you wish, you can upgrade to the Pro version with a one-time purchase for advanced tools.';

  @override
  String get onboarding_proFreeButton => 'Continue with free version';

  @override
  String get onboarding_proBuyButton => 'Upgrade to Dinerox Pro';

  @override
  String get tutorial_step1_title => 'Welcome to Dinerox!';

  @override
  String get tutorial_step1_desc =>
      'This quick tour will teach you how to master your finances manually and hassle-free. Let\'s go!';

  @override
  String get tutorial_step2_title => 'Home & Available';

  @override
  String get tutorial_step2_desc =>
      'Here you\'ll see your available money and monthly cash flow. \'Available\' is your total balance minus what\'s reserved in Jars.';

  @override
  String get tutorial_step3_title => 'Plans & Goals';

  @override
  String get tutorial_step3_desc =>
      'In this section, manage your Jars (for targeted savings), Debts (what you owe or are owed), and Budgets.';

  @override
  String get tutorial_step4_title => 'Record a Movement';

  @override
  String get tutorial_step4_desc =>
      'Use this button to record expenses, income, or transfers in 3 seconds. Keeping it up to date is key!';

  @override
  String get tutorial_step5_title => 'Stats & Search';

  @override
  String get tutorial_step5_desc =>
      'Analyze where you spend with interactive charts and search past transactions using advanced filters (Pro feature).';

  @override
  String get tutorial_step6_title => 'Settings & Customization';

  @override
  String get tutorial_step6_desc =>
      'From your Profile, manage Accounts, Categories, and Backups. Setup the Night Review to never miss an expense, and use Features to enable/disable sections of the app.';

  @override
  String get tutorial_step7_title => 'Finny, your AI Advisor';

  @override
  String get tutorial_step7_desc =>
      'Finny is ready to answer your questions and give you custom financial advice (Pro feature). Setup your DeepSeek API key here or chat directly with him.';

  @override
  String get tutorial_next => 'Next';

  @override
  String get tutorial_skip => 'Skip tutorial';

  @override
  String get tutorial_finish => 'Let\'s start!';

  @override
  String get onboarding_restore_title => 'Do you have a backup?';

  @override
  String get onboarding_restore_subtitle =>
      'If you have used Dinerox before and have a backup (.db), you can restore it here to recover all your data.';

  @override
  String get onboarding_restore_button => 'Restore backup';

  @override
  String get onboarding_restore_skip => 'Start from scratch';

  @override
  String get onboarding_restore_success => 'Backup restored successfully';

  @override
  String get onboarding_t1_title =>
      'Do you know exactly where you spend your money every month?';

  @override
  String get onboarding_t1_p1 => 'Most people don\'t.';

  @override
  String get onboarding_t1_p2 =>
      'And it costs them hundreds of euros a year without noticing.';

  @override
  String get onboarding_t1_p3 => 'Dinerox helps you change that.';

  @override
  String get onboarding_t1_button => 'Discover how →';

  @override
  String get onboarding_t2_title => 'Why don\'t we connect your bank?';

  @override
  String get onboarding_t2_bullet_intro =>
      'When you enter each expense manually, something changes in your mind:';

  @override
  String get onboarding_t2_bullet1 =>
      'You become aware of every single euro you spend.';

  @override
  String get onboarding_t2_bullet2 =>
      'You think twice before impulse spending.';

  @override
  String get onboarding_t2_bullet3 => 'You know exactly where your money goes.';

  @override
  String get onboarding_t2_bullet_outro =>
      'Other premium personal finance apps work exactly this way. And it works.';

  @override
  String get onboarding_t3_title => 'Your money has two sides';

  @override
  String get onboarding_t3_where_title => 'WHERE IT IS (Accounts)';

  @override
  String get onboarding_t3_where_desc =>
      'The physical location of your money: your bank, your wallet, or cash.';

  @override
  String get onboarding_t3_why_title => 'WHAT IT IS FOR (Jars)';

  @override
  String get onboarding_t3_why_desc =>
      'The purpose of that money: vacation, emergency fund, or available.';

  @override
  String get onboarding_t3_outro =>
      'Accounts and Jars totals ALWAYS match. Same money, two viewpoints.';

  @override
  String get onboarding_t4_title => 'Let\'s see how it works';

  @override
  String get onboarding_t4_desc =>
      'Imagine you have €1,500 in your account and you buy a coffee. Tap the button to record it:';

  @override
  String get onboarding_t4_btn_register => 'Record a coffee of €2.00';

  @override
  String get onboarding_t4_success =>
      'That easy! Your available balance drops to €1,498.00 and the expense is created instantly.';

  @override
  String get onboarding_t5_intro_finny =>
      'Hi! I\'m Finny, your advisor. Where is your main money? It could be your main bank, a card, or cash.';

  @override
  String get onboarding_t5_balance_tip =>
      '💡 It doesn\'t have to be exact to the cent. You can adjust it later at any time.';

  @override
  String get onboarding_t5_btn_create => 'Create account & continue →';

  @override
  String get onboarding_t6_title => 'The secret of Dinerox: The ritual';

  @override
  String get onboarding_t6_desc =>
      'Every night at 21:00, I\'ll send you a brief notification to review the day.';

  @override
  String get onboarding_t6_p1 =>
      'It will take you less than 30 seconds to verify your expenses.';

  @override
  String get onboarding_t6_p2 =>
      'This daily ritual is what actually builds the habit and changes your financial health.';

  @override
  String get onboarding_t6_notif_title => 'Night review 🌙';

  @override
  String get onboarding_t6_notif_body =>
      'Good evening. Shall we review today\'s movements?';

  @override
  String get onboarding_t7_title => 'And that\'s just the beginning...';

  @override
  String get onboarding_t7_jars_title => '🏦 Mental Jars';

  @override
  String get onboarding_t7_jars_desc =>
      'Reserve money for your goals without moving it from your bank.';

  @override
  String get onboarding_t7_stats_title => '📊 Statistics (PRO)';

  @override
  String get onboarding_t7_stats_desc =>
      'Detailed charts of evolution and category breakdown.';

  @override
  String get onboarding_t7_budgets_title => '💰 Budgets (PRO)';

  @override
  String get onboarding_t7_budgets_desc =>
      'Set monthly spending limits per category.';

  @override
  String get onboarding_t7_finny_title => '🤖 Finny AI Advisor (PRO)';

  @override
  String get onboarding_t7_finny_desc =>
      'Your own financial coach available 24/7.';

  @override
  String get onboarding_t7_recurring_title => '🔄 Recurring & Debts (PRO)';

  @override
  String get onboarding_t7_recurring_desc =>
      'Automate payroll, bills, and track loans.';

  @override
  String get onboarding_t8_restore_purchase =>
      'Already purchased Pro? Restore purchase';

  @override
  String get onboarding_t8_skip_btn => 'Continue for free';

  @override
  String get onboarding_t9_title => 'You are ready!';

  @override
  String get onboarding_t9_subtitle => 'Your first steps to succeed:';

  @override
  String get onboarding_t9_step1 => '1️⃣ Record the expenses you make today.';

  @override
  String get onboarding_t9_step2 =>
      '2️⃣ Tonight, open the notification and review the day.';

  @override
  String get onboarding_t9_step3 =>
      '3️⃣ In a few days, create your first Jar for a goal.';

  @override
  String get onboarding_t9_tip =>
      '💡 The first 7 days are key. If you keep recording for a week, you\'ll have built the habit for good.';

  @override
  String get onboarding_t9_finish => 'Start using Dinerox →';

  @override
  String get tutorial_spotlight_step0_title => 'Welcome to Dinerox!';

  @override
  String get tutorial_spotlight_step0_desc =>
      'Your account is ready. Let me show you how the app works in 30 seconds.';

  @override
  String get tutorial_spotlight_step1_title => 'Available balance';

  @override
  String get tutorial_spotlight_step1_desc =>
      'This is your actual available balance. It updates automatically with every income or expense.';

  @override
  String get tutorial_spotlight_step2_title => 'Your plans';

  @override
  String get tutorial_spotlight_step2_desc =>
      'This is where Jars (savings goals), Debts, and Budgets are managed.';

  @override
  String get tutorial_spotlight_step3_title => 'Record movements';

  @override
  String get tutorial_spotlight_step3_desc =>
      'Tap the \'+\' button to record an expense, income, or transfer in a few seconds.';

  @override
  String get tutorial_spotlight_step4_title => 'Your profile & settings';

  @override
  String get tutorial_spotlight_step4_desc =>
      'Configure your categories, enable/disable features, export backups, or setup Finny.';

  @override
  String get coach_mark_jars_title => 'Create your first Jar';

  @override
  String get coach_mark_jars_desc =>
      'Tap here to define a goal (e.g., \'Emergency fund\', \'Vacation\').';

  @override
  String get coach_mark_night_review_title => 'Your first night review';

  @override
  String get coach_mark_night_review_desc =>
      'Review today\'s expenses, correct them if needed, and close the day to keep your history clean.';

  @override
  String get coach_mark_stats_title => 'Advanced statistics';

  @override
  String get coach_mark_stats_desc =>
      'Here you can see your net worth history and category spending breakdown.';

  @override
  String get coach_mark_button_understood => 'Understood';

  @override
  String get profile_financialProfile => 'Financial Profile';

  @override
  String get profile_financialProfile_subtitle =>
      'Configure your salary and working hours for hourly equivalents';

  @override
  String get profile_financialProfile_dialogTitle => 'Financial Profile';

  @override
  String get profile_financialProfile_salaryLabel => 'Monthly Net Salary (€)';

  @override
  String get profile_financialProfile_hoursLabel => 'Monthly Working Hours (h)';

  @override
  String get profile_financialProfile_salaryHint => 'e.g., 1800';

  @override
  String get profile_financialProfile_hoursHint => 'e.g., 160';

  @override
  String get profile_financialProfile_invalidSalary => 'Enter a valid salary';

  @override
  String get profile_financialProfile_invalidHours =>
      'Enter hours between 1 and 730';

  @override
  String get planes_tab_tools => 'Tools';

  @override
  String get tools_title => 'Financial Simulators';

  @override
  String get tools_subtitle =>
      'Interactive calculators to understand your money and plan your future.';

  @override
  String get tools_compound_title => 'Compound Interest';

  @override
  String get tools_compound_desc => 'The effect of long-term investing.';

  @override
  String get tools_latte_title => 'Latte Effect';

  @override
  String get tools_latte_desc => 'The real cost of micro-expenses.';

  @override
  String get tools_emergency_title => 'Emergency Fund';

  @override
  String get tools_emergency_desc => 'Calculate your safety cushion.';

  @override
  String get tools_debts_title => 'Debt Snowball';

  @override
  String get tools_debts_desc => 'Snowball vs Avalanche methods.';

  @override
  String get tools_inflation_title => 'Accumulated Inflation';

  @override
  String get tools_inflation_desc => 'The value loss of your savings.';

  @override
  String get tools_installments_title => 'Installment Purchases';

  @override
  String get tools_installments_desc => 'Real cost of financing products.';

  @override
  String get tools_whatif_title => 'Extra Savings Simulator';

  @override
  String get tools_whatif_desc => 'Simulate income/spending changes.';

  @override
  String get featureToggles_tips => 'Daily tips';

  @override
  String get featureToggles_tipsDesc =>
      'Financial tips card on the home screen';

  @override
  String get featureToggles_tools => 'Tools & Simulators';

  @override
  String get featureToggles_toolsDesc =>
      'Calculators for interest, debts and more in Plans';

  @override
  String get planes_empty_state =>
      'Activate some features\nin Settings > Features';

  @override
  String get profile_user_fallback => 'User';

  @override
  String get personality_direct => 'Direct and to the point';

  @override
  String get personality_warm => 'Warm and encouraging';

  @override
  String get personality_analytical => 'Analytical and detailed';

  @override
  String get personality_motivational => 'Motivational and energetic';

  @override
  String balance_variation_cycle(Object arrow, Object pct) {
    return '$arrow$pct% this cycle';
  }

  @override
  String get cycle_settings_title => 'Monthly cycle';

  @override
  String get cycle_enable_toggle => 'Enable salary cycle';

  @override
  String get cycle_enable_description =>
      'Your financial month starts when you register your salary';

  @override
  String get cycle_salary_category => 'Salary category';

  @override
  String get cycle_cooldown_days => 'Minimum days between cycles';

  @override
  String get cycle_current => 'Current cycle';

  @override
  String get cycle_start => 'Start';

  @override
  String cycle_day_count(Object day) {
    return 'Day $day of your cycle';
  }

  @override
  String get cycle_history => 'History';

  @override
  String get cycle_salary_reminder =>
      'It\'s been more than 35 days since your last salary. Have you been paid?';

  @override
  String get cycle_no_active => 'No active cycle';

  @override
  String get cycle_new_started => 'New cycle started!';

  @override
  String cycle_current_status(Object elapsed, Object salary) {
    return 'Day $elapsed of your cycle • $salary received';
  }
}
