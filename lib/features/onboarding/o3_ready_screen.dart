import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'widgets/pulser_widget.dart';

class O3ReadyScreen extends StatelessWidget {
  final VoidCallback onFinish;

  const O3ReadyScreen({super.key, required this.onFinish});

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
              Icons.check_circle_outline_rounded,
              size: 80,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.onboarding_readyTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.onboarding_readySubtitle('21:00'),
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
              onPressed: onFinish,
              child: Text(
                l10n.onboarding_startUsing,
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
