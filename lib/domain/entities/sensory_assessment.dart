/// Perfil Sensorial - Modelo Dunn
/// Entidades de Domínio para Avaliações Sensoriais

import 'package:hive/hive.dart';
import '../enums/assessment_enums.dart';

part 'sensory_assessment.g.dart';

// ============================================================================
// ITENS DO QUESTIONÁRIO SENSORIAL
// ============================================================================

/// Metadados de um item sensorial
@HiveType(typeId: 30)
class SensoryItemMetadata {
  @HiveField(0)
  final int systemIndex; // SensorySystem
  
  @HiveField(1)
  final int quadrantIndex; // SensoryQuadrant
  
  @HiveField(2)
  final String category; // ex: "Processamento Auditivo", "Modulação Tátil"

  SensoryItemMetadata({
    required this.systemIndex,
    required this.quadrantIndex,
    required this.category,
  });

  SensorySystem get system => SensorySystem.values[systemIndex];
  SensoryQuadrant get quadrant => SensoryQuadrant.values[quadrantIndex];

  Map<String, dynamic> toJson() => {
    'systemIndex': systemIndex,
    'quadrantIndex': quadrantIndex,
    'category': category,
  };

  factory SensoryItemMetadata.fromJson(Map<String, dynamic> json) {
    return SensoryItemMetadata(
      systemIndex: json['systemIndex'] as int,
      quadrantIndex: json['quadrantIndex'] as int,
      category: json['category'] as String,
    );
  }
}

/// Item individual do questionário sensorial
@HiveType(typeId: 31)
class SensoryQuestionItem {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final int itemNumber;
  
  @HiveField(2)
  final String question;
  
  @HiveField(3)
  final SensoryItemMetadata metadata;
  
  @HiveField(4)
  final int? responseValue; // 1-5 (SensoryFrequency), null=não respondido
  
  @HiveField(5)
  final int contextIndex; // SensoryContext (casa, escola, comunidade)

  SensoryQuestionItem({
    required this.id,
    required this.itemNumber,
    required this.question,
    required this.metadata,
    this.responseValue,
    required this.contextIndex,
  });

  SensoryQuestionItem copyWith({
    String? id,
    int? itemNumber,
    String? question,
    SensoryItemMetadata? metadata,
    int? responseValue,
    int? contextIndex,
  }) {
    return SensoryQuestionItem(
      id: id ?? this.id,
      itemNumber: itemNumber ?? this.itemNumber,
      question: question ?? this.question,
      metadata: metadata ?? this.metadata,
      responseValue: responseValue ?? this.responseValue,
      contextIndex: contextIndex ?? this.contextIndex,
    );
  }

  SensoryFrequency? get response => 
      responseValue != null ? SensoryFrequency.fromValue(responseValue!) : null;
  
  SensoryContext get context => SensoryContext.values[contextIndex];
  
  SensorySystem get system => metadata.system;
  SensoryQuadrant get quadrant => metadata.quadrant;

  Map<String, dynamic> toJson() => {
    'id': id,
    'itemNumber': itemNumber,
    'question': question,
    'metadata': metadata.toJson(),
    'responseValue': responseValue,
    'contextIndex': contextIndex,
  };

  factory SensoryQuestionItem.fromJson(Map<String, dynamic> json) {
    return SensoryQuestionItem(
      id: json['id'] as String,
      itemNumber: json['itemNumber'] as int,
      question: json['question'] as String,
      metadata: SensoryItemMetadata.fromJson(json['metadata'] as Map<String, dynamic>),
      responseValue: json['responseValue'] as int?,
      contextIndex: json['contextIndex'] as int,
    );
  }
}

// ============================================================================
// SEÇÃO DO QUESTIONÁRIO
// ============================================================================

/// Seção do questionário sensorial (agrupada por sistema ou categoria)
@HiveType(typeId: 32)
class SensorySection {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String title;
  
  @HiveField(2)
  final String description;
  
