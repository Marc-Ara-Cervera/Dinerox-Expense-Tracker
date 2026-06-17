import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/responsive.dart';
import '../../l10n/app_localizations.dart';
import '../academy/academy_screen.dart';

import 'calculators/compound_interest_calculator.dart';
import 'calculators/latte_effect_calculator.dart';
import 'calculators/emergency_fund_calculator.dart';
import 'calculators/inflation_calculator.dart';
import 'calculators/installment_cost_calculator.dart';
import 'calculators/what_if_simulator.dart';

class ToolsHubScreen extends ConsumerStatefulWidget {
  const ToolsHubScreen({super.key});

  @override
  ConsumerState<ToolsHubScreen> createState() => _ToolsHubScreenState();
}

class _ToolsHubScreenState extends ConsumerState<ToolsHubScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isTablet = context.isTablet;

    final cashFlowAsync = ref.watch(monthlyCashFlowProvider);

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      children: [
        // Tarjeta de Cabecera Educativa Premium
        _buildHeaderCard(context, theme, l10n),
        const SizedBox(height: 24),

        // Grid Adaptativo para las herramientas
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = isTablet
                ? (constraints.maxWidth > 900 ? 3 : 2)
                : 2;
            
            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.05,
              children: [
                _AnimatedToolCard(
                  index: 0,
                  icon: Icons.trending_up_rounded,
                  title: l10n.tools_compound_title,
                  description: l10n.tools_compound_desc,
                  theme: theme,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CompoundInterestCalculator(),
                      ),
                    );
                  },
                  ref: ref,
                ),
                _AnimatedToolCard(
                  index: 1,
                  icon: Icons.coffee_outlined,
                  title: l10n.tools_latte_title,
                  description: l10n.tools_latte_desc,
                  theme: theme,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LatteEffectCalculator(),
                      ),
                    );
                  },
                  ref: ref,
                ),
                _AnimatedToolCard(
                  index: 2,
                  icon: Icons.shield_outlined,
                  title: l10n.tools_emergency_title,
                  description: l10n.tools_emergency_desc,
                  theme: theme,
                  onTap: () {
                    final cashFlow = cashFlowAsync.valueOrNull;
                    final monthlyExpenses = cashFlow != null && cashFlow.expense > 0
                        ? cashFlow.expense / 100.0
                        : null;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EmergencyFundCalculator(
                          initialMonthlyExpenses: monthlyExpenses,
                        ),
                      ),
                    );
                  },
                  ref: ref,
                ),
                _AnimatedToolCard(
                  index: 3,
                  icon: Icons.money_off_outlined,
                  title: l10n.tools_inflation_title,
                  description: l10n.tools_inflation_desc,
                  theme: theme,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const InflationCalculator(),
                      ),
                    );
                  },
                  ref: ref,
                ),
                _AnimatedToolCard(
                  index: 4,
                  icon: Icons.percent_rounded,
                  title: l10n.tools_installments_title,
                  description: l10n.tools_installments_desc,
                  theme: theme,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const InstallmentCostCalculator(),
                      ),
                    );
                  },
                  ref: ref,
                ),
                _AnimatedToolCard(
                  index: 5,
                  icon: Icons.psychology_alt_outlined,
                  title: l10n.tools_whatif_title,
                  description: l10n.tools_whatif_desc,
                  theme: theme,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WhatIfSimulator(),
                      ),
                    );
                  },
                  ref: ref,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 80), // Espaciador para la barra de navegación inferior
      ],
    );
  }

  Widget _buildHeaderCard(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    final isEn = l10n.planes_tab_tools == 'Tools';
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.9 + (0.1 * value),
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const AcademyScreen(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primaryContainer,
                  theme.colorScheme.primary.withValues(alpha: 0.15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.8),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              l10n.tools_title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                color: theme.colorScheme.onPrimaryContainer,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: 22,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isEn
                            ? 'Interactive tools to simulate your future. Tap here to visit the Academy and master these concepts! 🎓'
                            : 'Simuladores interactivos para planificar tu futuro. ¡Toca aquí para visitar la Academia y dominar los conceptos! 🎓',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.9),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.4),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 28,
                    color: theme.colorScheme.onPrimary,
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

class _AnimatedToolCard extends StatefulWidget {
  final int index;
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  final ThemeData theme;
  final WidgetRef ref;

  const _AnimatedToolCard({
    required this.index,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    required this.theme,
    required this.ref,
  });

  @override
  State<_AnimatedToolCard> createState() => _AnimatedToolCardState();
}

class _AnimatedToolCardState extends State<_AnimatedToolCard> with SingleTickerProviderStateMixin {
  bool _isPressed = false;
  late final AnimationController _controller;
  late final Animation<double> _slideAnimation;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    final delay = (widget.index * 0.1).clamp(0.0, 1.0);
    
    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
      ),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(delay, 1.0, curve: Curves.easeOut),
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: child,
          ),
        );
      },
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          widget.onTap();
        },
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedScale(
          scale: _isPressed ? 0.95 : 1.0,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeInOut,
          child: Container(
            decoration: BoxDecoration(
              color: widget.theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: widget.theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.theme.colorScheme.shadow.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Decorative background element
                  Positioned(
                    right: -20,
                    top: -20,
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.theme.colorScheme.primary.withValues(alpha: 0.03),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: widget.theme.colorScheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                widget.icon,
                                size: 26,
                                color: widget.theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          widget.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: widget.theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: widget.theme.textTheme.labelSmall?.copyWith(
                            color: widget.theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                            fontSize: 11,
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
        ),
      ),
    );
  }
}
