# AGENTS.md — Dinerox

> **Status**: v1.8 — App version 1.1.4. Fixed onboarding duplicate account creation, simplified background permissions dialog, cleaned notification debug logs, and completed Android autostart support.
> **DB schema**: v8 (Accounts, Jars, Categories, Movements, AssistantMessages, Settings, DayReviews, Budgets, RecurringMovements, Debts; Movements has `toJarId`, Settings has `tutorialCompleted` + `isPro` + `language` + 8 feature toggles).
> **Next**: Monitor Play Store reviews.
> The single source of truth is `Dinerox_Diseno_v1.md`. Read it before any implementation.

## Quick facts

- **Platform**: Android-only Flutter app (target: Vivo X200 Ultra, device ID: V2454DA)
- **Users**: Single-user, offline-first, no backend
- **Money**: always `int` in cents internally; format to euros only at display; chart data converted to euros at display
- **IDs**: UUID v4 for all entities
- **Code language**: English for symbols (classes, vars, functions)
- **UI language**: Spanish + English (ARB-based i18n via `flutter_localizations`, auto-detects system locale, manual toggle in AppearanceScreen)
- **Theme**: light / dark / system (Material 3, seed: #0B1C30 deep navy, custom card theme with shadows + 12px radius)
- **Android build**: requires `isCoreLibraryDesugaringEnabled = true` + `desugar_jdk_libs:2.1.5`
- **Build command**: `flutter run -d V2454DA` (or replace with device serial)

## Tech stack

| Concern | Library |
|---|---|
| ORM / local DB | `drift` (SQLite) |
| Secure storage | `flutter_secure_storage` (Android Keystore) |
| Notifications | `flutter_local_notifications` |
| Navigation | `go_router` + `Navigator.push` |
| HTTP (v1.1+) | `http` for DeepSeek |
| AI model | `deepseek-v4-flash` (via function calling with 8 DB tools) |
| State management | `riverpod` |
| Charts (v1.2) | `fl_chart` |
| In-app purchases (P0) | `in_app_purchase` (Google Play Billing Library v7) |
| Internationalization (I1) | `flutter_localizations` + `intl` (ARB files in `lib/l10n/`) |
| File export | `file_picker` |

## Milestone progress

| Milestone | Status | Notes |
|---|---|---|
| H0 — Setup proyecto | Done | Dependencies, project structure |
| H1 — Modelo de datos | Done | 9 tables + enums, CRUD, seedDefaults, migrations up to v6 |
| H2 — Onboarding + primera cuenta | Done | 5 screens (O1/O2/O3/OPro/ORestore), go_router, accountsProvider |
| H3 — Movimientos CRUD | Done | AddMovementScreen (modal), numpad, category picker, toast |
| H4 — Dashboard completo | Done | Balance card + variation, cash flow, recent 5, empty state |
| H5 — Lista + detalle + editar + borrar | Done | MovementsListScreen (filters), MovementDetailScreen, edit/delete |
| H6 — Cuentas múltiples + transferencia | Done | AccountsListScreen, AccountFormScreen, transfer type, account picker |
| H7 — Huchas | Done | JarsListScreen, JarFormScreen, jar picker, available balance calc |
| H8 — Mover dinero entre huchas | Done | JarDetailScreen, MoveMoneyScreen (expense+income pair) |
| H9 — Night review + notificaciones | Done | NotificationsService, NightReviewScreen, unreviewed-days banner |
| H10 — Ajustes + Perfil + Categorías + Tema | Done | Profile, API key, appearance (theme/lang/currency), notifications settings, about, categories CRUD, theme switching |
| H11 — Polishing | Done | Bottom nav tabs with glassmorphism, stats, edge cases |
| H12 — Visual redesign | Done | Adapted all screens to mockup design system while keeping M3 |
| H13 — Stats v1.2 | Done | Net worth line chart, category doughnut, period selector, rule-based insight |
| H14 — Architecture hardening | Done | Service layer (9 services), shared map builders |
| H15 — Layout hardening | Done | Flex overflow prevention on all Row children, TextField constraints, note in movement tile |
| F0-F5 — Finny v1.1 | Done | FinnyService, 8 DB tools, ChatScreen, FinnyOnboardingScreen, streaming, sessions |
| **P0** — Google Play billing | **Done** | `ProLicenseService` (buy + restore + persistent listener), `isProProvider`, DB flag `isPro` |
| **P1** — Freemium gating | **Done** | Free limits: 1 account, 3 jars, no custom categories. Pro-locked: Stats, Presupuestos, Recurrentes, Finny, Export. UpgradeScreen + ProRequiredDialog. Debug bypass (`kDebugMode`) |
| **I1** — Internationalization | **Done** | ARB-based i18n: `app_es.arb` + `app_en.arb` (~360 keys each), `currentLocaleProvider`, auto-detect system locale, AppearanceScreen toggle |
| **E1** — Movement Explorer | **Done** | Advanced filter system (text, type, date range, amount range, category/account/jar multi-select, sort), FilterBottomSheet, active chips, summary row, results list with "Ver más" |
| **S1** — Stability & Post-Play Store fixes | **Done** | Removed `SCHEDULE_EXACT_ALARM`, async background init (`_initBackgroundServices`), fixed black-screen-on-second-launch |
| **Q1** — QoL improvements v1.1 | **Done** | Haptic feedback (NumPad, charts), clipboard detection in AddMovementScreen, Hero animations (jars), calculator NumPad (4-col, +/−/=/,), Swipe-to-Action in movement tiles (duplicate→right / delete+undo→left), Emotional Traffic Light for budgets (BlinkingDot >90%) |
| **IAP-H** — Google Play Billing hardening | **Done** | `onProUnlocked` callback fixes silent background unlock, empty-list restore detection, `productPriceProvider` converted to `FutureProvider`, `PurchaseStatus.canceled` handling, `ref.onDispose` on service |

## Naming rules

| Concept | UI term (es) | UI term (en) | Code term |
|---|---|---|---|
| Physical money location | **Cuenta** | Account | `Account` |
| Mental money jar | **Hucha** | Jar | `Jar` |
| Financial operation | **Movimiento** | Movement | `Movement` |
| AI assistant | **Finny** | Finny | — |
| Spendable balance | **Disponible** | Available | computed: `availableBalance()` |

**Never**: "frasco", "jar", "banco", "transacción" in UI. Pick one term and stick.

## Architecture

```
lib/
├── main.dart                         → app bootstrap + IAP init + debug Pro bypass
├── l10n/
│   ├── app_es.arb                    → ~350 Spanish strings (template)
│   ├── app_en.arb                    → ~350 English translations
│   ├── app_localizations.dart        → Auto-generated (flutter gen-l10n)
│   └── app_localizations_en.dart     → Auto-generated
├── app/
│   ├── providers.dart                → All Riverpod providers + service providers
│   └── router.dart                   → go_router (onboarding ↔ dashboard)
├── core/
│   ├── finny_context.dart            → System prompt builder + compact/on-demand snapshots
│   ├── finny_query_analyzer.dart     → Detects 12 query types from user input
│   ├── finny_tools.dart              → 8 DB function definitions + FinnyToolExecutor
│   ├── formatters/
│   │   └── currency_formatter.dart   → formatCents, parseToCents
│   ├── icon_resolver.dart            → iconDataFromString, colorFromHex, accountIconOptions
│   └── notifications_service.dart    → FlutterLocalNotifications init, schedule, permissions
├── data/
│   ├── database/
│   │   ├── tables.dart               → 9 drift tables + enums
│   │   ├── database.dart             → AppDatabase + all DAO methods (schema v6)
│   │   └── database.g.dart           → Generated drift code
│   ├── models/
│   │   └── user_profile.dart         → UserProfile (name, occupation, income, personality, goals)
│   └── services/
│       ├── account_service.dart      → Save/archive account (+ Free limit: 1 account)
│       ├── backup_service.dart       → Export/import DB file + auto-backup on pause
│       ├── budget_service.dart       → Save/delete budget
│       ├── category_service.dart     → Save/delete/archive category (+ Free limit: no new categories)
│       ├── debt_service.dart         → Save/delete debt, record payment
│       ├── finny_service.dart        → DeepSeek HTTP + streaming + function calling + session CRUD
│       ├── jar_service.dart          → Save/delete jar, move money (+ Free limit: 3 jars)
│       ├── movement_service.dart     → Save/delete movement (validation, roundup, jar balance)
│       ├── pro_license_service.dart  → IAP purchase + restore + persistent listener + onProUnlocked callback
│       ├── profile_service.dart      → UserProfile JSON persistence
│       ├── recurring_service.dart    → Save/delete recurring, generateDueMovements
│       └── settings_service.dart     → Update theme/notifications/language, markProUnlocked, feature flags
├── features/
│   ├── accounts/
│   │   ├── accounts_list_screen.dart
│   │   └── account_form_screen.dart
│   ├── budgets/
│   │   ├── budget_colors.dart         → getBudgetColor palette + BlinkingDot animation widget
│   │   ├── budget_form_screen.dart
│   │   ├── budget_overview_card.dart  → Uses getBudgetColor for emotional coloring
│   │   ├── budgets_list_content.dart  → BlinkingDot alert when consumption > 90%
│   │   └── budgets_list_screen.dart
│   ├── categories/
│   │   ├── categories_screen.dart
│   │   └── category_form_screen.dart
│   ├── chat/
│   │   ├── chat_screen.dart
│   │   ├── finny_onboarding_screen.dart
│   │   └── widgets/
│   │       ├── chat_bubble.dart
│   │       ├── chat_input_bar.dart
│   │       ├── floating_chat_bar.dart
│   │       └── session_drawer.dart
│   ├── dashboard/
│   │   ├── dashboard_page.dart        → Main "Inicio" with Pro-gated Finny card
│   │   ├── balance_card.dart
│   │   ├── cash_flow_card.dart
│   │   ├── empty_dashboard.dart
│   │   ├── finny_insight_card.dart
│   │   └── quick_access_cards.dart
│   ├── debts/
│   │   ├── debt_form_screen.dart
│   │   └── debts_list_content.dart
│   ├── jars/
│   │   ├── jar_detail_screen.dart
│   │   ├── jar_form_screen.dart
│   │   ├── jar_picker.dart
│   │   ├── jars_list_content.dart
│   │   ├── jars_list_screen.dart
│   │   └── move_money_screen.dart
│   ├── movements/
│   │   ├── add_movement_screen.dart    → Create/edit movement (modal, calculator numpad, type toggle, roundup, clipboard detection)
│   │   ├── movement_detail_screen.dart
│   │   ├── movements_list_screen.dart
│   │   ├── account_picker.dart
│   │   └── category_picker.dart
│   ├── night_review/
│   │   └── night_review_screen.dart
│   ├── onboarding/
│   │   ├── onboarding_page.dart
│   │   ├── o1_welcome_screen.dart
│   │   ├── o2_create_account_screen.dart
│   │   ├── o3_ready_screen.dart
│   │   ├── o_pro_screen.dart           → Pro upgrade offer during onboarding
│   │   └── o_restore_screen.dart
│   ├── planes/
│   │   └── planes_shell.dart           → Sub-shell with Jars/Debts/Budgets/Recurring tabs (Pro-gated)
│   ├── profile/
│   │   ├── profile_screen.dart         → Sections: Pro, Finances, Assistant, Settings, Data, Info
│   │   ├── about_screen.dart
│   │   ├── api_key_screen.dart         → DeepSeek API key management
│   │   ├── appearance_screen.dart      → Theme + Language (es/en) + Currency
│   │   └── notifications_settings_screen.dart
│   ├── recurring/
│   │   ├── recurring_form_screen.dart
│   │   └── recurring_list_content.dart
│   ├── settings/
│   │   └── feature_toggles_screen.dart → 8 visibility toggles
│   ├── shell/
│   │   └── main_shell.dart             → 5-tab bottom nav (Stats tab Pro-locked, FloatingChatBar Pro-gated)
│   ├── stats/
│   │   ├── stats_screen.dart           → Net worth + category charts + MovementExplorer section
│   │   ├── movement_filter.dart        → MovementFilter model + applyMovementFilter()
│   │   └── widgets/
│   │       ├── filter_bottom_sheet.dart → Advanced filter UI (text, type, dates, amount, categories, etc.)
│   │       └── movement_explorer_section.dart → Filtered results with chips + summary + list
│   └── upgrade/
│       └── upgrade_screen.dart         → UpgradeScreen + showProRequiredDialog()
└── shared/
    ├── helpers/
    │   └── map_builders.dart           → Shared categoriesById, accountsById, jarsById
    └── widgets/
        ├── fade_in_list.dart
        ├── finny_avatar.dart
        ├── movement_tile.dart          → Dismissible Swipe-to-Action: duplicate (→) / delete+undo (←)
        └── num_pad.dart               → 3-col basic OR 4-col calculator mode (+/−/=/,)
```

## Navigation patterns

Two systems coexist:
- **go_router**: `/onboarding` ↔ `/main` with redirect guard based on `onboardingCompletedProvider`
- **Navigator.push**: All other screens (modals, details, forms) pushed imperatively on top of the shell

Key routes:
```
/                → redirects to /onboarding or /main
/onboarding      → OnboardingPage (PageView: O1/O2/O3/OPro/O3)
/main            → MainShell (BottomNavigationBar with 5 tabs)
```

Bottom nav tabs:
```
🏠 Inicio/Home     → DashboardPage
🚩 Planes/Plans    → PlanesShell (sub-tabs: Huchas, Deudas, Presup., Recurr.)
➕ Añadir/Add      → opens AddMovementScreen modal (doesn't switch tab)
📊 Stats           → StatsScreen (Pro-locked: shows lock + dialog if Free)
👤 Perfil/Profile  → ProfileScreen
```

Modal screens (pushed via Navigator):
- `AddMovementScreen` (fullscreenDialog: true)
- `MoveMoneyScreen` (fullscreenDialog: true)
- `NightReviewScreen` (fullscreenDialog: true)
- `UpgradeScreen` (full Pro pitch)
- `AccountFormScreen`, `JarFormScreen`, `CategoryFormScreen`
- `BudgetFormScreen`, `DebtFormScreen`, `RecurringFormScreen`
- `MovementDetailScreen`, `MovementsListScreen`
- `JarDetailScreen`, `AccountsListScreen`
- `ApiKeyScreen`, `AppearanceScreen`, `NotificationsSettingsScreen`, `AboutScreen`
- `FeatureTogglesScreen`, `CategoriesScreen`
- `ChatScreen`, `FinnyOnboardingScreen`

## Key providers

### Foundation
| Provider | Type | Watches | Returns |
|---|---|---|---|
| `databaseProvider` | Provider | — | `AppDatabase` |
| `movementServiceProvider` | Provider | — | `MovementService` |
| `jarServiceProvider` | Provider | — | `JarService` |
| `accountServiceProvider` | Provider | — | `AccountService` |
| `categoryServiceProvider` | Provider | — | `CategoryService` |
| `settingsServiceProvider` | Provider | — | `SettingsService` |
| `budgetServiceProvider` | Provider | — | `BudgetService` |
| `debtServiceProvider` | Provider | — | `DebtService` |
| `recurringServiceProvider` | Provider | — | `RecurringService` |
| `proLicenseServiceProvider` | Provider | — | `ProLicenseService` (persistent, `ref.onDispose` wired, `onProUnlocked` callback bumps `settingsVersionProvider`) |
| `secureStorageProvider` | Provider | — | `FlutterSecureStorage` |
| `finnyServiceProvider` | Provider | — | `FinnyService` |
| `profileServiceProvider` | Provider | — | `ProfileService` |

### State
| Provider | Type | Default | Purpose |
|---|---|---|---|
| `onboardingCompletedProvider` | StateProvider | `false` | go_router guard |
| `movementsVersionProvider` | StateProvider | `0` | Bumped on any DB mutation; triggers re-fetches |
| `settingsVersionProvider` | StateProvider | `0` | Bumped on settings/language changes |
| `currentThemeProvider` | StateProvider | `AppTheme.system` | Reactive, triggers MaterialApp rebuild |
| `statsPeriodProvider` | StateProvider | `StatsPeriod.monthly` | Chart period selector |
| `movementFilterProvider` | StateProvider | `MovementFilter()` | Explorer filter state |
| `chatVersionProvider` | StateProvider | `0` | Chat mutations |
| `activeSessionProvider` | StateProvider | `String?` | Current chat session |
| `isStreamingProvider` | StateProvider | `false` | Chat streaming state |
| `dashboardInsightTextProvider` | StateProvider | `''` | Manual refresh only |
| `dashboardInsightLoadingProvider` | StateProvider | `false` | Insight loading |
| `nightReviewInsightVersionProvider` | StateProvider | `0` | Insight invalidation |
| `userProfileProvider` | StateProvider | `UserProfile?` | Finny personality profile |

### Future (data)
| Provider | Watches | Returns |
|---|---|---|
| `accountsProvider` | `movementsVersion` | `List<AccountData>` |
| `activeAccountsProvider` | `accountsProvider` | filtered non-archived |
| `categoriesProvider` | `movementsVersion` | `List<CategoryData>` |
| `jarsProvider` | `movementsVersion` | `List<JarData>` |
| `isProProvider` | `settingsVersion` | `bool` (from DB `Settings.isPro`, debug always true) |
| `currentLocaleProvider` | `settingsVersion` | `Locale('es')` or `Locale('en')`, fallback to system |
| `hasApiKeyProvider` | `settingsVersion` | `bool` |
| `featureFlagsProvider` | `settingsVersion` | `SettingsData` |
| `currentBalanceProvider.family(id)` | `movementsVersion` | per-account balance |
| `totalBalanceProvider` | `movementsVersion` | total across all accounts |
| `availableBalanceProvider` | `movementsVersion` | total − Σ(excluded jars) |
| `recentMovementsProvider` | `movementsVersion` | last 5 movements |
| `monthlyCashFlowProvider` | `movementsVersion` | `(income, expense)` for current month |
| `balanceStartOfMonthProvider` | `movementsVersion` | balance at month start |
| `jarBalanceProvider.family(id)` | `movementsVersion` | single jar balance |
| `jarMovementsProvider.family(id)` | `movementsVersion` | movements for a jar |
| `todayMovementsProvider.family(date)` | `movementsVersion` | movements for a date |
| `unreviewedDatesProvider` | `movementsVersion` | unreviewed dates |
| `netWorthHistoryProvider.family(period)` | `movementsVersion` | balance history for chart |
| `categorySpendingProvider.family(period)` | `movementsVersion` | category breakdown |
| `budgetsProvider` | `movementsVersion` | `List<BudgetData>` |
| `budgetSpendingProvider.family(id)` | `movementsVersion` | spending for a budget |
| `recurringMovementsProvider` | `movementsVersion` | `List<RecurringMovementData>` |
| `debtsProvider` | `movementsVersion` | `List<DebtData>` |
| `debtPaidProvider.family(id)` | `movementsVersion` | amount paid for a debt |
| `debtMovementsProvider.family(id)` | `movementsVersion` | movements for a debt |
| `chatSessionsProvider` | `chatVersion` | `List<SessionInfo>` |
| `chatMessagesProvider.family(sessionId)` | `chatVersion` | `List<AssistantMessageData>` |
| `nightReviewInsightProvider.family(date)` | `nightReviewInsightVersion` | AI insight text |
| `explorerResultsProvider` | `movementFilter` + `movementsVersion` | Filtered `List<MovementData>` |
| `productPriceProvider` | — | `({String price, String currency})` — FutureProvider, waits up to 8 s for Play Store price |

## Database methods (notable)

- `accountBalance(id)` — initial + income − expense ± transfers
- `totalBalance()` — sum of all account balances
- `availableBalance()` — totalBalance − Σ(jarBalance of excluded jars)
- `jarBalance(jarId)` — Σ(income − expense) for jar movements
- `movementsForJar(jarId)` — movements linked to a jar (sorted by date)
- `lastMovements(limit)` — latest N movements
- `filteredMovements(from, to)` — date range filter
- `allMovements()` — all movements (used by Movement Explorer)
- `cashFlowForMonth(year, month)` — income/expense sums for a month (excludes movements without categoryId)
- `accountBalanceAt(accountId, cutoff)` / `totalBalanceAt(cutoff)` — balance at a point in time
- `dayReviewByDate(date)` — check if a specific day has been reviewed
- `upsertDayReview(date)` — mark a day as reviewed
- `unreviewedDates()` — list dates with movements not yet reviewed (excludes today)
- `ensureSettings()` — returns `SettingsData`, creates default row if missing (single-row table)
- `allBudgets()`, `allRecurringMovements()`, `allDebts()`, `allCategories()` — list all

## DB schema versions

| Version | Change |
|---|---|
| v1 | Base: Accounts, Jars, Categories, Movements, AssistantMessages, Settings (with `language` column) |
| v2 | Added DayReviews |
| v3 | Added Budgets, RecurringMovements |
| v4 | Added Debts, `movements.debtId` |
| v5 | Added 8 feature toggle columns to Settings |
| **v6** | **Added `Settings.isPro` (bool, default false)** |

## Key domain rules

- **Disponible** = totalBalance() − Σ(jarBalance of jars with `exclude_from_available = true`)
- **Transfer** between accounts: creates 1 Movement with `type=transfer`, `accountId` (source) + `toAccountId` (dest). Amount is positive. `accountBalance()` handles both sides.
- **Jar transfer** (move money): creates 2 Movements — expense from source jar + income to dest jar, same account → net account effect = 0
- **Account↔jar transfer**: creates 2 Movements — expense without jar (from account) + income with jar (to jar), net account = 0, jar increases
- **Reclassification movements**: movements without `categoryId` are internal reclassifications (jar transfers, roundup). They are excluded from cash flow and night review summaries.
- **Roundup**: when enabled on an expense, the amount is rounded up to the next euro. The original amount is recorded as the expense; the difference is moved to a "Redondeo" jar (auto-created, `excludeFromAvailable = true`). Handled by `MovementService`.
- **Expense**: subtracts from account AND from jar (if `jarId` set)
- **Income**: adds to account AND to jar (if `jarId` set)
- **Default categories** are seeded on first DB creation (10 categories, see `seedDefaults()`)
- **Archiving** accounts/jars preserves movements; archived items are hidden by default
- **AddMovementScreen** supports 4 modes: `existing` (edit), `initialType` (preset type), `initialDate` (pre-fill date), or neither (new with default expense)

## Freemium model (P0-P1)

### Features matrix

| Feature | Free | Pro (4.99 €) |
|---|---|---|
| Bank accounts | 1 | Unlimited |
| Jars | 3 | Unlimited |
| Movements | Full history | Full history |
| Categories | 10 defaults | Unlimited custom |
| Budgets | ❌ | ✅ |
| Recurring movements | ❌ | ✅ |
| Statistics | ❌ (locked tab) | ✅ |
| CSV Export | ❌ | ✅ |
| Finny AI Assistant | ❌ | ✅ |
| Night review | ✅ | ✅ |
| Ads | Never | Never |

### Architecture

- **`ProLicenseService`**: wraps `in_app_purchase`. Persistent `purchaseStream` listener in constructor auto-acknowledges and marks `isPro=true` in DB. Accepts `onProUnlocked: VoidCallback?` — invoked after `_markPro()` to notify Riverpod.
- **`isProProvider`**: `FutureProvider<bool>` watching `settingsVersion`. Returns `Settings.isPro`.
- **`productPriceProvider`**: `FutureProvider<({String price, String currency})>` — waits up to 8 s for Play Store localized price via `ProLicenseService.getProductPrice()`. Falls back to `'4,99 €'`.
- **Debug bypass**: in `main()`, if `kDebugMode && !settings.isPro` → auto-unlocks Pro.
- **Service gates**: `AccountService.saveAccount()`, `JarService.saveJar()`, `CategoryService.saveCategory()` return `success: false` with `PRO_LIMIT:FeatureName:...` prefix when Free limit is hit.
- **UI gates**: Form screens detect `PRO_LIMIT:` prefix and call `showProRequiredDialog()`. Nav tabs show lock icon and trigger dialog. `FloatingChatBar` hidden if `!isPro`.
- **`showProRequiredDialog(context, featureName, ref)`**: shows feature list + "Desbloquear Pro" → `UpgradeScreen`.
- **`UpgradeScreen`**: feature comparison, 4.99€ price (localized from Play Store), purchase button, restore button.
- **Restore**: "Restaurar compra" in ProfileScreen + UpgradeScreen calls `ProLicenseService.restorePurchases()`. Empty-list response = no purchases found (no more 60-second wait).

## Internationalization (I1)

- **ARB-based**: `lib/l10n/app_es.arb` (template, ~350 keys) + `lib/l10n/app_en.arb` (~350 keys).
- **`l10n.yaml`** at project root configures `flutter gen-l10n`. Output: `app_localizations.dart`.
- **`currentLocaleProvider`**: reads `Settings.language` from DB. On first launch (no user choice), falls back to `PlatformDispatcher.instance.locale` (system language).
- **Language toggle**: AppearanceScreen → Idioma → Español / English. Writes to DB + bumps `settingsVersionProvider` → `currentLocaleProvider` re-fetches → `MaterialApp.router` rebuilds with new locale.
- **Key naming convention**: `snake_case` grouped by feature domain (`common_*`, `shell_*`, `dashboard_*`, `movement_*`, `filter_*`, `stats_*`, `profile_*`, `upgrade_*`, ...).
- **Usage**: `final l10n = AppLocalizations.of(context)!;` in build methods, then `l10n.someKey`.
- **PRO_LIMIT strings** (service-level, not in ARB): format `PRO_LIMIT:FeatureName:UserMessage`. Parsed by form screens to extract feature name for dialog title.

## Movement Explorer (E1)

- **Model**: `MovementFilter` (10 filter fields + sort order) + `MovementSortOrder` enum. Immutable with `copyWith()`. `hasActiveFilters` and `briefDescription` helpers.
- **Filtering**: `applyMovementFilter()` — pure function, filters in-memory (all movements fetched once from DB).
- **Provider**: `movementFilterProvider` (StateProvider) + `explorerResultsProvider` (FutureProvider watching filter + movementsVersion).
- **UI**: `FilterBottomSheet` (draggable, 8 sections: search, type, dates, amount, categories, accounts, jars, sort). `MovementExplorerSection` (active chips row, summary bar with income/expense/count, MovementTile list with "Ver más" pagination every 20 items).
- **Location**: bottom of StatsScreen, below charts and insight banner.

## Finny architecture (v1.1)

### Function calling flow
1. User sends message → compact snapshot (~200 tokens) always included in system prompt
2. DeepSeek receives 8 available DB tools (`FinnyTools.definitions`)
3. If Finny needs data → calls tool(s) via `FinnyToolExecutor` (queries SQLite directly)
4. Tool results injected into conversation → second API call (streaming) → token-by-token response
5. No tool calls needed → single streaming response

### 8 tools available
| Tool | What it queries |
|---|---|
| `getMovimientos` | Movements by date, category, text search, type, with limit |
| `getGastoPorCategoria` | Category spending breakdown for a month |
| `getHucha` | Single jar detail: balance, goal, recent movements |
| `getHuchas` | All active jars summary with balances |
| `getPresupuestos` | Budget status with overspend warnings (>80%) |
| `getFlujoCaja` | Income/expense for one or more months |
| `getRecurrentes` | All recurring movements with estimated monthly impact |
| `getSaldoCuentas` | Per-account balances and available balance |

### Chat UI features
- **FloatingChatBar**: two-state (passive hint → active TextField on tap), prevents keyboard auto-open. Hidden if `!isPro`.
- **ChatBubble**: thinking dots animation, typewriter streaming text, `**bold**` markdown parsing
- **SessionDrawer**: CRUD with swipe-to-delete, auto-named from first message
- **FinnyOnboardingScreen**: 7-step chat-style profile setup (name, occupation, income, personality, goals)

## Services layer

Services wrap `AppDatabase` and centralize business logic:

| Service | Key methods |
|---|---|
| `MovementService` | `saveMovement()` — validation, jar balance check, edit/insert branching, roundup (3 movements), Redondeo jar auto-creation |
| `JarService` | `saveJar()` (+ Free 3-jar limit), `deleteJar()`, `moveMoney()` (jar↔jar), `moveFromAccountToJar()` |
| `AccountService` | `saveAccount()` (+ Free 1-account limit), `archiveAccount()` |
| `CategoryService` | `saveCategory()` (+ Free no-new-categories limit), `deleteCategory()`, `toggleArchive()` |
| `SettingsService` | `update()` (theme/time/notifications/language), `markApiKeySet()`, `markProUnlocked()`, `updateFeatureFlag()` |
| `BudgetService` | `saveBudget()`, `deleteBudget()` |
| `DebtService` | `saveDebt()`, `deleteDebt()`, `recordPayment()` |
| `RecurringService` | `saveRecurring()`, `deleteRecurring()`, `generateDueMovements()` (on startup) |
| `BackupService` | `exportToDirectory()`, `exportToDownloads()`, `importFromFile()`, `autoBackup()` (on app pause), `restoreForOnboarding()` |
| `ProLicenseService` | `purchasePro()`, `restorePurchases()`, `isPro` getter, `isStoreAvailable`, `getProductPrice()` — Google Play Billing wrapper with `onProUnlocked` callback |
| `FinnyService` | `sendMessageStream()`, `generateDashboardInsight()`, `generateNightReviewInsight()`, session CRUD |
| `ProfileService` | `load()`, `save()`, `delete()` — UserProfile JSON persistence |

## UI patterns

- **Full-screen modals**: `Navigator.push(MaterialPageRoute(fullscreenDialog: true))`
- **Bottom sheets**: `showModalBottomSheet(isScrollControlled: true)` for pickers and filter panel
- **Forms**: `GlobalKey<FormState>` + `TextFormField` + `validator`
- **Cards**: Container with shadow `rgba(15,23,42,0.05)`, blur 20, 0/4 offset; rounded 16px; subtle border `outlineVariant 0.25 alpha`; gradient blob decorations on balance/jar cards
- **Bottom nav**: `BackdropFilter` glassmorphism (sigma 12), rounded top 24px, active tab highlight. Lock icon + "PRO" badge on locked tabs.
- **Amount display**: large `displaySmall` in center of AddMovementScreen, color-coded (green income, red expense, blue transfer). Shows pending expression `A op B` while calculator is active.
- **Colors**: emerald green `#006C49` for income/growth, error red `#BA1A1A` for expenses, deep navy `#0B1C30` for primary, gold `#D4A017` for Pro badges/locks, amber `#2A1700` for tertiary
- **Budget colors**: `getBudgetColor(ratio)` → green `#10B981` (<0.7), amber `#F59E0B` (0.7–0.9), red `#EF4444` (>0.9). `BlinkingDot` widget pulses when >0.9.
- **Custom numpad**: `NumPad` widget — 3-col basic mode or 4-col calculator mode (pass `onPlus/onMinus/onEqual/onDecimal`). Digits build cents from right: `amountCents = amountCents * 10 + digit`.
- **Swipe-to-Action**: `Dismissible` in `MovementTile`. Right swipe (green) = duplicate to today; Left swipe (red) = delete with SnackBar undo.
- **Auto-refresh**: `movementsVersionProvider` is incremented on any DB mutation; dependent FutureProviders re-fetch
- **whenData in build**: Sets state for auto-selection (account, category, jar). OK pattern for this scale.
- **Tab swipe**: `MainShell` uses `GestureDetector` for horizontal swipe to navigate between tabs (skips "Añadir", blocks locked tabs)
- **Type swipe**: `AddMovementScreen` type selector supports horizontal drag to cycle expense/income/transfer
- **Single-account mode**: When only 1 account exists, account-related UI is hidden
- **Movement notes**: displayed in movement tiles below the time/badges row, in muted gray
- **Pro lock pattern**: Locked tabs show `Icons.lock` badge + "PRO" label. Tap → `showProRequiredDialog()`. Swipe also gated.
- **i18n pattern**: `final l10n = AppLocalizations.of(context)!` at top of build method; all user strings via `l10n.keyName`

## Gotchas / Reglas duras

### Forms y edición
- **Siempre cargar todos los campos en `initState`** al editar un registro existente
- **El `_formValid` de transferencias debe validar destino**: si `_destIsJar` true → `_selectedToJar != null`; si false → `_selectedToAccount != null`
- **Al cambiar tipo (expense↔transfer)**, limpiar `_selectedCategory = null`

### SnackBars y navegación
- **SnackBar antes de `Navigator.pop()`**: el SnackBar se ejecuta en el contexto de la ruta actual
- **Evitar doble incremento de `movementsVersionProvider`**: un solo responsable

### Colores
- **`Colors.orange`, `Colors.green`, etc. no se adaptan a tema oscuro.** Usar `Color.lerp()` o colores del `ColorScheme`
- **No forzar `secondary` globalmente** — dejar que M3 genere su paleta

### Value / drift
- **`const Value.absent()` en `copyWith` preserva el valor existente.** Para limpiar un campo nullable, pasar `Value(null)`
- **`DateTime(year, month, day)` overflowea** — usar `DateTime(year, month + 1, 0).day` para último día del mes

### Recurrentes
- **`_nextDate` monthly**: clamp al último día del mes
- **`_nextDate` yearly**: clamp Feb 29 a 28 si año no bisiesto
- **`generateDueMovements`**: generar en `next`, no en `r.date`

### Single-account mode
- **Si solo hay 1 cuenta activa**, ocultar pickers, badges, y chip destino en transferencia

### Finny / chat
- **SingleTickerProviderStateMixin solo soporta 1 AnimationController** — usar `TickerProviderStateMixin` para múltiples
- **No modificar providers en `initState`** → usar `PostFrameCallback`
- **Evitar auto-foco en FloatingChatBar**: dos estados (pasivo sin TextField, activo con requestFocus)
- **Snapshot financiero en system prompt**, no en user messages
- **Tools ejecutadas contra SQLite local**; primera llamada no-streaming, respuesta final streameada

### In-App Purchases (Google Play Billing)
- **Un solo listener autorizado para acknowledge**: `_onPurchaseUpdate` persistente. Listeners temporales solo resuelven su `Completer`
- **ProLicenseService debe estar vivo desde el arranque**: `ref.watch(proLicenseServiceProvider)` durante onboarding
- **`completePurchase()` = `acknowledgePurchase()`** en Android para no-consumibles — obligatorio
- **PBL 7.0.0** activa `enablePendingPurchases` por defecto
- **Firma de producción**: `.jks` y `key.properties` en `.gitignore`
- **`onProUnlocked` callback es obligatorio** en `proLicenseServiceProvider`: sin él la UI no refleja compras silenciosas (background/reinstall)
- **`restorePurchases` lista vacía**: cuando Play Store emite `[]`, es señal de "no hay compras" — resolver el Completer inmediatamente
- **`productPriceProvider` es `FutureProvider`**: no usar `Provider` síncrono para precio de Play Store (llega async)
- **`PurchaseStatus.canceled`**: manejar explícitamente — es distinto de error; mostrar mensaje apropiado
- **Timeout de restore**: 30 s (no 60 s) — Play Store responde en <5 s en condiciones normales

### Freemium
- **PRO_LIMIT format**: `PRO_LIMIT:FeatureName:UserMessage`. Parse: `split(':')[1]` = feature name for dialog title
- **Free limits enforced in services**, not in UI: services return `success: false` with PRO_LIMIT message
- **Debug bypass**: `kDebugMode` auto-unlocks Pro in `main()` — never reaches production builds
- **Pro-locked tabs**: MainShell index 3 (Stats), PlanesShell budgets/recurring sub-tabs. Lock applies on both tap AND swipe

### Internationalization (i18n)
- **ARB keys must be valid Dart identifiers**: lowercase, snake_case, no special characters except `_`
- **`intl: ^0.20.2`** required because `flutter_localizations` SDK depends on it
- **`flutter: generate: true`** must be inside the `flutter:` section of pubspec.yaml
- **`currentLocaleProvider`** returns `Locale('es')` as fallback when settings are loading
- **Language field** stored in `Settings.language` ('es'/'en'), written by `AppearanceScreen`, triggers `settingsVersionProvider++`
- **Don't add new strings as literals** — always add to both ARB files and use `l10n.keyName`
- **Interpolated strings** use ARB placeholders: `"key": "Text {param}"` accessed as `l10n.key(param)`

### Movement Explorer
- **Filtering is in-memory**: `allMovements()` from DB, filtered by `applyMovementFilter()`. Fine for single-user.
- **`MovementSortOrder.label`** accepts `AppLocalizations` parameter for i18n
- **Pagination**: 20 items per page with "Ver más" button

## Prohibited
- ❌ No bank/PSD2 connections. The app is manual by design.
- ❌ No hardcoded emoji as icons — use Material Icons via `iconDataFromString()`.
- ❌ Never change DB schema without proper migration — data must survive.
- ❌ Never use `DateTime.now()` in `const` widget constructors.
- ❌ Never add hardcoded user-visible strings — always go through ARB/l10n.
- ❌ Never acknowledge purchases outside `ProLicenseService._onPurchaseUpdate`.
- ❌ Never use `Provider` (sync) for Play Store prices — always `FutureProvider` via `getProductPrice()`.
- ❌ Never call `isAvailable()` without `await` and discarding the result.

## Versioning policy

Every change requires a version bump in all of:
- `pubspec.yaml`: `version: X.Y.Z+BUILD`
- ARB files: `about_version` key in both `app_es.arb` and `app_en.arb`

Rules:
- **Major features** (new module, significant functionality): bump second digit (`1.0.0` → `1.1.0`), reset third digit to 0
- **Bug fixes / minor changes**: bump third digit (`1.0.0` → `1.0.1`)
- **First digit**: only changed by explicit user instruction

