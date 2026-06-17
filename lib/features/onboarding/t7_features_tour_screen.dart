import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'widgets/fade_slide_transition.dart';

class T7FeaturesTourScreen extends StatelessWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  const T7FeaturesTourScreen({
    super.key,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          TextButton(
            onPressed: onSkip,
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.onSurfaceVariant,
            ),
            child: Text(
              l10n.tutorial_skip.replaceAll(' tutorial', ''),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.onboarding_t7_title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildFeatureCard(
                      theme,
                      title: l10n.onboarding_t7_jars_title,
                      desc: l10n.onboarding_t7_jars_desc,
                      delay: 0.2,
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureCard(
                      theme,
                      title: l10n.onboarding_t7_stats_title,
                      desc: l10n.onboarding_t7_stats_desc,
                      delay: 0.4,
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureCard(
                      theme,
                      title: l10n.onboarding_t7_budgets_title,
                      desc: l10n.onboarding_t7_budgets_desc,
                      delay: 0.6,
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureCard(
                      theme,
                      title: l10n.onboarding_t7_finny_title,
                      desc: l10n.onboarding_t7_finny_desc,
                      delay: 0.8,
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureCard(
                      theme,
                      title: l10n.onboarding_t7_recurring_title,
                      desc: l10n.onboarding_t7_recurring_desc,
                      delay: 1.0,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Text(
                    theme.colorScheme.primary == theme.colorScheme.surface ? 'Back' : 'Atrás',
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
                FilledButton(
                  onPressed: onNext,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.onboarding_continue, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    ThemeData theme, {
    required String title,
    required String desc,
    required double delay,
  }) {
    return FadeSlideTransition(
      delay: delay,
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4)),
        ),
        color: theme.colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      desc,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.3,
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
  }
}
