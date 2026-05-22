import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models/user_profile.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/finny_avatar.dart';

class FinnyOnboardingScreen extends StatefulWidget {
  final void Function(UserProfile profile) onComplete;

  const FinnyOnboardingScreen({super.key, required this.onComplete});

  @override
  State<FinnyOnboardingScreen> createState() => _FinnyOnboardingScreenState();
}

class _FinnyOnboardingScreenState extends State<FinnyOnboardingScreen> {
  late List<_Question> _questions;

  final _scrollController = ScrollController();
  final _controllers = <String, TextEditingController>{};
  final _answers = <String, String>{};
  int _currentStep = 0;
  bool _isAnimating = false;

  List<_Question> _buildQuestions(AppLocalizations l10n) {
    return [
      _Question(
        text: l10n.finnyOnboarding_intro,
        isInfo: true,
      ),
      _Question(
        text: l10n.finnyOnboarding_nameQuestion,
        fieldKey: 'name',
        hint: l10n.finnyOnboarding_nameHint,
        required: true,
      ),
      _Question(
        text: l10n.finnyOnboarding_occupationQuestion,
        fieldKey: 'occupation',
        hint: l10n.finnyOnboarding_occupationHint,
        required: true,
      ),
      _Question(
        text: l10n.finnyOnboarding_incomeQuestion,
        fieldKey: 'income',
        hint: l10n.finnyOnboarding_incomeHint,
        isNumeric: true,
        suffix: l10n.finnyOnboarding_incomeSuffix,
      ),
      _Question(
        text: l10n.finnyOnboarding_personalityQuestion,
        fieldKey: 'personality',
        isChoice: true,
        choices: [
          _Choice('directo', l10n.finnyOnboarding_personalityDirect, '💬', l10n.finnyOnboarding_personalityDirectDesc),
          _Choice('calido', l10n.finnyOnboarding_personalityWarm, '🤗', l10n.finnyOnboarding_personalityWarmDesc),
          _Choice('analitico', l10n.finnyOnboarding_personalityAnalytical, '📊', l10n.finnyOnboarding_personalityAnalyticalDesc),
          _Choice('motivador', l10n.finnyOnboarding_personalityMotivational, '⚡', l10n.finnyOnboarding_personalityMotivationalDesc),
        ],
      ),
      _Question(
        text: l10n.finnyOnboarding_goalQuestion,
        fieldKey: 'goal',
        hint: l10n.finnyOnboarding_goalHint,
      ),
      _Question(
        text: l10n.finnyOnboarding_concernQuestion,
        fieldKey: 'concern',
        hint: l10n.finnyOnboarding_concernHint,
      ),
      _Question(
        text: l10n.finnyOnboarding_done,
        isLast: true,
      ),
    ];
  }

