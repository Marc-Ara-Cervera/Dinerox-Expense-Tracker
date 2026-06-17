import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'widgets/fade_slide_transition.dart';
import 'widgets/pulser_widget.dart';

class T9ReadyScreen extends StatelessWidget {
  final VoidCallback onFinish;
  final VoidCallback onBack;

  const T9ReadyScreen({
    super.key,
    required this.onFinish,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    PulserWidget(
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: theme.colorScheme.primaryContainer.withValues(alpha: 0.2),
                        child: Icon(
                          Icons.savings,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.onboarding_t9_title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.onboarding_t9_subtitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Pasos accionables
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      color: theme.colorScheme.surfaceContainerLow,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStepRow(l10n.onboarding_t9_step1, 0.2),
                            const SizedBox(height: 12),
                            _buildStepRow(l10n.onboarding_t9_step2, 0.5),
                            const SizedBox(height: 12),
                            _buildStepRow(l10n.onboarding_t9_step3, 0.8),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    FadeSlideTransition(
                      delay: 1.1,
                      child: Text(
                        l10n.onboarding_t9_tip,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            
            // Botones inferiores
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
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
                    onPressed: onFinish,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.onboarding_t9_finish,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepRow(String text, double delay) {
    return FadeSlideTransition(
      delay: delay,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
