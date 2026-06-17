import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../data/models/user_profile.dart';
import '../../academy/article_detail_screen.dart';

// Provider local para almacenar el tip seleccionado durante la sesión de la app
final currentTipProvider = StateProvider<Map<String, dynamic>?>((ref) => null);

class EducationTipCard extends ConsumerStatefulWidget {
  const EducationTipCard({super.key});

  @override
  ConsumerState<EducationTipCard> createState() => _EducationTipCardState();
}

class _EducationTipCardState extends ConsumerState<EducationTipCard> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadTip();
    });
  }

  Future<void> _loadTip() async {
    final cachedTip = ref.read(currentTipProvider);
    if (cachedTip != null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      return;
    }

    final educationService = ref.read(educationServiceProvider);
    final profile = ref.read(userProfileProvider);
    final locale = ref.read(currentLocaleProvider);
    
    final tip = await educationService.getRandomTip(
      lang: locale.languageCode,
      excludeTipId: profile?.lastTipId,
    );
    
    if (tip != null && mounted) {
      final tipWithLang = {...tip, 'lang': locale.languageCode};
      ref.read(currentTipProvider.notifier).state = tipWithLang;
      
      // Guardamos el último tip visto en el perfil para no repetirlo
      if (profile != null) {
        final profileService = ref.read(profileServiceProvider);
        final updatedProfile = UserProfile(
          name: profile.name,
          occupation: profile.occupation,
          monthlyIncomeCents: profile.monthlyIncomeCents,
          personality: profile.personality,
          financialGoal: profile.financialGoal,
          financialConcern: profile.financialConcern,
          createdAt: profile.createdAt,
          monthlySalaryNetCents: profile.monthlySalaryNetCents,
          workingHoursPerMonth: profile.workingHoursPerMonth,
          distribNeeds: profile.distribNeeds,
          distribWants: profile.distribWants,
          distribSavings: profile.distribSavings,
          lastReflectionDate: profile.lastReflectionDate,
          lastTipId: tip['id'] as String?,
        );
        ref.read(userProfileProvider.notifier).state = updatedProfile;
        await profileService.save(updatedProfile);
      }
      
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggestionAsync = ref.watch(activeSmartSuggestionProvider);
    final tip = ref.watch(currentTipProvider);
    final locale = ref.watch(currentLocaleProvider);
    final isEn = locale.languageCode == 'en';
    final theme = Theme.of(context);

    // Si hay una sugerencia activa y no descartada, se superpone a la de tips
    final suggestion = suggestionAsync.valueOrNull;
    if (suggestion != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Container(
          decoration: BoxDecoration(
            color: suggestion.color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: suggestion.color.withValues(alpha: 0.35),
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: suggestion.color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      suggestion.icon,
                      color: suggestion.color,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          suggestion.title,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: suggestion.color,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          suggestion.text,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    icon: Icon(
                      Icons.close,
                      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                      size: 18,
                    ),
                    onPressed: () {
                      ref.read(dismissedSmartSuggestionsProvider.notifier).update(
                            (state) => {...state, suggestion.id},
                          );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (tip != null && tip['lang'] != locale.languageCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(currentTipProvider.notifier).state = null;
        setState(() {
          _isLoading = true;
        });
        _loadTip();
      });
    }

    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Container(
          height: 100,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      );
    }

    if (tip == null) {
      return const SizedBox.shrink();
    }

    final title = isEn ? 'Tip of the day' : 'Tip del día';
    final learnMore = isEn ? 'Learn more' : 'Saber más';
    final text = tip['texto_corto'] as String? ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.2),
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lightbulb_outline,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          height: 1.35,
                        ),
                      ),
                      if (tip['academia_link'] != null) ...[
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ArticleDetailScreen(
                                  articleId: tip['academia_link'] as String,
                                ),
                              ),
                            );
                          },
                          child: Text(
                            learnMore,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
