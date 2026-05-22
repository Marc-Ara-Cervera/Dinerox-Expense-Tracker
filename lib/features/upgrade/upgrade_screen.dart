import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../l10n/app_localizations.dart';

class UpgradeScreen extends ConsumerStatefulWidget {
  const UpgradeScreen({super.key});

  @override
  ConsumerState<UpgradeScreen> createState() => _UpgradeScreenState();
}

class _UpgradeScreenState extends ConsumerState<UpgradeScreen> {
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
      ref.read(settingsVersionProvider.notifier).state++;
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.of(context).pop();
      });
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
      ref.read(settingsVersionProvider.notifier).state++;
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) Navigator.of(context).pop();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    // productPriceProvider es ahora un FutureProvider: usamos valueOrNull para
    // mostrar el fallback '4,99 €' mientras se carga el precio de Play Store.
    final priceInfo = ref.watch(productPriceProvider).valueOrNull ??
        (price: '4,99 €', currency: 'EUR');
    final displayPrice = priceInfo.price;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.upgrade_title),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: [
            const SizedBox(height: 24),

            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0B1C30), Color(0xFF1A3A5C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0B1C30).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.savings_outlined,
                  color: Colors.white,
                  size: 40,
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              l10n.upgrade_title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              l10n.upgrade_tagline,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 8),

            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFFFD54F).withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    displayPrice,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2A1700),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.upgrade_oneTime,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF5D4037),
                        ),
                      ),
                      Text(
                        l10n.upgrade_noSubscriptions,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF795548),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            _buildSectionTitle(theme, l10n.upgrade_proFeatures),

            const SizedBox(height: 12),

            _buildFeatureRow(
              theme,
              Icons.account_balance,
              l10n.upgrade_feature_accounts,
              l10n.upgrade_feature_accountsDesc,
            ),
            _buildFeatureRow(
              theme,
              Icons.savings,
              l10n.upgrade_feature_jars,
              l10n.upgrade_feature_jarsDesc,
            ),
            _buildFeatureRow(
              theme,
              Icons.category,
              l10n.upgrade_feature_categories,
              l10n.upgrade_feature_categoriesDesc,
            ),
            _buildFeatureRow(
              theme,
              Icons.pie_chart,
              l10n.upgrade_feature_stats,
              l10n.upgrade_feature_statsDesc,
            ),
            _buildFeatureRow(
              theme,
              Icons.account_balance_wallet,
              l10n.upgrade_feature_budgets,
              l10n.upgrade_feature_budgetsDesc,
            ),
            _buildFeatureRow(
              theme,
              Icons.repeat,
              l10n.upgrade_feature_recurring,
              l10n.upgrade_feature_recurringDesc,
            ),
            _buildFeatureRow(
              theme,
              Icons.psychology,
              l10n.upgrade_feature_finny,
              l10n.upgrade_feature_finnyDesc,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 48, top: 0, bottom: 4),
              child: Text(
                l10n.upgrade_feature_finnyApiNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 11,
                  height: 1.3,
                ),
              ),
            ),
            _buildFeatureRow(
              theme,
              Icons.download,
              l10n.upgrade_feature_csv,
              l10n.upgrade_feature_csvDesc,
            ),

            const SizedBox(height: 24),

            _buildSectionTitle(theme, l10n.upgrade_alwaysFree),

            const SizedBox(height: 12),

            _buildFeatureRow(
              theme,
              Icons.lock_outline,
              l10n.upgrade_free_private,
              l10n.upgrade_free_privateDesc,
            ),
            _buildFeatureRow(
              theme,
              Icons.block,
              l10n.upgrade_free_noAds,
              l10n.upgrade_free_noAdsDesc,
            ),
            _buildFeatureRow(
              theme,
              Icons.nightlight_round,
              l10n.upgrade_free_nightReview,
              l10n.upgrade_free_nightReviewDesc,
            ),

            const SizedBox(height: 32),

            SizedBox(
              height: 52,
              child: FilledButton.icon(
                onPressed: _loading ? null : _purchase,
                icon: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.shopping_cart_outlined),
                label: Text(
                  _loading ? l10n.upgrade_processing : '${l10n.upgrade_dialog_unlock} - $displayPrice',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0B1C30),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            Center(
              child: TextButton.icon(
                onPressed: _loading ? null : _restore,
                icon: const Icon(Icons.restore, size: 18),
                label: Text(l10n.upgrade_restore),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.primary,
                ),
              ),
            ),

            if (_statusMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: _isSuccess
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isSuccess ? Icons.check_circle : Icons.info_outline,
                      color: _isSuccess
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _statusMessage!,
                        style: TextStyle(
                          color: _isSuccess
                              ? Colors.green.shade800
                              : Colors.red.shade800,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildFeatureRow(
    ThemeData theme,
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer
                  .withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                size: 18, color: theme.colorScheme.onPrimaryContainer),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showProRequiredDialog(
  BuildContext context, {
  required String featureName,
  required WidgetRef ref,
}) {
  final l10n = AppLocalizations.of(context)!;
  // Lee el precio sin bloquear; si todavía no se ha cargado usa el fallback.
  final priceInfo = ref.read(productPriceProvider).valueOrNull ??
      (price: '4,99 €', currency: 'EUR');
  final displayPrice = priceInfo.price;
  return showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0B1C30), Color(0xFF1A3A5C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.lock_outline, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 16),
          Text(
            featureName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 450),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          Text(
            l10n.upgrade_dialog_exclusive,
            style: const TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          _DialogFeature(icon: Icons.account_balance, text: l10n.upgrade_feature_accounts),
          _DialogFeature(icon: Icons.savings, text: l10n.upgrade_feature_jars),
          _DialogFeature(icon: Icons.pie_chart, text: l10n.upgrade_feature_stats),
          _DialogFeature(icon: Icons.psychology, text: l10n.upgrade_feature_finny),
          _DialogFeature(icon: Icons.repeat, text: l10n.upgrade_feature_recurring),
          const SizedBox(height: 8),
          Text(
            '${l10n.upgrade_oneTime} · $displayPrice. ${l10n.upgrade_noSubscriptions}.',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.common_notNow),
        ),
        FilledButton.icon(
          onPressed: () {
            Navigator.pop(ctx);
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const UpgradeScreen()),
            );
          },
          icon: const Icon(Icons.shopping_cart_outlined, size: 18),
          label: Text(l10n.upgrade_dialog_unlock),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0B1C30),
            foregroundColor: Colors.white,
          ),
        ),
      ],
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
    ),
  );
}

class _DialogFeature extends StatelessWidget {
  final IconData icon;
  final String text;

  const _DialogFeature({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13)),
          ),
        ],
      ),
    );
  }
}
