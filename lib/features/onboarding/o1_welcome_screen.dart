import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'widgets/pulser_widget.dart';

class O1WelcomeScreen extends StatelessWidget {
  final VoidCallback onNext;

  const O1WelcomeScreen({super.key, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Spacer(flex: 2),
          PulserWidget(
            child: Icon(
              Icons.savings_rounded,
              size: 80,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.onboarding_appName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.onboarding_welcomeTagline,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const Spacer(flex: 2),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: onNext,
              child: Text(l10n.onboarding_start, style: const TextStyle(fontSize: 16)),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
