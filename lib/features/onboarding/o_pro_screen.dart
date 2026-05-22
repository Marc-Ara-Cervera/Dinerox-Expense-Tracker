import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';

class OProScreen extends ConsumerStatefulWidget {
  final VoidCallback onSkip;

  const OProScreen({super.key, required this.onSkip});

  @override
  ConsumerState<OProScreen> createState() => _OProScreenState();
}

class _OProScreenState extends ConsumerState<OProScreen> {
  bool _loading = false;
  String? _statusMessage;
  bool _isSuccess = false;

  Future<void> _purchase() async {
    setState(() {
      _loading = true;
      _statusMessage = null;
    });

    final service = ref.read(proLicenseServiceProvider);
    final result = await service.purchasePro();

    if (!mounted) return;

    setState(() {
      _loading = false;
      _statusMessage = result.message;
      _isSuccess = result.success;
    });

    if (result.success) {
      _finishOnboarding();
    }
  }

  Future<void> _restore() async {
    setState(() {
      _loading = true;
      _statusMessage = null;
    });

    final service = ref.read(proLicenseServiceProvider);
    final result = await service.restorePurchases();

    if (!mounted) return;

    setState(() {
      _loading = false;
      _statusMessage = result.message;
      _isSuccess = result.success;
    });

    if (result.success) {
      _finishOnboarding();
    }
  }

  Future<void> _finishOnboarding() async {
    final settings = ref.read(featureFlagsProvider);
    await ref.read(settingsStateProvider.notifier).updateSettings(
      settings.copyWith(onboardingCompleted: true),
    );
    if (mounted) context.go('/main');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 32),

            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0B1C30), Color(0xFF1A3A5C)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.diamond_outlined, color: Colors.white, size: 32),
            ),

            const SizedBox(height: 16),

            Text(
              l10n.onboarding_proWelcomeTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              l10n.onboarding_proWelcomeSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),

            _buildFeature(theme, Icons.account_balance, l10n.upgrade_feature_accounts),
            _buildFeature(theme, Icons.savings, l10n.upgrade_feature_jars),
            _buildFeature(theme, Icons.pie_chart, l10n.upgrade_feature_stats),
            _buildFeature(theme, Icons.psychology, l10n.upgrade_feature_finny),
            _buildFeature(theme, Icons.repeat, l10n.upgrade_feature_recurring),
            _buildFeature(theme, Icons.download, l10n.upgrade_feature_csv),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _loading ? null : widget.onSkip,
                style: FilledButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  l10n.onboarding_proFreeButton,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _loading ? null : _purchase,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.diamond_outlined, size: 20),
                label: Text(
                  _loading ? 'Procesando...' : l10n.onboarding_proBuyButton,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 8),

            TextButton.icon(
              onPressed: _loading ? null : _restore,
              icon: const Icon(Icons.restore, size: 16),
              label: Text(
                l10n.profile_restorePurchase,
                style: const TextStyle(fontSize: 13),
              ),
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            if (_statusMessage != null) ...[
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                decoration: BoxDecoration(
                  color: _isSuccess ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isSuccess ? Icons.check_circle : Icons.info_outline,
                      color: _isSuccess ? Colors.green.shade700 : Colors.red.shade700,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          color: _isSuccess ? Colors.green.shade800 : Colors.red.shade800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(ThemeData theme, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
