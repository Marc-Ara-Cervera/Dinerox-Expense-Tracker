class UserProfile {
  final String name;
  final String occupation;
  final int? monthlyIncomeCents;
  final String personality;
  final String? financialGoal;
  final String? financialConcern;
  final DateTime createdAt;

  UserProfile({
    required this.name,
    required this.occupation,
    this.monthlyIncomeCents,
    required this.personality,
    this.financialGoal,
    this.financialConcern,
    required this.createdAt,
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

  Map<String, dynamic> toJson() => {
        'name': name,
        'occupation': occupation,
        'monthlyIncomeCents': monthlyIncomeCents,
        'personality': personality,
        'financialGoal': financialGoal,
        'financialConcern': financialConcern,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String,
        occupation: json['occupation'] as String,
        monthlyIncomeCents: json['monthlyIncomeCents'] as int?,
        personality: json['personality'] as String,
        financialGoal: json['financialGoal'] as String?,
        financialConcern: json['financialConcern'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
