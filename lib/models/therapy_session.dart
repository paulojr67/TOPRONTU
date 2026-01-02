import 'therapy_activity.dart';

/// Sessão de terapia
class TherapySession {
  final String id;
  final String patientId;
  final DateTime sessionDate;
  List<SessionActivity> activities;
  String? generalNotes;
  String? behavior; // Comportamento durante a sessão
  String? recommendations; // Recomendações para próxima sessão
  bool isCompleted;
  DateTime createdAt;
  DateTime updatedAt;

  TherapySession({
    required this.id,
    required this.patientId,
    required this.sessionDate,
    List<SessionActivity>? activities,
    this.generalNotes,
    this.behavior,
    this.recommendations,
    this.isCompleted = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : activities = activities ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Calcula a pontuação média da sessão (0-3)
  double get averageScore {
    final completedActivities = activities.where((a) => a.completed && a.assistanceLevel != null);
    if (completedActivities.isEmpty) return 0;
    
    final total = completedActivities.fold<int>(
      0,
      (sum, activity) => sum + (activity.assistanceLevel?.score ?? 0),
    );
    return total / completedActivities.length;
  }

  /// Porcentagem de atividades realizadas de forma independente
  double get independenceRate {
    final completedActivities = activities.where((a) => a.completed);
    if (completedActivities.isEmpty) return 0;
    
    final independent = completedActivities.where(
      (a) => a.assistanceLevel == AssistanceLevel.independent,
    );
    return (independent.length / completedActivities.length) * 100;
  }

  /// Contagem por nível de ajuda
  Map<AssistanceLevel, int> get assistanceLevelCounts {
    final counts = <AssistanceLevel, int>{};
    for (final level in AssistanceLevel.values) {
      counts[level] = activities.where((a) => a.assistanceLevel == level).length;
    }
    return counts;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'sessionDate': sessionDate.toIso8601String(),
      'activities': activities.map((a) => a.toJson()).toList(),
      'generalNotes': generalNotes,
      'behavior': behavior,
      'recommendations': recommendations,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory TherapySession.fromJson(Map<String, dynamic> json) {
    return TherapySession(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      sessionDate: DateTime.parse(json['sessionDate'] as String),
      activities: (json['activities'] as List<dynamic>?)
              ?.map((a) => SessionActivity.fromJson(a as Map<String, dynamic>))
              .toList() ??
          [],
      generalNotes: json['generalNotes'] as String?,
      behavior: json['behavior'] as String?,
      recommendations: json['recommendations'] as String?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  TherapySession copyWith({
    String? id,
    String? patientId,
    DateTime? sessionDate,
    List<SessionActivity>? activities,
    String? generalNotes,
    String? behavior,
    String? recommendations,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TherapySession(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      sessionDate: sessionDate ?? this.sessionDate,
      activities: activities ?? this.activities,
      generalNotes: generalNotes ?? this.generalNotes,
      behavior: behavior ?? this.behavior,
      recommendations: recommendations ?? this.recommendations,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
