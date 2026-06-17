# AGENTS.md — Dinerox

> **Status**: v2.2 — App version 1.3.0. Removed Play Store billing, transitioned to 100% open-source and free model. All Pro features unlocked for everyone.
> **DB schema**: v12 (Accounts, Jars, Categories, Movements, AssistantMessages, Settings, DayReviews, Budgets, RecurringMovements, Debts, FinancialCycles).
> The single source of truth is `Dinerox_Diseno_v1.md`. Read it before any implementation.

## Quick facts
- **Platform**: Android-only Flutter app
- **Users**: Single-user, offline-first, no backend
- **Money**: `int` in cents internally; format to euros only at display
- **IDs**: UUID v4 for all entities
- **Code language**: English for symbols
- **UI language**: Spanish + English (ARB-based i18n via `flutter_localizations`)
- **Theme**: light / dark / system (Material 3, custom card theme with shadows + 12px radius)

## Tech stack
| Concern | Library |
|---|---|
| ORM / local DB | `drift` (SQLite) |
| Secure storage | `flutter_secure_storage` |
| Notifications | `flutter_local_notifications` |
| Navigation | `go_router` + `Navigator.push` |
| AI model | `deepseek` via HTTP for Finny Assistant |
| State management | `flutter_riverpod` |
| Charts | `fl_chart` |


## DB schema versions
| Version | Change |
|---|---|
| v1-v11 | Base tables, settings toggles, pro features, coach marks, tools toggle |
| **v12** | **Added `FinancialCycles` table. Added `cycleEnabled`, `cycleCooldownDays`, `salaryCategoryId` to Settings** |

## Navigation patterns
- **go_router**: `/onboarding` ↔ `/main`
- **Bottom Nav Tabs (Mobile) / Side Nav (Tablet)**: Dashboard, Planes, Add (modal), Stats, Profile

## Architecture
- `lib/data/database`: Drift DB (`database.dart`, `tables.dart`).
- `lib/data/services`: Repositories and logic (MovementService, JarService, CycleService, EducationService).
- `lib/features`: Organized by feature (`dashboard`, `planes`, `tools`, `academy`, `chat`, `stats`, etc).
- `lib/app/providers.dart`: All Riverpod providers. Contains `SmartSuggestion` logic (`salary`, `bill_storm`, `budget_speed`).

## Key Domain Rules
- **Disponible** = totalBalance() − Σ(jarBalance of jars with `exclude_from_available = true`)
- **Transferencias**: Creates movements based on account and jar interactions.
- **Ciclos Financieros**: Allows tracking metrics from payday to payday instead of calendar month.

## Open Source Model
- The app is completely free, open-source, and has no backend or subscriptions.
- All former "Pro" features (Stats, Recurring Movements, Finny AI chat, unlimited jars/accounts) are now available to all users by default.
