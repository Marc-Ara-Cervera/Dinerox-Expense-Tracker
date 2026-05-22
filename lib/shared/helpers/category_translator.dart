import '../../l10n/app_localizations.dart';

String translateCategoryName(String name, AppLocalizations l10n) {
  return switch (name) {
    'Comida' => l10n.category_default_food,
    'Transporte' => l10n.category_default_transport,
    'Vivienda' => l10n.category_default_housing,
    'Ocio' => l10n.category_default_leisure,
    'Salud' => l10n.category_default_health,
    'Formación' => l10n.category_default_education,
    'Compras' => l10n.category_default_shopping,
    'Nómina' => l10n.category_default_salary,
    'Otros ingresos' => l10n.category_default_otherIncome,
    'Transferencia' => l10n.category_default_transfer,
    'Food' => l10n.category_default_food,
    'Transport' => l10n.category_default_transport,
    'Housing' => l10n.category_default_housing,
    'Leisure' => l10n.category_default_leisure,
    'Health' => l10n.category_default_health,
    'Education' => l10n.category_default_education,
    'Shopping' => l10n.category_default_shopping,
    'Salary' => l10n.category_default_salary,
    'Other income' => l10n.category_default_otherIncome,
    _ => name,
  };
}
