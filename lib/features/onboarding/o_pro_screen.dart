import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drift/drift.dart' show Value;

import '../../app/providers.dart';
import '../../data/database/database.dart';
import '../../l10n/app_localizations.dart';

class OProScreen extends ConsumerStatefulWidget {
  final VoidCallback onSkip;
  final VoidCallback onBack;

  const OProScreen({
    super.key,
    required this.onSkip,
    required this.onBack,
  });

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
    // Usamos updateSettingsCompanion (patch parcial) para no sobrescribir isPro
    // ni ningún otro campo que pueda haber cambiado durante el onboarding.
    await ref.read(settingsStateProvider.notifier).updateSettingsCompanion(
      const SettingsCompanion(onboardingCompleted: Value(true)),
    );
    if (mounted) context.go('/main');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),

                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFD4AF37), Color(0xFFFFD700)], // Gradiente Pro dorado
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.diamond_outlined, color: Colors.black, size: 32),
                  ),

                  const SizedBox(height: 16),

                  Text(
                    l10n.onboarding_proWelcomeTitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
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

                  // Botón grande destacado de compra Pro
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: _loading ? null : _purchase,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFD4AF37), // Dorado premium
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 2,
                      ),
                      icon: _loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.black,
                              ),
                            )
                          : const Icon(Icons.diamond_outlined, size: 20, color: Colors.black),
                      label: Text(
                        _loading ? 'Procesando...' : l10n.onboarding_proBuyButton,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Botón pequeño de restauración
                  TextButton.icon(
                    onPressed: _loading ? null : _restore,
                    icon: const Icon(Icons.restore, size: 16),
                    label: Text(
                      l10n.onboarding_t8_restore_purchase,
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
                        color: _isSuccess ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _isSuccess ? Colors.green.shade300 : Colors.red.shade300,
                        ),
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

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          
          // Fila de navegación inferior
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                OutlinedButton(
                  onPressed: _loading ? null : widget.onBack,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Text(
                    theme.colorScheme.primary == theme.colorScheme.surface ? 'Back' : 'Atrás',
                    style: const TextStyle(fontSize: 15),
                  ),
                ),
                FilledButton(
                  onPressed: _loading ? null : widget.onSkip,
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    foregroundColor: theme.colorScheme.onSurface,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.onboarding_t8_skip_btn,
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
