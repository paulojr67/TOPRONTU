/// Nível de ajuda necessária para realizar a atividade
enum AssistanceLevel {
  independent, // Independente
  verbal, // Ajuda verbal
  physical, // Ajuda física
  notPerformed, // Não realizado
}

extension AssistanceLevelExtension on AssistanceLevel {
  String get label {
    switch (this) {
      case AssistanceLevel.independent:
        return 'Independente';
      case AssistanceLevel.verbal:
        return 'Ajuda Verbal';
      case AssistanceLevel.physical:
        return 'Ajuda Física';
      case AssistanceLevel.notPerformed:
        return 'Não Realizado';
    }
  }

  String get shortLabel {
    switch (this) {
      case AssistanceLevel.independent:
        return 'IND';
      case AssistanceLevel.verbal:
        return 'VER';
      case AssistanceLevel.physical:
        return 'FIS';
      case AssistanceLevel.notPerformed:
        return 'N/R';
    }
  }

  int get score {
    switch (this) {
      case AssistanceLevel.independent:
        return 3;
      case AssistanceLevel.verbal:
        return 2;
      case AssistanceLevel.physical:
        return 1;
      case AssistanceLevel.notPerformed:
        return 0;
    }
  }

  String get color {
    switch (this) {
      case AssistanceLevel.independent:
        return '4CAF50'; // Green
      case AssistanceLevel.verbal:
        return 'FFC107'; // Amber
      case AssistanceLevel.physical:
        return 'FF9800'; // Orange
      case AssistanceLevel.notPerformed:
        return '9E9E9E'; // Grey
    }
  }
}

/// Objetivo terapêutico
enum TherapeuticGoal {
  fineMotor, // Motricidade fina
  grossMotor, // Motricidade grossa
  sensoryRegulation, // Regulação sensorial
  visualPerception, // Percepção visual
  praxis, // Praxia
  selfCare, // Autocuidado (AVDs)
  socialSkills, // Habilidades sociais
  cognition, // Cognição
  handwriting, // Escrita/Grafomotricidade
  playSkills, // Habilidades de brincar
}

extension TherapeuticGoalExtension on TherapeuticGoal {
  String get label {
    switch (this) {
      case TherapeuticGoal.fineMotor:
        return 'Motricidade Fina';
      case TherapeuticGoal.grossMotor:
        return 'Motricidade Grossa';
      case TherapeuticGoal.sensoryRegulation:
        return 'Regulação Sensorial';
      case TherapeuticGoal.visualPerception:
        return 'Percepção Visual';
      case TherapeuticGoal.praxis:
        return 'Praxia';
      case TherapeuticGoal.selfCare:
        return 'Autocuidado (AVDs)';
      case TherapeuticGoal.socialSkills:
        return 'Habilidades Sociais';
      case TherapeuticGoal.cognition:
        return 'Cognição';
      case TherapeuticGoal.handwriting:
        return 'Grafomotricidade';
      case TherapeuticGoal.playSkills:
        return 'Brincar Funcional';
    }
  }

  String get icon {
    switch (this) {
      case TherapeuticGoal.fineMotor:
        return '✋';
      case TherapeuticGoal.grossMotor:
        return '🏃';
      case TherapeuticGoal.sensoryRegulation:
        return '🧠';
      case TherapeuticGoal.visualPerception:
        return '👁️';
      case TherapeuticGoal.praxis:
        return '🎯';
      case TherapeuticGoal.selfCare:
        return '🪥';
      case TherapeuticGoal.socialSkills:
        return '🤝';
      case TherapeuticGoal.cognition:
        return '💡';
      case TherapeuticGoal.handwriting:
        return '✏️';
      case TherapeuticGoal.playSkills:
        return '🎮';
    }
  }
}

/// Atividade terapêutica pré-definida
class TherapyActivityTemplate {
  final String id;
  final String name;
  final String description;
  final TherapeuticGoal goal;
  final int minAgeMonths;
  final int maxAgeMonths;
  final List<String> materials;

  const TherapyActivityTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.goal,
    required this.minAgeMonths,
    required this.maxAgeMonths,
    this.materials = const [],
  });

  bool isAppropriateForAge(int ageInMonths) {
    return ageInMonths >= minAgeMonths && ageInMonths <= maxAgeMonths;
  }
}

/// Atividade realizada em uma sessão
class SessionActivity {
  final String id;
  final String activityName;
  final TherapeuticGoal goal;
  bool completed;
  AssistanceLevel? assistanceLevel;
  String? notes;
  DateTime? completedAt;

  SessionActivity({
    required this.id,
    required this.activityName,
    required this.goal,
    this.completed = false,
    this.assistanceLevel,
    this.notes,
    this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activityName': activityName,
      'goal': goal.index,
      'completed': completed,
      'assistanceLevel': assistanceLevel?.index,
      'notes': notes,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory SessionActivity.fromJson(Map<String, dynamic> json) {
    return SessionActivity(
      id: json['id'] as String,
      activityName: json['activityName'] as String,
      goal: TherapeuticGoal.values[json['goal'] as int],
      completed: json['completed'] as bool? ?? false,
      assistanceLevel: json['assistanceLevel'] != null
          ? AssistanceLevel.values[json['assistanceLevel'] as int]
          : null,
      notes: json['notes'] as String?,
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}
