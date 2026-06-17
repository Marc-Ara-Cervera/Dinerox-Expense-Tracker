import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math';

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';
import 'article_detail_screen.dart';
import 'widgets/podcast_player_widget.dart';

class AcademyScreen extends ConsumerStatefulWidget {
  const AcademyScreen({super.key});

  @override
  ConsumerState<AcademyScreen> createState() => _AcademyScreenState();
}

class _AcademyScreenState extends ConsumerState<AcademyScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = ref.watch(currentLocaleProvider);
    final isEn = locale.languageCode == 'en';

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                title: innerBoxIsScrolled
                    ? Text(
                        isEn ? 'Dinerox Academy' : 'Academia Dinerox',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      )
                    : null,
                centerTitle: true,
                pinned: true,
                expandedHeight: 260.0,
                backgroundColor: theme.scaffoldBackgroundColor,
                surfaceTintColor: Colors.transparent,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Gradient Background
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF1E3A8A), // Blue 900
                              theme.colorScheme.primary,
                            ],
                          ),
                        ),
                      ),
                      // Decorative circles
                      Positioned(
                        top: -50,
                        right: -50,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 40,
                        left: -30,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.05),
                          ),
                        ),
                      ),
                      // Hero Content
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  isEn ? 'PREMIUM CONTENT' : 'CONTENIDO PREMIUM',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                isEn ? 'Master Your Money' : 'Domina tu Dinero',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isEn 
                                    ? 'Learn the secrets of personal finance with our curated resources.' 
                                    : 'Aprende los secretos de las finanzas personales con nuestros recursos.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(64),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
                    child: TabBar(
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      dividerColor: Colors.transparent,
                      indicator: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorPadding: const EdgeInsets.symmetric(vertical: 4),
                      labelColor: theme.colorScheme.onPrimary,
                      unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                      splashBorderRadius: BorderRadius.circular(16),
                      tabs: [
                        const Tab(text: 'Artículos'),
                        const Tab(text: 'Podcasts'),
                        const Tab(text: 'Historias'),
                        const Tab(text: 'Glosario & Mitos'),
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              _ArticlesTab(isEn: isEn),
              _PodcastsTab(isEn: isEn),
              _StoriesTab(isEn: isEn),
              _GlossaryTab(
                isEn: isEn,
                searchQuery: _searchQuery,
                searchController: _searchController,
                onSearchChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------------
// Helper Widget para animar entradas
// -------------------------------------------------------------------------
class AnimatedFadeSlide extends StatelessWidget {
  final Widget child;
  final int index;

  const AnimatedFadeSlide({super.key, required this.child, required this.index});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        // Calculate delay based on index (up to a max so it doesn't take forever)
        final delay = min(index, 10) * 0.05;
        // Normalize the value over the remaining duration after the delay
        final progress = value < delay ? 0.0 : ((value - delay) / (1.0 - delay)).clamp(0.0, 1.0);
        // We smooth the progress value again
        final smoothValue = Curves.easeOut.transform(progress);
        
        return Transform.translate(
          offset: Offset(0, 30 * (1 - smoothValue)),
          child: Opacity(
            opacity: smoothValue,
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

// -------------------------------------------------------------------------
// ARTICLES TAB
// -------------------------------------------------------------------------
class _ArticlesTab extends ConsumerWidget {
  final bool isEn;
  const _ArticlesTab({required this.isEn});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(educationServiceProvider);
    final theme = Theme.of(context);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: service.getArticles(lang: isEn ? 'en' : 'es'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final articles = snapshot.data ?? [];
        if (articles.isEmpty) {
          return Center(
            child: Text(isEn ? 'No articles available' : 'No hay artículos disponibles'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: articles.length,
          itemBuilder: (context, index) {
            final art = articles[index];
            final title = art['titulo'] as String? ?? '';
            final duration = art['duracion_lectura_min'] as int? ?? 3;
            final principle = art['principio'] as String? ?? '';

            return AnimatedFadeSlide(
              index: index,
              child: Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4)),
                ),
                color: theme.colorScheme.surfaceContainerLowest,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ArticleDetailScreen(articleId: art['id'] as String),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [theme.colorScheme.primary, theme.colorScheme.secondary],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  if (principle.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      margin: const EdgeInsets.only(bottom: 8),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.tertiaryContainer,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        principle.toUpperCase(),
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: theme.colorScheme.onTertiaryContainer,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              Text(
                                title,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Icon(Icons.access_time_rounded, size: 14, color: theme.colorScheme.onSurfaceVariant),
                                  const SizedBox(width: 4),
                                  Text(
                                    isEn ? '$duration min read' : '$duration min de lectura',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Spacer(),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                    color: theme.colorScheme.primary,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// -------------------------------------------------------------------------
// PODCASTS TAB
// -------------------------------------------------------------------------
class _PodcastsTab extends ConsumerStatefulWidget {
  final bool isEn;
  const _PodcastsTab({required this.isEn, super.key});

  @override
  ConsumerState<_PodcastsTab> createState() => _PodcastsTabState();
}

class _PodcastsTabState extends ConsumerState<_PodcastsTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final isEn = widget.isEn;

    final service = ref.watch(educationServiceProvider);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: service.getPodcasts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final podcasts = snapshot.data ?? [];
        final langCode = isEn ? 'en' : 'es';

        if (podcasts.isEmpty) {
          return Center(
            child: Text(isEn ? 'No podcasts available' : 'No hay podcasts disponibles'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: podcasts.length,
          itemBuilder: (context, index) {
            final pod = podcasts[index];
            final tituloMap = pod['titulo'] as Map? ?? {};
            final archivoMap = pod['archivo'] as Map? ?? {};
            
            final title = tituloMap[langCode] as String? ?? '';
            final file = archivoMap[langCode] as String? ?? '';

            if (title.isEmpty || file.isEmpty) {
              return const SizedBox.shrink();
            }

            return AnimatedFadeSlide(
              index: index,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PodcastPlayerWidget(
                  assetPath: file,
                  title: title,
                ),
              ),
            );
          },
        );
      },
    );
  }

}

// -------------------------------------------------------------------------
// STORIES TAB
// -------------------------------------------------------------------------
class _StoriesTab extends ConsumerWidget {
  final bool isEn;
  const _StoriesTab({required this.isEn});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(educationServiceProvider);
    final theme = Theme.of(context);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: service.getStories(lang: isEn ? 'en' : 'es'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final stories = snapshot.data ?? [];
        if (stories.isEmpty) {
          return Center(
            child: Text(isEn ? 'No stories available' : 'No hay historias disponibles'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: stories.length,
          itemBuilder: (context, index) {
            final st = stories[index];
            final title = st['titulo'] as String? ?? '';
            final content = st['contenido'] as String? ?? '';
            final principle = st['principio'] as String? ?? '';

            return AnimatedFadeSlide(
              index: index,
              child: Card(
                margin: const EdgeInsets.only(bottom: 20),
                elevation: 0,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
                ),
                color: theme.colorScheme.surfaceContainerLowest,
                child: Theme(
                  data: theme.copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.all(16),
                    childrenPadding: EdgeInsets.zero,
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.auto_stories_rounded, color: theme.colorScheme.secondary, size: 24),
                    ),
                    title: Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    subtitle: principle.isNotEmpty
                        ? Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    principle,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.secondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : null,
                    children: [
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                          border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2))),
                        ),
                        padding: const EdgeInsets.all(24),
                        child: MarkdownBody(
                          data: content,
                          selectable: true,
                          styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
                            p: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                              color: theme.colorScheme.onSurface,
                            ),
                            blockSpacing: 16,
                            blockquote: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontStyle: FontStyle.italic,
                              height: 1.6,
                            ),
                            blockquotePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            blockquoteDecoration: BoxDecoration(
                              color: theme.colorScheme.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border(
                                left: BorderSide(
                                  color: theme.colorScheme.secondary,
                                  width: 4,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                )
                              ],
                            ),
                            listBullet: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// -------------------------------------------------------------------------
// GLOSSARY & MYTHS TAB
// -------------------------------------------------------------------------
class _GlossaryTab extends ConsumerWidget {
  final bool isEn;
  final String searchQuery;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const _GlossaryTab({
    required this.isEn,
    required this.searchQuery,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(educationServiceProvider);
    final theme = Theme.of(context);

    return FutureBuilder<List<Map<String, dynamic>>>(
      future: service.getGlossary(lang: isEn ? 'en' : 'es'),
      builder: (context, glossarySnapshot) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: service.getMyths(lang: isEn ? 'en' : 'es'),
          builder: (context, mythsSnapshot) {
            if (glossarySnapshot.connectionState == ConnectionState.waiting ||
                mythsSnapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final terms = glossarySnapshot.data ?? [];
            final myths = mythsSnapshot.data ?? [];

            // Filtrar glosario
            final filteredTerms = terms.where((t) {
              final termName = (t['termino'] as String? ?? '').toLowerCase();
              final termDef = (t['definicion'] as String? ?? '').toLowerCase();
              final q = searchQuery.toLowerCase();
              return termName.contains(q) || termDef.contains(q);
            }).toList();

            // Filtrar mitos
            final filteredMyths = myths.where((m) {
              final mythTitle = (m['mito'] as String? ?? '').toLowerCase();
              final mythReal = (m['realidad'] as String? ?? '').toLowerCase();
              final q = searchQuery.toLowerCase();
              return mythTitle.contains(q) || mythReal.contains(q);
            }).toList();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                  child: Container(
                    decoration: BoxDecoration(
                      boxShadow: [
                        BoxShadow(
                          color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: SearchBar(
                      controller: searchController,
                      hintText: isEn ? 'Search terms or myths...' : 'Buscar términos o mitos...',
                      leading: const Padding(
                        padding: EdgeInsets.only(left: 8.0),
                        child: Icon(Icons.search_rounded),
                      ),
                      trailing: searchQuery.isNotEmpty
                          ? [
                              IconButton(
                                icon: const Icon(Icons.clear_rounded),
                                onPressed: () {
                                  searchController.clear();
                                  onSearchChanged('');
                                },
                              )
                            ]
                          : null,
                      onChanged: onSearchChanged,
                      elevation: WidgetStateProperty.all(0),
                      backgroundColor: WidgetStateProperty.all(theme.colorScheme.surfaceContainerLowest),
                      shape: WidgetStateProperty.all(RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                      )),
                      padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 8)),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (filteredTerms.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            isEn ? 'Glossary' : 'Glosario de Términos',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        ...filteredTerms.asMap().entries.map((entry) {
                          final index = entry.key;
                          final t = entry.value;
                          return AnimatedFadeSlide(
                            index: index,
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 0,
                              color: theme.colorScheme.surfaceContainerLowest,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3)),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t['termino'] as String? ?? '',
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      t['definicion'] as String? ?? '',
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 24),
                      ],
                      if (filteredMyths.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            isEn ? 'Financial Myths' : 'El Desmitificador',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.red.shade400,
                            ),
                          ),
                        ),
                        ...filteredMyths.asMap().entries.map((entry) {
                          final index = entry.key;
                          final m = entry.value;
                          return AnimatedFadeSlide(
                            index: index + filteredTerms.length,
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 0,
                              clipBehavior: Clip.antiAlias,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(
                                  color: Colors.red.shade200,
                                ),
                              ),
                              color: theme.colorScheme.surfaceContainerLowest,
                              child: Theme(
                                data: theme.copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  title: Text(
                                    m['mito'] as String? ?? '',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red.shade700,
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4.0),
                                    child: Row(
                                      children: [
                                        Icon(Icons.touch_app_rounded, size: 14, color: Colors.red.shade300),
                                        const SizedBox(width: 4),
                                        Text(
                                          isEn ? 'Tap to debunk' : 'Toca para desmentir',
                                          style: theme.textTheme.bodySmall?.copyWith(
                                            color: Colors.red.shade300,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  leading: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.red.shade50,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.warning_amber_rounded, color: Colors.red.shade400),
                                  ),
                                  children: [
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color: Colors.green.shade50,
                                        border: Border(top: BorderSide(color: Colors.red.shade100)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(Icons.check_circle_rounded, size: 18, color: Colors.green.shade700),
                                              const SizedBox(width: 8),
                                              Text(
                                                isEn ? 'THE REALITY' : 'LA REALIDAD',
                                                style: theme.textTheme.labelMedium?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.green.shade800,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            m['realidad'] as String? ?? '',
                                            style: theme.textTheme.bodyMedium?.copyWith(
                                              height: 1.5,
                                              color: Colors.green.shade900,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                      if (filteredTerms.isEmpty && filteredMyths.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 64),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(Icons.search_off_rounded, size: 64, color: theme.colorScheme.surfaceContainerHighest),
                                const SizedBox(height: 16),
                                Text(
                                  isEn ? 'No results found' : 'Sin resultados',
                                  style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
