/// PEDI - Pediatric Evaluation of Disability Inventory
/// Entidades de Domínio para Avaliação PEDI

import 'package:hive/hive.dart';
import '../enums/assessment_enums.dart';

part 'pedi_assessment.g.dart';

// ============================================================================
// PARTE 1: HABILIDADES FUNCIONAIS (Itens binários 0/1)
// ============================================================================

/// Item individual da Parte 1 - Habilidade Funcional
@HiveType(typeId: 20)
class FunctionalSkillItem {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String description;
  
  @HiveField(2)
  final int domainIndex; // 0=Autocuidado, 1=Mobilidade, 2=Função Social
  
  @HiveField(3)
  final int itemNumber;
  
  @HiveField(4)
  final bool? isCapable; // null=não avaliado, true=capaz, false=incapaz

  FunctionalSkillItem({
    required this.id,
    required this.description,
    required this.domainIndex,
    required this.itemNumber,
    this.isCapable,
  });

  FunctionalSkillItem copyWith({
    String? id,
    String? description,
    int? domainIndex,
    int? itemNumber,
    bool? isCapable,
  }) {
    return FunctionalSkillItem(
      id: id ?? this.id,
      description: description ?? this.description,
      domainIndex: domainIndex ?? this.domainIndex,
      itemNumber: itemNumber ?? this.itemNumber,
      isCapable: isCapable ?? this.isCapable,
    );
  }

  /// Retorna 1 se capaz, 0 se incapaz, null se não avaliado
  int? get score => isCapable == null ? null : (isCapable! ? 1 : 0);
  
  PediDomain get domain => PediDomain.values[domainIndex];

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'domainIndex': domainIndex,
    'itemNumber': itemNumber,
    'isCapable': isCapable,
  };

  factory FunctionalSkillItem.fromJson(Map<String, dynamic> json) {
    return FunctionalSkillItem(
      id: json['id'] as String,
      description: json['description'] as String,
      domainIndex: json['domainIndex'] as int,
      itemNumber: json['itemNumber'] as int,
      isCapable: json['isCapable'] as bool?,
    );
  }
}

/// Domínio completo da Parte 1
@HiveType(typeId: 21)
class FunctionalSkillsDomain {
  @HiveField(0)
  final int domainIndex;
  
  @HiveField(1)
  final List<FunctionalSkillItem> items;

  FunctionalSkillsDomain({
    required this.domainIndex,
    required this.items,
  });

  PediDomain get domain => PediDomain.values[domainIndex];
  String get domainName => domain.label;
  int get totalItems => domain.totalItems;
  
  /// Calcula o score bruto do domínio
  int calculateRawScore() {
    return items.where((item) => item.isCapable == true).length;
  }
  
  /// Itens avaliados
  int get evaluatedCount => items.where((item) => item.isCapable != null).length;
  
  /// Progresso da avaliação (0.0 a 1.0)
  double get progress => items.isEmpty ? 0 : evaluatedCount / items.length;
  
  /// Verifica se o domínio está completo
  bool get isComplete => evaluatedCount == items.length;

