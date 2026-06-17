import '../../l10n/app_localizations.dart';

class UserProfile {
  final String name;
  final String occupation;
  final int? monthlyIncomeCents;
  final String personality;
  final String? financialGoal;
  final String? financialConcern;
  final DateTime createdAt;

  // Nuevos campos v2
  final int? monthlySalaryNetCents;
  final int? workingHoursPerMonth;
  final int distribNeeds;
  final int distribWants;
  final int distribSavings;
  final DateTime? lastReflectionDate;
  final String? lastTipId;

  UserProfile({
    required this.name,
    required this.occupation,
    this.monthlyIncomeCents,
    required this.personality,
    this.financialGoal,
    this.financialConcern,
    required this.createdAt,
    this.monthlySalaryNetCents,
    this.workingHoursPerMonth,
    this.distribNeeds = 50,
    this.distribWants = 30,
    this.distribSavings = 20,
    this.lastReflectionDate,
    this.lastTipId,
  });

  String get personalityLabel {
    switch (personality) {
      case 'directo':
        return 'Directo y al grano';
      case 'calido':
        return 'Cálido y alentador';
      case 'analitico':
        return 'Analítico y detallado';
      case 'motivador':
        return 'Motivador y enérgico';
      default:
        return personality;
    }
  }

  String getLocalizedPersonalityLabel(AppLocalizations l10n) {
    switch (personality) {
      case 'directo':
        return l10n.personality_direct;
      case 'calido':
        return l10n.personality_warm;
      case 'analitico':
        return l10n.personality_analytical;
      case 'motivador':
        return l10n.personality_motivational;
      default:
        return personality;
    }
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'occupation': occupation,
        'monthlyIncomeCents': monthlyIncomeCents,
        'personality': personality,
        'financialGoal': financialGoal,
        'financialConcern': financialConcern,
        'createdAt': createdAt.toIso8601String(),
        'monthlySalaryNetCents': monthlySalaryNetCents,
        'workingHoursPerMonth': workingHoursPerMonth,
        'distribNeeds': distribNeeds,
        'distribWants': distribWants,
        'distribSavings': distribSavings,
        'lastReflectionDate': lastReflectionDate?.toIso8601String(),
        'lastTipId': lastTipId,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String,
        occupation: json['occupation'] as String,
        monthlyIncomeCents: json['monthlyIncomeCents'] as int?,
        personality: json['personality'] as String,
        financialGoal: json['financialGoal'] as String?,
        financialConcern: json['financialConcern'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        monthlySalaryNetCents: json['monthlySalaryNetCents'] as int?,
        workingHoursPerMonth: json['workingHoursPerMonth'] as int?,
        distribNeeds: json['distribNeeds'] as int? ?? 50,
        distribWants: json['distribWants'] as int? ?? 30,
        distribSavings: json['distribSavings'] as int? ?? 20,
        lastReflectionDate: json['lastReflectionDate'] != null
            ? DateTime.parse(json['lastReflectionDate'] as String)
            : null,
        lastTipId: json['lastTipId'] as String?,
      );
}
