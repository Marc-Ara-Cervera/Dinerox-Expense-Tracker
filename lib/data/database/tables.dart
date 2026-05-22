import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

// ---------------------------------------------------------------------------
// Enums
// ---------------------------------------------------------------------------

enum CategoryType { expense, income, both }

enum MovementType { expense, income, transfer }

enum AssistantRole { user, assistant }

enum AppTheme { light, dark, system }

enum RecurrenceType { daily, weekly, monthly, yearly }

// ---------------------------------------------------------------------------
// Tables
// ---------------------------------------------------------------------------

@DataClassName('AccountData')
class Accounts extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get initialBalance => integer()();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('JarData')
class Jars extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get goalAmount => integer().nullable()();
  DateTimeColumn get goalDate => dateTime().nullable()();
  BoolColumn get excludeFromAvailable => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CategoryData')
class Categories extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  TextColumn get color => text()();
  IntColumn get type => integer().map(const CategoryTypeConverter())();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MovementData')
class Movements extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  IntColumn get amount => integer()();
  IntColumn get type => integer().map(const MovementTypeConverter())();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get accountId => text()();
  TextColumn get toAccountId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get jarId => text().nullable()();
  TextColumn get toJarId => text().nullable()();
  TextColumn get debtId => text().nullable()();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AssistantMessageData')
class AssistantMessages extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  IntColumn get role => integer().map(const AssistantRoleConverter())();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
  TextColumn get sessionId => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DayReviewData')
class DayReviews extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  DateTimeColumn get date => dateTime()();
  DateTimeColumn get reviewedAt => dateTime().clientDefault(() => DateTime.now())();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('BudgetData')
class Budgets extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get categoryId => text()();
  IntColumn get amount => integer()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DebtData')
class Debts extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  TextColumn get name => text()();
  TextColumn get icon => text()();
  IntColumn get totalAmount => integer()();
  IntColumn get monthlyPayment => integer()();
  IntColumn get paymentDay => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('RecurringMovementData')
class RecurringMovements extends Table {
  TextColumn get id => text().clientDefault(() => const Uuid().v4())();
  IntColumn get amount => integer()();
  IntColumn get type => integer().map(const MovementTypeConverter())();
  DateTimeColumn get date => dateTime()();
  TextColumn get note => text().nullable()();
  TextColumn get accountId => text()();
  TextColumn get toAccountId => text().nullable()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get jarId => text().nullable()();
  IntColumn get recurrenceType => integer().map(const RecurrenceTypeConverter())();
  DateTimeColumn get lastGeneratedDate => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SettingsData')
class Settings extends Table {
  TextColumn get currency => text().withDefault(const Constant('EUR'))();
  TextColumn get language => text().withDefault(const Constant('es'))();
  IntColumn get theme => integer().map(const AppThemeConverter()).withDefault(const Constant(2))(); // system
  BoolColumn get nightReviewEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get nightReviewTime => integer().withDefault(const Constant(1260))(); // 21:00 = 1260 min
  BoolColumn get deepseekApiKeySet => boolean().withDefault(const Constant(false))();
  BoolColumn get onboardingCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get tutorialCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get firstLaunchAt => dateTime().nullable()();

  // Feature toggles
  BoolColumn get showDashboardPlanes => boolean().withDefault(const Constant(true))();
  BoolColumn get showDashboardCashFlow => boolean().withDefault(const Constant(true))();
  BoolColumn get showDashboardBudget => boolean().withDefault(const Constant(true))();
  BoolColumn get showDashboardFinny => boolean().withDefault(const Constant(true))();
  BoolColumn get enableJars => boolean().withDefault(const Constant(true))();
  BoolColumn get enableDebts => boolean().withDefault(const Constant(true))();
  BoolColumn get enableBudgets => boolean().withDefault(const Constant(true))();
  BoolColumn get enableRecurring => boolean().withDefault(const Constant(true))();
  BoolColumn get isPro => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {currency};
}

// ---------------------------------------------------------------------------
// Type converters
// ---------------------------------------------------------------------------

class CategoryTypeConverter extends TypeConverter<CategoryType, int> {
  const CategoryTypeConverter();

  @override
  CategoryType fromSql(int fromDb) => CategoryType.values[fromDb];

  @override
  int toSql(CategoryType value) => value.index;
}

class MovementTypeConverter extends TypeConverter<MovementType, int> {
  const MovementTypeConverter();

  @override
  MovementType fromSql(int fromDb) => MovementType.values[fromDb];

  @override
  int toSql(MovementType value) => value.index;
}

class AssistantRoleConverter extends TypeConverter<AssistantRole, int> {
  const AssistantRoleConverter();

  @override
  AssistantRole fromSql(int fromDb) => AssistantRole.values[fromDb];

  @override
  int toSql(AssistantRole value) => value.index;
}

class AppThemeConverter extends TypeConverter<AppTheme, int> {
  const AppThemeConverter();

  @override
  AppTheme fromSql(int fromDb) => AppTheme.values[fromDb];

  @override
  int toSql(AppTheme value) => value.index;
}

class RecurrenceTypeConverter extends TypeConverter<RecurrenceType, int> {
  const RecurrenceTypeConverter();

  @override
  RecurrenceType fromSql(int fromDb) => RecurrenceType.values[fromDb];

  @override
  int toSql(RecurrenceType value) => value.index;
}
