/// Tipo de registro da família
enum FamilyRecordType {
  activityDone, // Atividade realizada
  crisis, // Crise
  sensoryIssue, // Problema sensorial
  behaviorNote, // Observação comportamental
  milestone, // Marco de desenvolvimento
  other, // Outro
}

extension FamilyRecordTypeExtension on FamilyRecordType {
  String get label {
    switch (this) {
      case FamilyRecordType.activityDone:
        return 'Atividade Realizada';
      case FamilyRecordType.crisis:
        return 'Crise';
      case FamilyRecordType.sensoryIssue:
        return 'Problema Sensorial';
      case FamilyRecordType.behaviorNote:
        return 'Observação Comportamental';
      case FamilyRecordType.milestone:
        return 'Marco de Desenvolvimento';
      case FamilyRecordType.other:
        return 'Outro';
    }
  }

  String get icon {
    switch (this) {
      case FamilyRecordType.activityDone:
        return '✅';
      case FamilyRecordType.crisis:
        return '⚠️';
      case FamilyRecordType.sensoryIssue:
        return '🔊';
      case FamilyRecordType.behaviorNote:
        return '📝';
      case FamilyRecordType.milestone:
        return '🌟';
      case FamilyRecordType.other:
        return '📌';
    }
  }

  String get color {
    switch (this) {
      case FamilyRecordType.activityDone:
        return '4CAF50'; // Green
      case FamilyRecordType.crisis:
        return 'F44336'; // Red
      case FamilyRecordType.sensoryIssue:
        return 'FF9800'; // Orange
      case FamilyRecordType.behaviorNote:
        return '2196F3'; // Blue
      case FamilyRecordType.milestone:
        return 'FFD700'; // Gold
      case FamilyRecordType.other:
        return '9E9E9E'; // Grey
    }
  }
}

/// Intensidade do evento (para crises e problemas sensoriais)
enum EventIntensity {
  low, // Leve
  medium, // Moderado
  high, // Intenso
}

extension EventIntensityExtension on EventIntensity {
  String get label {
    switch (this) {
      case EventIntensity.low:
        return 'Leve';
      case EventIntensity.medium:
        return 'Moderado';
      case EventIntensity.high:
        return 'Intenso';
    }
  }

  int get value {
    switch (this) {
      case EventIntensity.low:
        return 1;
      case EventIntensity.medium:
        return 2;
      case EventIntensity.high:
        return 3;
    }
  }
}

/// Registro feito pela família
class FamilyRecord {
  final String id;
  final String patientId;
  final FamilyRecordType type;
  final DateTime recordDate;
  final String description;
  EventIntensity? intensity;
  String? trigger; // O que causou (para crises)
  String? duration; // Duração (para crises)
  String? intervention; // O que foi feito para ajudar
  bool viewedByTherapist;
  DateTime createdAt;

  FamilyRecord({
    required this.id,
    required this.patientId,
    required this.type,
    required this.recordDate,
    required this.description,
    this.intensity,
    this.trigger,
    this.duration,
    this.intervention,
    this.viewedByTherapist = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patientId,
      'type': type.index,
      'recordDate': recordDate.toIso8601String(),
      'description': description,
      'intensity': intensity?.index,
      'trigger': trigger,
      'duration': duration,
      'intervention': intervention,
      'viewedByTherapist': viewedByTherapist,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FamilyRecord.fromJson(Map<String, dynamic> json) {
    return FamilyRecord(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      type: FamilyRecordType.values[json['type'] as int],
      recordDate: DateTime.parse(json['recordDate'] as String),
      description: json['description'] as String,
      intensity: json['intensity'] != null
          ? EventIntensity.values[json['intensity'] as int]
          : null,
      trigger: json['trigger'] as String?,
      duration: json['duration'] as String?,
      intervention: json['intervention'] as String?,
      viewedByTherapist: json['viewedByTherapist'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  FamilyRecord copyWith({
    String? id,
    String? patientId,
    FamilyRecordType? type,
    DateTime? recordDate,
    String? description,
    EventIntensity? intensity,
    String? trigger,
    String? duration,
    String? intervention,
    bool? viewedByTherapist,
    DateTime? createdAt,
  }) {
    return FamilyRecord(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      type: type ?? this.type,
      recordDate: recordDate ?? this.recordDate,
      description: description ?? this.description,
      intensity: intensity ?? this.intensity,
      trigger: trigger ?? this.trigger,
      duration: duration ?? this.duration,
      intervention: intervention ?? this.intervention,
      viewedByTherapist: viewedByTherapist ?? this.viewedByTherapist,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
