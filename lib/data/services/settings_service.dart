import 'package:drift/drift.dart' show Value;

import '../database/database.dart';

class SettingsService {
  final AppDatabase _db;

  SettingsService(this._db);

  Future<SettingsData> ensure() => _db.ensureSettings();

  Future<void> update({
    AppTheme? theme,
    int? nightReviewTime,
    bool? nightReviewEnabled,
    String? language,
  }) {
    return _db.updateSettings(
      SettingsCompanion(
        currency: const Value<String>.absent(),
        theme: theme != null
            ? Value<AppTheme>(theme)
            : const Value<AppTheme>.absent(),
        nightReviewTime: nightReviewTime != null
            ? Value<int>(nightReviewTime)
            : const Value<int>.absent(),
        nightReviewEnabled: nightReviewEnabled != null
            ? Value<bool>(nightReviewEnabled)
            : const Value<bool>.absent(),
        language: language != null
            ? Value<String>(language)
            : const Value<String>.absent(),
        deepseekApiKeySet: const Value<bool>.absent(),
        onboardingCompleted: const Value<bool>.absent(),
        firstLaunchAt: const Value<DateTime?>.absent(),
        showDashboardPlanes: const Value<bool>.absent(),
        showDashboardCashFlow: const Value<bool>.absent(),
        showDashboardBudget: const Value<bool>.absent(),
        showDashboardFinny: const Value<bool>.absent(),
        enableJars: const Value<bool>.absent(),
        enableDebts: const Value<bool>.absent(),
        enableBudgets: const Value<bool>.absent(),
        enableRecurring: const Value<bool>.absent(),
        isPro: const Value<bool>.absent(),
      ),
    );
  }

  Future<void> markApiKeySet() {
    return _db.updateSettings(
      SettingsCompanion(
        currency: const Value<String>.absent(),
        deepseekApiKeySet: const Value<bool>(true),
        theme: const Value<AppTheme>.absent(),
        nightReviewTime: const Value<int>.absent(),
        nightReviewEnabled: const Value<bool>.absent(),
        language: const Value<String>.absent(),
        onboardingCompleted: const Value<bool>.absent(),
        firstLaunchAt: const Value<DateTime?>.absent(),
        showDashboardPlanes: const Value<bool>.absent(),
        showDashboardCashFlow: const Value<bool>.absent(),
        showDashboardBudget: const Value<bool>.absent(),
        showDashboardFinny: const Value<bool>.absent(),
        enableJars: const Value<bool>.absent(),
        enableDebts: const Value<bool>.absent(),
        enableBudgets: const Value<bool>.absent(),
        enableRecurring: const Value<bool>.absent(),
        isPro: const Value<bool>.absent(),
      ),
    );
  }

  Future<void> markProUnlocked() {
    return _db.updateSettings(
      SettingsCompanion(
        currency: const Value<String>.absent(),
        isPro: const Value<bool>(true),
        theme: const Value<AppTheme>.absent(),
        nightReviewTime: const Value<int>.absent(),
        nightReviewEnabled: const Value<bool>.absent(),
        language: const Value<String>.absent(),
        deepseekApiKeySet: const Value<bool>.absent(),
        onboardingCompleted: const Value<bool>.absent(),
        firstLaunchAt: const Value<DateTime?>.absent(),
        showDashboardPlanes: const Value<bool>.absent(),
        showDashboardCashFlow: const Value<bool>.absent(),
        showDashboardBudget: const Value<bool>.absent(),
        showDashboardFinny: const Value<bool>.absent(),
        enableJars: const Value<bool>.absent(),
        enableDebts: const Value<bool>.absent(),
        enableBudgets: const Value<bool>.absent(),
        enableRecurring: const Value<bool>.absent(),
      ),
    );
  }

  Future<void> updateFeatureFlag({
    bool? showDashboardPlanes,
    bool? showDashboardCashFlow,
    bool? showDashboardBudget,
    bool? showDashboardFinny,
    bool? showDashboardTip,
    bool? enableJars,
    bool? enableDebts,
    bool? enableBudgets,
    bool? enableRecurring,
    bool? enableTools,
  }) {
    return _db.updateSettings(
      SettingsCompanion(
        currency: const Value<String>.absent(),
        showDashboardPlanes: showDashboardPlanes != null
            ? Value<bool>(showDashboardPlanes)
            : const Value<bool>.absent(),
        showDashboardCashFlow: showDashboardCashFlow != null
            ? Value<bool>(showDashboardCashFlow)
            : const Value<bool>.absent(),
        showDashboardBudget: showDashboardBudget != null
            ? Value<bool>(showDashboardBudget)
            : const Value<bool>.absent(),
        showDashboardFinny: showDashboardFinny != null
            ? Value<bool>(showDashboardFinny)
            : const Value<bool>.absent(),
        showDashboardTip: showDashboardTip != null
            ? Value<bool>(showDashboardTip)
            : const Value<bool>.absent(),
        enableJars: enableJars != null
            ? Value<bool>(enableJars)
            : const Value<bool>.absent(),
        enableDebts: enableDebts != null
            ? Value<bool>(enableDebts)
            : const Value<bool>.absent(),
        enableBudgets: enableBudgets != null
            ? Value<bool>(enableBudgets)
            : const Value<bool>.absent(),
        enableRecurring: enableRecurring != null
            ? Value<bool>(enableRecurring)
            : const Value<bool>.absent(),
        enableTools: enableTools != null
            ? Value<bool>(enableTools)
            : const Value<bool>.absent(),
        theme: const Value<AppTheme>.absent(),
        nightReviewTime: const Value<int>.absent(),
        nightReviewEnabled: const Value<bool>.absent(),
        language: const Value<String>.absent(),
        deepseekApiKeySet: const Value<bool>.absent(),
        onboardingCompleted: const Value<bool>.absent(),
        firstLaunchAt: const Value<DateTime?>.absent(),
        isPro: const Value<bool>.absent(),
      ),
    );
  }

  Future<void> updateCycleSettings({
    bool? cycleEnabled,
    int? cycleCooldownDays,
    String? salaryCategoryId,
  }) {
    return _db.updateSettings(
      SettingsCompanion(
        currency: const Value<String>.absent(),
        cycleEnabled: cycleEnabled != null
            ? Value<bool>(cycleEnabled)
            : const Value<bool>.absent(),
        cycleCooldownDays: cycleCooldownDays != null
            ? Value<int>(cycleCooldownDays)
            : const Value<int>.absent(),
        salaryCategoryId: salaryCategoryId != null
            ? Value<String?>(salaryCategoryId)
            : const Value<String?>.absent(),
        theme: const Value<AppTheme>.absent(),
        nightReviewTime: const Value<int>.absent(),
        nightReviewEnabled: const Value<bool>.absent(),
        language: const Value<String>.absent(),
        deepseekApiKeySet: const Value<bool>.absent(),
        onboardingCompleted: const Value<bool>.absent(),
        firstLaunchAt: const Value<DateTime?>.absent(),
        isPro: const Value<bool>.absent(),
      ),
    );
  }
}
