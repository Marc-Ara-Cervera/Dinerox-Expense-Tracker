import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/icon_resolver.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/helpers/category_translator.dart';
import 'category_form_screen.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.categories_list_title),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_new_category',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => const CategoryFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          if (categories.isEmpty) {
            return _buildEmpty(theme, l10n);
          }

          final expenseCats =
              categories.where((c) => c.type == CategoryType.expense).toList();
          final incomeCats =
              categories.where((c) => c.type == CategoryType.income).toList();
          final bothCats =
              categories.where((c) => c.type == CategoryType.both).toList();

          return ListView(
            children: [
              if (expenseCats.isNotEmpty)
                _catSection(theme, l10n.categories_section_expenses, expenseCats),
              if (incomeCats.isNotEmpty)
                _catSection(theme, l10n.categories_section_incomes, incomeCats),
              if (bothCats.isNotEmpty)
                _catSection(theme, l10n.categories_section_both, bothCats),
              const SizedBox(height: 80),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l10n.categories_load_error)),
      ),
    );
  }

  Widget _buildEmpty(ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(Icons.category,
                size: 40, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 20),
          Text(l10n.categories_empty_title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text(l10n.categories_empty_subtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _catSection(ThemeData theme, String title, List<CategoryData> cats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(title,
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.primary)),
        ),
        ...cats.map((cat) {
          final color =
              Color(int.parse(cat.color.replaceFirst('#', 'FF'), radix: 16));
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.15),
              child:
                  Icon(iconDataFromString(cat.icon), color: color, size: 20),
            ),
            title: Text(translateCategoryName(cat.name, AppLocalizations.of(context)!)),
            trailing: cat.archived
                ? Icon(Icons.archive,
                    color: theme.colorScheme.outline, size: 18)
                : null,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  fullscreenDialog: true,
                  builder: (_) => CategoryFormScreen(existing: cat),
                ),
              );
            },
          );
        }),
      ],
    );
  }
}