  @override
  void dispose() {
    _scrollController.dispose();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _next() {
    final q = _questions[_currentStep];
    if (q.isLast) {
      _complete();
      return;
    }
    if (q.isInfo) {
      _advance();
      return;
    }
    if (q.required && _answers[q.fieldKey]?.trim().isEmpty == true) return;
    _advance();
  }

  void _advance() {
    if (_currentStep >= _questions.length - 1) return;
    setState(() {
      _isAnimating = true;
      _currentStep++;
    });
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _isAnimating = false);
      _scrollDown();
    });
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _complete() {
    final profile = UserProfile(
      name: _answers['name'] ?? '',
      occupation: _answers['occupation'] ?? '',
      monthlyIncomeCents: int.tryParse(
              (_answers['income'] ?? '').replaceAll(RegExp(r'[^\d]'), '')) !=
              null
          ? int.parse(
                  (_answers['income'] ?? '').replaceAll(RegExp(r'[^\d]'), '')) *
              100
          : null,
      personality: _answers['personality'] ?? 'calido',
      financialGoal:
          (_answers['goal']?.trim().isNotEmpty == true) ? _answers['goal'] : null,
      financialConcern: (_answers['concern']?.trim().isNotEmpty == true)
          ? _answers['concern']
          : null,
      createdAt: DateTime.now(),
    );
    Navigator.of(context).pop();
    widget.onComplete(profile);
  }

  TextEditingController _controllerFor(String key) {
    return _controllers.putIfAbsent(key, () {
      final c = TextEditingController();
      c.addListener(() {
        _answers[key] = c.text;
        setState(() {});
      });
      return c;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    _questions = _buildQuestions(l10n);

    final displayedQuestions = _questions.sublist(0, _currentStep + 1);

    return Scaffold(
      appBar: AppBar(
        leading: _currentStep == 0
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: Text(l10n.finnyOnboarding_title),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: _currentStep / (_questions.length - 1),
                minHeight: 3,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: displayedQuestions.length,
              itemBuilder: (context, index) {
                final q = displayedQuestions[index];
                final isLast = index == displayedQuestions.length - 1;
                final isCurrentQuestion = index == _currentStep;
                return _QuestionBubble(
                  question: q,
                  controller: _controllerFor(q.fieldKey),
                  answer: q.fieldKey.isNotEmpty ? _answers[q.fieldKey] : null,
                  isCurrent: isCurrentQuestion && !_isAnimating,
                  isAnimating: isCurrentQuestion && _isAnimating,
                  onNext: isLast ? _next : null,
                  l10n: l10n,
                  onChoiceSelected: q.isChoice
                      ? (value) {
                          _answers[q.fieldKey] = value;
                          setState(() {});
                          _next();
                        }
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Question {
  final String text;
  final String fieldKey;
  final String? hint;
  final bool required;
  final bool isNumeric;
  final String? suffix;
  final bool isInfo;
  final bool isLast;
  final bool isChoice;
  final List<_Choice> choices;

  const _Question({
    required this.text,
    this.fieldKey = '',
    this.hint,
    this.required = false,
    this.isNumeric = false,
    this.suffix,
    this.isInfo = false,
    this.isLast = false,
    this.isChoice = false,
    this.choices = const [],
  });
}

class _Choice {
  final String value;
  final String label;
  final String emoji;
  final String description;

  const _Choice(this.value, this.label, this.emoji, this.description);
}

class _QuestionBubble extends StatelessWidget {
  final _Question question;
  final TextEditingController? controller;
  final String? answer;
  final bool isCurrent;
  final bool isAnimating;
  final VoidCallback? onNext;
  final ValueChanged<String>? onChoiceSelected;
  final AppLocalizations? l10n;

  const _QuestionBubble({
    required this.question,
    this.controller,
    this.answer,
    required this.isCurrent,
    required this.isAnimating,
    this.onNext,
    this.onChoiceSelected,
    this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedOpacity(
      opacity: isAnimating ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 300),
      child: AnimatedSlide(
        offset: isAnimating ? const Offset(0, 0.1) : Offset.zero,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FinnyAvatar(radius: 15),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                          topRight: Radius.circular(18),
                          bottomRight: Radius.circular(18),
                          bottomLeft: Radius.circular(4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            question.text,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              height: 1.4,
                            ),
                          ),
                          if (question.isInfo || question.isLast)
                            const SizedBox.shrink()
                          else if (question.isChoice && isCurrent)
                            _buildChoices(theme)
                          else if (!question.isChoice && isCurrent)
                            _buildInput(theme),
                        ],
                      ),
                    ),
                    if (answer != null &&
                        answer!.isNotEmpty &&
                        !isCurrent &&
                        !question.isInfo &&
                        !question.isLast)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth:
                                  MediaQuery.of(context).size.width * 0.72,
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(18),
                                topRight: Radius.circular(18),
                                bottomLeft: Radius.circular(18),
                                bottomRight: Radius.circular(4),
                              ),
                            ),
                            child: Text(
                              question.isChoice
                                  ? _choiceLabel(answer!)
                                  : answer!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (isCurrent && onNext != null &&
                        (question.isInfo ||
                            question.isLast ||
                            (!question.required &&
                                (answer == null || answer!.isEmpty)) ||
                            (question.required &&
                                answer != null &&
                                answer!.trim().isNotEmpty)))
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: FilledButton.icon(
                            onPressed: onNext,
                            icon: Icon(
                              question.isLast
                                  ? Icons.chat
                                  : Icons.arrow_forward,
                              size: 18,
                            ),
                            label: Text(
                              question.isLast
                                  ? (l10n?.finnyOnboarding_letsGo ?? 'Empezar')
                                  : (l10n?.finnyOnboarding_next ?? 'Siguiente'),
                            ),
                          ),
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

  String _choiceLabel(String value) {
    for (final c in question.choices) {
      if (c.value == value) return '${c.emoji} ${c.label}';
    }
    return value;
  }

  Widget _buildChoices(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: question.choices.map((choice) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => onChoiceSelected?.call(choice.value),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  alignment: Alignment.centerLeft,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(
                    color: theme.colorScheme.outlineVariant,
                  ),
                ),
                child: Text(
                  '${choice.emoji} ${choice.label} — ${choice.description}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildInput(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextField(
        controller: controller,
        keyboardType: question.isNumeric ? TextInputType.number : TextInputType.text,
        inputFormatters: question.isNumeric
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        onSubmitted: (_) => onNext?.call(),
        decoration: InputDecoration(
          hintText: question.hint,
          suffixText: question.suffix,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          filled: true,
          fillColor: theme.colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
