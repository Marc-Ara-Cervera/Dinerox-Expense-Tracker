import '../../data/database/database.dart';

Map<String, CategoryData> categoriesById(List<CategoryData> categories) {
  final map = <String, CategoryData>{};
  for (final c in categories) {
    map[c.id] = c;
  }
  return map;
}

Map<String, AccountData> accountsById(List<AccountData> accounts) {
  final map = <String, AccountData>{};
  for (final a in accounts) {
    map[a.id] = a;
  }
  return map;
}

Map<String, JarData> jarsById(List<JarData> jars) {
  final map = <String, JarData>{};
  for (final j in jars) {
    map[j.id] = j;
  }
  return map;
}

Map<String, DebtData> debtsById(List<DebtData> debts) {
  final map = <String, DebtData>{};
  for (final d in debts) {
    map[d.id] = d;
  }
  return map;
}