  @HiveField(3)
  final List<SensoryQuestionItem> items;

  SensorySection({
    required this.id,
    required this.title,
    required this.description,
    required this.items,
  });

  SensorySection copyWith({
    String? id,
    String? title,
    String? description,
    List<SensoryQuestionItem>? items,
  }) {
    return SensorySection(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      items: items ?? this.items,
    );
  }

  /// Itens respondidos
  int get answeredCount => items.where((item) => item.responseValue != null).length;
  
  /// Progresso da seção
  double get progress => items.isEmpty ? 0 : answeredCount / items.length;
  
  /// Verifica se a seção está completa
  bool get isComplete => answeredCount == items.length;
  
  /// Soma dos scores da seção
  int calculateRawScore() {
    return items
        .where((item) => item.responseValue != null)
        .fold(0, (sum, item) => sum + item.responseValue!);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'items': items.map((e) => e.toJson()).toList(),
  };

  factory SensorySection.fromJson(Map<String, dynamic> json) {
    return SensorySection(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      items: (json['items'] as List)
          .map((e) => SensoryQuestionItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

// ============================================================================
// RESULTADOS POR QUADRANTE
// ============================================================================

/// Resultado de um quadrante sensorial
@HiveType(typeId: 33)
class QuadrantResult {
  @HiveField(0)
  final int quadrantIndex;
  
  @HiveField(1)
  final int rawScore;
  
  @HiveField(2)
  final int maxPossibleScore;
  
  @HiveField(3)
  final int typicalCutoff; // Limite para "Desempenho Típico"
  
  @HiveField(4)
  final int probableCutoff; // Limite para "Diferença Provável"

  QuadrantResult({
    required this.quadrantIndex,
    required this.rawScore,
    required this.maxPossibleScore,
    required this.typicalCutoff,
    required this.probableCutoff,
  });

  SensoryQuadrant get quadrant => SensoryQuadrant.values[quadrantIndex];
  
  /// Classifica o desempenho
  SensoryPerformance get performance {
    if (rawScore <= typicalCutoff) {
      return SensoryPerformance.typical;
    } else if (rawScore <= probableCutoff) {
      return SensoryPerformance.probableDifference;
    } else {
      return SensoryPerformance.definiteDifference;
    }
  }
  
  /// Porcentagem do score
  double get percentage => maxPossibleScore > 0 ? rawScore / maxPossibleScore : 0;

  Map<String, dynamic> toJson() => {
    'quadrantIndex': quadrantIndex,
    'rawScore': rawScore,
    'maxPossibleScore': maxPossibleScore,
    'typicalCutoff': typicalCutoff,
    'probableCutoff': probableCutoff,
  };

  factory QuadrantResult.fromJson(Map<String, dynamic> json) {
    return QuadrantResult(
      quadrantIndex: json['quadrantIndex'] as int,
      rawScore: json['rawScore'] as int,
      maxPossibleScore: json['maxPossibleScore'] as int,
      typicalCutoff: json['typicalCutoff'] as int,
      probableCutoff: json['probableCutoff'] as int,
    );
  }
}

/// Resultado de um sistema sensorial
@HiveType(typeId: 34)
class SystemResult {
  @HiveField(0)
  final int systemIndex;
  
  @HiveField(1)
  final int rawScore;
  
  @HiveField(2)
  final int maxPossibleScore;
  
  @HiveField(3)
  final int typicalCutoff;
  
  @HiveField(4)
  final int probableCutoff;

  SystemResult({
    required this.systemIndex,
    required this.rawScore,
    required this.maxPossibleScore,
    required this.typicalCutoff,
    required this.probableCutoff,
  });

  SensorySystem get system => SensorySystem.values[systemIndex];
  
  SensoryPerformance get performance {
    if (rawScore <= typicalCutoff) {
      return SensoryPerformance.typical;
    } else if (rawScore <= probableCutoff) {
      return SensoryPerformance.probableDifference;
    } else {
      return SensoryPerformance.definiteDifference;
    }
  }
  
  double get percentage => maxPossibleScore > 0 ? rawScore / maxPossibleScore : 0;

  Map<String, dynamic> toJson() => {
    'systemIndex': systemIndex,
    'rawScore': rawScore,
    'maxPossibleScore': maxPossibleScore,
    'typicalCutoff': typicalCutoff,
    'probableCutoff': probableCutoff,
  };

  factory SystemResult.fromJson(Map<String, dynamic> json) {
    return SystemResult(
      systemIndex: json['systemIndex'] as int,
      rawScore: json['rawScore'] as int,
      maxPossibleScore: json['maxPossibleScore'] as int,
      typicalCutoff: json['typicalCutoff'] as int,
      probableCutoff: json['probableCutoff'] as int,
    );
  }
}

// ============================================================================
// AVALIAÇÃO SENSORIAL COMPLETA
// ============================================================================

/// Avaliação Sensorial Completa
@HiveType(typeId: 35)
class SensoryAssessment {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String patientId;
  
  @HiveField(2)
  final DateTime assessmentDate;
  
  @HiveField(3)
  final String evaluatorName;
  
  @HiveField(4)
  final String informantName;
  
  @HiveField(5)
  final int contextIndex; // SensoryContext (Casa, Escola, Comunidade)
  
  @HiveField(6)
  final int assessmentTypeIndex; // AssessmentType (SPM, Perfil Sensorial)
  
  @HiveField(7)
  final List<SensorySection> sections;
  
  @HiveField(8)
  final List<QuadrantResult>? quadrantResults; // Calculado após completar
  
  @HiveField(9)
  final List<SystemResult>? systemResults; // Calculado após completar
  
  @HiveField(10)
  final int statusIndex;
  
  @HiveField(11)
  final String? notes;
  
  @HiveField(12)
  final DateTime createdAt;
  
  @HiveField(13)
  final DateTime? completedAt;

  SensoryAssessment({
    required this.id,
    required this.patientId,
    required this.assessmentDate,
    required this.evaluatorName,
    required this.informantName,
    required this.contextIndex,
    required this.assessmentTypeIndex,
    required this.sections,
    this.quadrantResults,
    this.systemResults,
    required this.statusIndex,
    this.notes,
    required this.createdAt,
    this.completedAt,
  });

  SensoryContext get context => SensoryContext.values[contextIndex];
  AssessmentType get assessmentType => AssessmentType.values[assessmentTypeIndex];
  AssessmentStatus get status => AssessmentStatus.values[statusIndex];

  /// Todos os itens de todas as seções
  List<SensoryQuestionItem> get allItems => 
      sections.expand((section) => section.items).toList();

  /// Progresso geral
  double get overallProgress {
    final total = allItems.length;
    if (total == 0) return 0;
    final answered = allItems.where((item) => item.responseValue != null).length;
    return answered / total;
  }

  /// Verifica se está completa
  bool get isComplete => sections.every((section) => section.isComplete);

  /// Calcula scores por sistema sensorial
  Map<SensorySystem, int> calculateSystemScores() {
    final scores = <SensorySystem, int>{};
    for (final system in SensorySystem.values) {
      scores[system] = allItems
          .where((item) => item.system == system && item.responseValue != null)
          .fold(0, (sum, item) => sum + item.responseValue!);
    }
    return scores;
  }

  /// Calcula scores por quadrante
  Map<SensoryQuadrant, int> calculateQuadrantScores() {
    final scores = <SensoryQuadrant, int>{};
    for (final quadrant in SensoryQuadrant.values) {
      scores[quadrant] = allItems
          .where((item) => item.quadrant == quadrant && item.responseValue != null)
          .fold(0, (sum, item) => sum + item.responseValue!);
    }
    return scores;
  }

  SensoryAssessment copyWith({
    String? id,
    String? patientId,
    DateTime? assessmentDate,
    String? evaluatorName,
    String? informantName,
    int? contextIndex,
    int? assessmentTypeIndex,
    List<SensorySection>? sections,
    List<QuadrantResult>? quadrantResults,
    List<SystemResult>? systemResults,
    int? statusIndex,
    String? notes,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return SensoryAssessment(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      assessmentDate: assessmentDate ?? this.assessmentDate,
      evaluatorName: evaluatorName ?? this.evaluatorName,
      informantName: informantName ?? this.informantName,
      contextIndex: contextIndex ?? this.contextIndex,
      assessmentTypeIndex: assessmentTypeIndex ?? this.assessmentTypeIndex,
      sections: sections ?? this.sections,
      quadrantResults: quadrantResults ?? this.quadrantResults,
      systemResults: systemResults ?? this.systemResults,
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
    'contextIndex': contextIndex,
    'assessmentTypeIndex': assessmentTypeIndex,
    'sections': sections.map((e) => e.toJson()).toList(),
    'quadrantResults': quadrantResults?.map((e) => e.toJson()).toList(),
    'systemResults': systemResults?.map((e) => e.toJson()).toList(),
    'statusIndex': statusIndex,
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  factory SensoryAssessment.fromJson(Map<String, dynamic> json) {
    return SensoryAssessment(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      assessmentDate: DateTime.parse(json['assessmentDate'] as String),
      evaluatorName: json['evaluatorName'] as String,
      informantName: json['informantName'] as String,
      contextIndex: json['contextIndex'] as int,
      assessmentTypeIndex: json['assessmentTypeIndex'] as int,
      sections: (json['sections'] as List)
          .map((e) => SensorySection.fromJson(e as Map<String, dynamic>))
          .toList(),
      quadrantResults: json['quadrantResults'] != null
          ? (json['quadrantResults'] as List)
              .map((e) => QuadrantResult.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
      systemResults: json['systemResults'] != null
          ? (json['systemResults'] as List)
              .map((e) => SystemResult.fromJson(e as Map<String, dynamic>))
              .toList()
          : null,
      statusIndex: json['statusIndex'] as int,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}

// ============================================================================
// COMPARAÇÃO ENTRE CONTEXTOS
// ============================================================================

/// Comparação de avaliações entre contextos (Casa vs Escola)
class SensoryComparison {
  final SensoryAssessment assessment1;
  final SensoryAssessment assessment2;

  SensoryComparison({
    required this.assessment1,
    required this.assessment2,
  });

  /// Compara scores por sistema
  Map<SensorySystem, List<int>> compareSystemScores() {
    final scores1 = assessment1.calculateSystemScores();
    final scores2 = assessment2.calculateSystemScores();
    
    final comparison = <SensorySystem, List<int>>{};
    for (final system in SensorySystem.values) {
      comparison[system] = [
        scores1[system] ?? 0,
        scores2[system] ?? 0,
      ];
    }
    return comparison;
  }

  /// Compara scores por quadrante
  Map<SensoryQuadrant, List<int>> compareQuadrantScores() {
    final scores1 = assessment1.calculateQuadrantScores();
    final scores2 = assessment2.calculateQuadrantScores();
    
    final comparison = <SensoryQuadrant, List<int>>{};
    for (final quadrant in SensoryQuadrant.values) {
      comparison[quadrant] = [
        scores1[quadrant] ?? 0,
        scores2[quadrant] ?? 0,
      ];
    }
    return comparison;
  }

  /// Identifica diferenças significativas
  List<String> identifySignificantDifferences({int threshold = 10}) {
    final differences = <String>[];
    
    final systemComparison = compareSystemScores();
    for (final entry in systemComparison.entries) {
      final diff = (entry.value[0] - entry.value[1]).abs();
      if (diff >= threshold) {
        differences.add(
          '${entry.key.label}: Diferença de $diff pontos entre '
          '${assessment1.context.label} e ${assessment2.context.label}'
        );
      }
    }
    
    return differences;
  }
}