  FunctionalSkillsDomain copyWith({
    int? domainIndex,
    List<FunctionalSkillItem>? items,
  }) {
    return FunctionalSkillsDomain(
      domainIndex: domainIndex ?? this.domainIndex,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() => {
    'domainIndex': domainIndex,
    'items': items.map((e) => e.toJson()).toList(),
  };

  factory FunctionalSkillsDomain.fromJson(Map<String, dynamic> json) {
    return FunctionalSkillsDomain(
      domainIndex: json['domainIndex'] as int,
      items: (json['items'] as List)
          .map((e) => FunctionalSkillItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ============================================================================
// PARTE 2: ASSISTÊNCIA DO CUIDADOR (Escala 0-5)
// ============================================================================

/// Item da Parte 2 - Assistência do Cuidador
@HiveType(typeId: 22)
class CaregiverAssistanceItem {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String activityDescription;
  
  @HiveField(2)
  final int domainIndex;
  
  @HiveField(3)
  final int itemNumber;
  
  @HiveField(4)
  final int? assistanceLevel; // 0-5, null=não avaliado

  CaregiverAssistanceItem({
    required this.id,
    required this.activityDescription,
    required this.domainIndex,
    required this.itemNumber,
    this.assistanceLevel,
  });

  CaregiverAssistanceItem copyWith({
    String? id,
    String? activityDescription,
    int? domainIndex,
    int? itemNumber,
    int? assistanceLevel,
  }) {
    return CaregiverAssistanceItem(
      id: id ?? this.id,
      activityDescription: activityDescription ?? this.activityDescription,
      domainIndex: domainIndex ?? this.domainIndex,
      itemNumber: itemNumber ?? this.itemNumber,
      assistanceLevel: assistanceLevel ?? this.assistanceLevel,
    );
  }

  PediDomain get domain => PediDomain.values[domainIndex];
  
  AssistanceLevel? get level => 
      assistanceLevel != null ? AssistanceLevel.fromValue(assistanceLevel!) : null;

  Map<String, dynamic> toJson() => {
    'id': id,
    'activityDescription': activityDescription,
    'domainIndex': domainIndex,
    'itemNumber': itemNumber,
    'assistanceLevel': assistanceLevel,
  };

  factory CaregiverAssistanceItem.fromJson(Map<String, dynamic> json) {
    return CaregiverAssistanceItem(
      id: json['id'] as String,
      activityDescription: json['activityDescription'] as String,
      domainIndex: json['domainIndex'] as int,
      itemNumber: json['itemNumber'] as int,
      assistanceLevel: json['assistanceLevel'] as int?,
    );
  }
}

/// Domínio completo da Parte 2
@HiveType(typeId: 23)
class CaregiverAssistanceDomain {
  @HiveField(0)
  final int domainIndex;
  
  @HiveField(1)
  final List<CaregiverAssistanceItem> items;

  CaregiverAssistanceDomain({
    required this.domainIndex,
    required this.items,
  });

  PediDomain get domain => PediDomain.values[domainIndex];
  String get domainName => domain.label;
  
  /// Calcula o score bruto (soma dos níveis de assistência)
  int calculateRawScore() {
    return items
        .where((item) => item.assistanceLevel != null)
        .fold(0, (sum, item) => sum + item.assistanceLevel!);
  }
  
  /// Score máximo possível
  int get maxPossibleScore => items.length * 5;
  
  /// Itens avaliados
  int get evaluatedCount => items.where((item) => item.assistanceLevel != null).length;
  
  /// Progresso da avaliação
  double get progress => items.isEmpty ? 0 : evaluatedCount / items.length;
  
  /// Média de assistência
  double get averageAssistance {
    final evaluated = items.where((item) => item.assistanceLevel != null);
    if (evaluated.isEmpty) return 0;
    return evaluated.fold(0, (sum, item) => sum + item.assistanceLevel!) / evaluated.length;
  }

  Map<String, dynamic> toJson() => {
    'domainIndex': domainIndex,
    'items': items.map((e) => e.toJson()).toList(),
  };

  factory CaregiverAssistanceDomain.fromJson(Map<String, dynamic> json) {
    return CaregiverAssistanceDomain(
      domainIndex: json['domainIndex'] as int,
      items: (json['items'] as List)
          .map((e) => CaregiverAssistanceItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ============================================================================
// PARTE 3: MODIFICAÇÕES DO AMBIENTE
// ============================================================================

/// Item da Parte 3 - Modificação do Ambiente
@HiveType(typeId: 24)
class EnvironmentModificationItem {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String areaDescription;
  
  @HiveField(2)
  final int domainIndex;
  
  @HiveField(3)
  final int modificationIndex; // 0-3 para EnvironmentModification

  EnvironmentModificationItem({
    required this.id,
    required this.areaDescription,
    required this.domainIndex,
    required this.modificationIndex,
  });

  EnvironmentModificationItem copyWith({
    String? id,
    String? areaDescription,
    int? domainIndex,
    int? modificationIndex,
  }) {
    return EnvironmentModificationItem(
      id: id ?? this.id,
      areaDescription: areaDescription ?? this.areaDescription,
      domainIndex: domainIndex ?? this.domainIndex,
      modificationIndex: modificationIndex ?? this.modificationIndex,
    );
  }

  PediDomain get domain => PediDomain.values[domainIndex];
  EnvironmentModification get modification => 
      EnvironmentModification.values[modificationIndex];

  Map<String, dynamic> toJson() => {
    'id': id,
    'areaDescription': areaDescription,
    'domainIndex': domainIndex,
    'modificationIndex': modificationIndex,
  };

  factory EnvironmentModificationItem.fromJson(Map<String, dynamic> json) {
    return EnvironmentModificationItem(
      id: json['id'] as String,
      areaDescription: json['areaDescription'] as String,
      domainIndex: json['domainIndex'] as int,
      modificationIndex: json['modificationIndex'] as int,
    );
  }
}

// ============================================================================
// AVALIAÇÃO PEDI COMPLETA
// ============================================================================

/// Avaliação PEDI completa com todas as partes
@HiveType(typeId: 25)
class PediAssessment {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String patientId;
  
  @HiveField(2)
  final DateTime assessmentDate;
  
  @HiveField(3)
  final String evaluatorName;
  
  @HiveField(4)
  final String informantName; // Quem respondeu (pais, cuidador)
  
  @HiveField(5)
  final List<FunctionalSkillsDomain> functionalSkills; // Parte 1
  
  @HiveField(6)
  final List<CaregiverAssistanceDomain> caregiverAssistance; // Parte 2
  
  @HiveField(7)
  final List<EnvironmentModificationItem> environmentModifications; // Parte 3
  
  @HiveField(8)
  final int statusIndex; // AssessmentStatus
  
  @HiveField(9)
  final String? notes;
  
  @HiveField(10)
  final DateTime createdAt;
  
  @HiveField(11)
  final DateTime? completedAt;

  PediAssessment({
    required this.id,
    required this.patientId,
    required this.assessmentDate,
    required this.evaluatorName,
    required this.informantName,
    required this.functionalSkills,
    required this.caregiverAssistance,
    required this.environmentModifications,
    required this.statusIndex,
    this.notes,
    required this.createdAt,
    this.completedAt,
  });

  AssessmentStatus get status => AssessmentStatus.values[statusIndex];

  /// Calcula scores brutos da Parte 1 por domínio
  Map<PediDomain, int> calculateFunctionalSkillsScores() {
    final scores = <PediDomain, int>{};
    for (final domain in functionalSkills) {
      scores[domain.domain] = domain.calculateRawScore();
    }
    return scores;
  }

  /// Calcula scores brutos da Parte 2 por domínio
  Map<PediDomain, int> calculateCaregiverAssistanceScores() {
    final scores = <PediDomain, int>{};
    for (final domain in caregiverAssistance) {
      scores[domain.domain] = domain.calculateRawScore();
    }
    return scores;
  }

  /// Progresso geral da avaliação
  double get overallProgress {
    double totalProgress = 0;
    int count = 0;
    
    for (final domain in functionalSkills) {
      totalProgress += domain.progress;
      count++;
    }
    for (final domain in caregiverAssistance) {
      totalProgress += domain.progress;
      count++;
    }
    
    return count > 0 ? totalProgress / count : 0;
  }

  /// Verifica se a avaliação está completa
  bool get isComplete {
    final skillsComplete = functionalSkills.every((d) => d.isComplete);
    final assistanceComplete = caregiverAssistance.every((d) => d.progress == 1.0);
    return skillsComplete && assistanceComplete;
  }

  PediAssessment copyWith({
    String? id,
    String? patientId,
    DateTime? assessmentDate,
    String? evaluatorName,
    String? informantName,
    List<FunctionalSkillsDomain>? functionalSkills,
    List<CaregiverAssistanceDomain>? caregiverAssistance,
    List<EnvironmentModificationItem>? environmentModifications,
    int? statusIndex,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return PediAssessment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      assessmentDate: assessmentDate ?? this.assessmentDate,
      evaluatorName: evaluatorName ?? this.evaluatorName,
      informantName: informantName ?? this.informantName,
      functionalSkills: functionalSkills ?? this.functionalSkills,
      caregiverAssistance: caregiverAssistance ?? this.caregiverAssistance,
      environmentModifications: environmentModifications ?? this.environmentModifications,
      statusIndex: statusIndex ?? this.statusIndex,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'patientId': patientId,
    'assessmentDate': assessmentDate.toIso8601String(),
    'evaluatorName': evaluatorName,
    'informantName': informantName,
    'functionalSkills': functionalSkills.map((e) => e.toJson()).toList(),
    'caregiverAssistance': caregiverAssistance.map((e) => e.toJson()).toList(),
    'environmentModifications': environmentModifications.map((e) => e.toJson()).toList(),
    'statusIndex': statusIndex,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory PediAssessment.fromJson(Map<String, dynamic> json) {
    return PediAssessment(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      assessmentDate: DateTime.parse(json['assessmentDate'] as String),
      evaluatorName: json['evaluatorName'] as String,
      informantName: json['informantName'] as String,
      functionalSkills: (json['functionalSkills'] as List)
          .map((e) => FunctionalSkillsDomain.fromJson(e as Map<String, dynamic>))
          .toList(),
      caregiverAssistance: (json['caregiverAssistance'] as List)
          .map((e) => CaregiverAssistanceDomain.fromJson(e as Map<String, dynamic>))
          .toList(),
      environmentModifications: (json['environmentModifications'] as List)
          .map((e) => EnvironmentModificationItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      statusIndex: json['statusIndex'] as int,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt'] as String) 
          : null,
    );
  }
}
