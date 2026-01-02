/// SensoryProfileAnalyzer - Analisador de Perfil Sensorial (Modelo Dunn)
/// Camada de Aplicação para análise de avaliações sensoriais

import '../../domain/entities/sensory_assessment.dart';
import '../../domain/enums/assessment_enums.dart';

/// Limites de corte para classificação (valores provisórios)
/// Estes valores devem ser calibrados com base em dados normativos reais
class SensoryCutoffs {
  // Limites por Quadrante
  static const Map<SensoryQuadrant, Map<String, int>> quadrantCutoffs = {
    SensoryQuadrant.lowRegistration: {'typical': 25, 'probable': 35},
    SensoryQuadrant.sensationSeeking: {'typical': 25, 'probable': 35},
    SensoryQuadrant.sensoryAvoidance: {'typical': 25, 'probable': 35},
    SensoryQuadrant.sensitiveSensory: {'typical': 25, 'probable': 35},
  };

  // Limites por Sistema Sensorial
  static const Map<SensorySystem, Map<String, int>> systemCutoffs = {
    SensorySystem.auditory: {'typical': 20, 'probable': 30},
    SensorySystem.visual: {'typical': 20, 'probable': 30},
    SensorySystem.tactile: {'typical': 20, 'probable': 30},
    SensorySystem.vestibular: {'typical': 20, 'probable': 30},
    SensorySystem.proprioceptive: {'typical': 20, 'probable': 30},
    SensorySystem.oral: {'typical': 15, 'probable': 22},
  };
}

/// Resultado da análise sensorial
class SensoryAnalysisResult {
  final String assessmentId;
  final String patientId;
  final DateTime assessmentDate;
  final SensoryContext context;
  final Map<SensoryQuadrant, QuadrantAnalysis> quadrantAnalyses;
  final Map<SensorySystem, SystemAnalysis> systemAnalyses;
  final List<String> primaryConcerns;
  final List<String> clinicalImplications;
  final SensoryProfile overallProfile;

  SensoryAnalysisResult({
    required this.assessmentId,
    required this.patientId,
    required this.assessmentDate,
    required this.context,
    required this.quadrantAnalyses,
    required this.systemAnalyses,
    required this.primaryConcerns,
    required this.clinicalImplications,
    required this.overallProfile,
  });

  Map<String, dynamic> toJson() => {
    'assessmentId': assessmentId,
    'patientId': patientId,
    'assessmentDate': assessmentDate.toIso8601String(),
    'context': context.label,
    'quadrantAnalyses': quadrantAnalyses.map(
      (k, v) => MapEntry(k.label, v.toJson()),
    ),
    'systemAnalyses': systemAnalyses.map(
      (k, v) => MapEntry(k.label, v.toJson()),
    ),
    'primaryConcerns': primaryConcerns,
    'clinicalImplications': clinicalImplications,
    'overallProfile': overallProfile.toJson(),
  };
}

/// Análise de um quadrante específico
class QuadrantAnalysis {
  final SensoryQuadrant quadrant;
  final int rawScore;
  final int maxPossibleScore;
  final double percentage;
  final SensoryPerformance performance;
  final String interpretation;
  final List<String> behavioralIndicators;

  QuadrantAnalysis({
    required this.quadrant,
    required this.rawScore,
    required this.maxPossibleScore,
    required this.percentage,
    required this.performance,
    required this.interpretation,
    required this.behavioralIndicators,
  });

  Map<String, dynamic> toJson() => {
    'quadrant': quadrant.label,
    'rawScore': rawScore,
    'maxPossibleScore': maxPossibleScore,
    'percentage': percentage,
    'performance': performance.label,
    'interpretation': interpretation,
    'behavioralIndicators': behavioralIndicators,
  };
}

/// Análise de um sistema sensorial específico
class SystemAnalysis {
  final SensorySystem system;
  final int rawScore;
  final int maxPossibleScore;
  final double percentage;
  final SensoryPerformance performance;
  final String interpretation;
  final List<String> recommendations;

  SystemAnalysis({
    required this.system,
    required this.rawScore,
    required this.maxPossibleScore,
    required this.percentage,
    required this.performance,
    required this.interpretation,
    required this.recommendations,
  });

  Map<String, dynamic> toJson() => {
    'system': system.label,
    'rawScore': rawScore,
    'maxPossibleScore': maxPossibleScore,
    'percentage': percentage,
    'performance': performance.label,
    'interpretation': interpretation,
    'recommendations': recommendations,
  };
}

/// Perfil sensorial geral
class SensoryProfile {
  final SensoryQuadrant? dominantQuadrant;
  final List<SensorySystem> affectedSystems;
  final String profileDescription;
  final double regulationScore; // 0-100

  SensoryProfile({
    this.dominantQuadrant,
    required this.affectedSystems,
    required this.profileDescription,
    required this.regulationScore,
  });

  Map<String, dynamic> toJson() => {
    'dominantQuadrant': dominantQuadrant?.label,
    'affectedSystems': affectedSystems.map((s) => s.label).toList(),
    'profileDescription': profileDescription,
    'regulationScore': regulationScore,
  };
}

/// Analisador de Perfil Sensorial
class SensoryProfileAnalyzer {
  /// Analisa uma avaliação sensorial completa
  SensoryAnalysisResult analyze(SensoryAssessment assessment) {
    // Calcular scores por quadrante
    final quadrantScores = assessment.calculateQuadrantScores();
    final quadrantAnalyses = <SensoryQuadrant, QuadrantAnalysis>{};
    
    for (final quadrant in SensoryQuadrant.values) {
      quadrantAnalyses[quadrant] = _analyzeQuadrant(
        quadrant,
        quadrantScores[quadrant] ?? 0,
        _getMaxScoreForQuadrant(assessment, quadrant),
      );
    }

    // Calcular scores por sistema
    final systemScores = assessment.calculateSystemScores();
    final systemAnalyses = <SensorySystem, SystemAnalysis>{};
    
    for (final system in SensorySystem.values) {
      systemAnalyses[system] = _analyzeSystem(
        system,
        systemScores[system] ?? 0,
        _getMaxScoreForSystem(assessment, system),
      );
    }

    // Identificar preocupações primárias
    final concerns = _identifyPrimaryConcerns(quadrantAnalyses, systemAnalyses);

    // Gerar implicações clínicas
    final implications = _generateClinicalImplications(
      quadrantAnalyses,
      systemAnalyses,
    );

    // Determinar perfil geral
    final profile = _determineOverallProfile(quadrantAnalyses, systemAnalyses);

    return SensoryAnalysisResult(
      assessmentId: assessment.id,
      patientId: assessment.patientId,
      assessmentDate: assessment.assessmentDate,
      context: assessment.context,
      quadrantAnalyses: quadrantAnalyses,
      systemAnalyses: systemAnalyses,
      primaryConcerns: concerns,
      clinicalImplications: implications,
      overallProfile: profile,
    );
  }

  /// Analisa um quadrante específico
  QuadrantAnalysis _analyzeQuadrant(
    SensoryQuadrant quadrant,
    int rawScore,
    int maxScore,
  ) {
    final percentage = maxScore > 0 ? rawScore / maxScore : 0.0;
    final cutoffs = SensoryCutoffs.quadrantCutoffs[quadrant]!;
    
    final performance = _classifyPerformance(
      rawScore,
      cutoffs['typical']!,
      cutoffs['probable']!,
    );

    final interpretation = _getQuadrantInterpretation(quadrant, performance);
    final indicators = _getQuadrantBehavioralIndicators(quadrant, performance);

    return QuadrantAnalysis(
      quadrant: quadrant,
      rawScore: rawScore,
      maxPossibleScore: maxScore,
      percentage: percentage,
      performance: performance,
      interpretation: interpretation,
      behavioralIndicators: indicators,
    );
  }

  /// Analisa um sistema sensorial específico
  SystemAnalysis _analyzeSystem(
    SensorySystem system,
    int rawScore,
    int maxScore,
  ) {
    final percentage = maxScore > 0 ? rawScore / maxScore : 0.0;
    final cutoffs = SensoryCutoffs.systemCutoffs[system]!;
    
    final performance = _classifyPerformance(
      rawScore,
      cutoffs['typical']!,
      cutoffs['probable']!,
    );

    final interpretation = _getSystemInterpretation(system, performance);
    final recommendations = _getSystemRecommendations(system, performance);

    return SystemAnalysis(
      system: system,
      rawScore: rawScore,
      maxPossibleScore: maxScore,
      percentage: percentage,
      performance: performance,
      interpretation: interpretation,
      recommendations: recommendations,
    );
  }

  /// Classifica o desempenho baseado nos scores
  SensoryPerformance _classifyPerformance(
    int rawScore,
    int typicalCutoff,
    int probableCutoff,
  ) {
    if (rawScore <= typicalCutoff) {
      return SensoryPerformance.typical;
    } else if (rawScore <= probableCutoff) {
      return SensoryPerformance.probableDifference;
    } else {
      return SensoryPerformance.definiteDifference;
    }
  }

  /// Obtém interpretação do quadrante
  String _getQuadrantInterpretation(
    SensoryQuadrant quadrant,
    SensoryPerformance performance,
  ) {
    if (performance == SensoryPerformance.typical) {
      return 'Processamento típico no quadrante ${quadrant.label}';
    }

    final severity = performance == SensoryPerformance.definiteDifference
        ? 'significativa'
        : 'possível';

    switch (quadrant) {
      case SensoryQuadrant.lowRegistration:
        return 'Diferença $severity: Criança pode não perceber estímulos sensoriais, '
            'parecendo desatenta ou desligada do ambiente.';
      case SensoryQuadrant.sensationSeeking:
        return 'Diferença $severity: Criança busca ativamente experiências sensoriais intensas, '
            'pode parecer hiperativa ou impulsiva.';
      case SensoryQuadrant.sensoryAvoidance:
        return 'Diferença $severity: Criança evita ativamente estímulos sensoriais, '
            'pode parecer ansiosa ou rígida.';
      case SensoryQuadrant.sensitiveSensory:
        return 'Diferença $severity: Criança é altamente sensível a estímulos, '
            'pode se distrair facilmente ou reagir excessivamente.';
    }
  }

  /// Obtém indicadores comportamentais do quadrante
  List<String> _getQuadrantBehavioralIndicators(
    SensoryQuadrant quadrant,
    SensoryPerformance performance,
  ) {
    if (performance == SensoryPerformance.typical) {
      return ['Comportamento dentro do esperado'];
    }

    switch (quadrant) {
      case SensoryQuadrant.lowRegistration:
        return [
          'Parece não ouvir quando chamado',
          'Não percebe quando está sujo ou molhado',
          'Não nota quando pessoas entram no ambiente',
          'Demora a reagir a estímulos',
          'Parece letárgico ou cansado',
        ];
      case SensoryQuadrant.sensationSeeking:
        return [
          'Toca tudo e todos',
          'Faz barulhos excessivos',
          'Busca movimento intenso (pular, correr, girar)',
          'Gosta de comidas muito temperadas',
          'Não para quieto',
        ];
      case SensoryQuadrant.sensoryAvoidance:
        return [
          'Evita toques ou abraços',
          'Recusa certas texturas de roupas',
          'Tampa os ouvidos com frequência',
          'Evita playground ou ambientes agitados',
          'Tem rituais rígidos',
        ];
      case SensoryQuadrant.sensitiveSensory:
        return [
          'Distrai-se com sons de fundo',
          'Incomoda-se com etiquetas de roupas',
          'Nota mudanças sutis no ambiente',
          'Reclama de luzes fortes',
          'Ansiedade em ambientes novos',
        ];
    }
  }

  /// Obtém interpretação do sistema sensorial
  String _getSystemInterpretation(
    SensorySystem system,
    SensoryPerformance performance,
  ) {
    if (performance == SensoryPerformance.typical) {
      return 'Processamento ${system.label} dentro do esperado';
    }

    final severity = performance == SensoryPerformance.definiteDifference
        ? 'significativas'
        : 'possíveis';

    switch (system) {
      case SensorySystem.auditory:
        return 'Diferenças $severity no processamento auditivo: '
            'pode afetar atenção a instruções e filtragem de sons.';
      case SensorySystem.visual:
        return 'Diferenças $severity no processamento visual: '
            'pode afetar leitura, escrita e organização espacial.';
      case SensorySystem.tactile:
        return 'Diferenças $severity no processamento tátil: '
            'pode afetar manipulação de objetos e tolerância a texturas.';
      case SensorySystem.vestibular:
        return 'Diferenças $severity no processamento vestibular: '
            'pode afetar equilíbrio, coordenação e tolerância a movimento.';
      case SensorySystem.proprioceptive:
        return 'Diferenças $severity no processamento proprioceptivo: '
            'pode afetar consciência corporal e graduação de força.';
      case SensorySystem.oral:
        return 'Diferenças $severity no processamento oral: '
            'pode afetar alimentação, fala e comportamentos orais.';
    }
  }

  /// Obtém recomendações para o sistema sensorial
  List<String> _getSystemRecommendations(
    SensorySystem system,
    SensoryPerformance performance,
  ) {
    if (performance == SensoryPerformance.typical) {
      return ['Manter estimulação sensorial adequada'];
    }

    switch (system) {
      case SensorySystem.auditory:
        return [
          'Reduzir ruídos de fundo durante atividades focadas',
          'Usar pistas visuais para complementar instruções verbais',
          'Considerar protetores auriculares em ambientes barulhentos',
          'Oferecer música calma para regulação',
        ];
      case SensorySystem.visual:
        return [
          'Organizar ambiente visual (menos poluição visual)',
          'Usar iluminação adequada',
          'Oferecer pausas visuais durante trabalho de mesa',
          'Considerar uso de guias de leitura',
        ];
      case SensorySystem.tactile:
        return [
          'Respeitar preferências de textura em roupas',
          'Introduzir novas texturas gradualmente',
          'Oferecer atividades de pressão profunda',
          'Usar materiais previsíveis em atividades manuais',
        ];
      case SensorySystem.vestibular:
        return [
          'Oferecer pausas de movimento durante atividades sedentárias',
          'Usar cadeiras com movimento ou bolas de exercício',
          'Atividades de balanço para regulação',
          'Evitar movimentos bruscos sem preparação',
        ];
      case SensorySystem.proprioceptive:
        return [
          'Atividades de trabalho pesado (carregar, empurrar, puxar)',
          'Usar coletes ponderados ou cobertores pesados',
          'Exercícios de resistência antes de atividades focadas',
          'Oferecer objetos para manipular durante atenção',
        ];
      case SensorySystem.oral:
        return [
          'Oferecer alimentos crocantes ou mastigáveis',
          'Usar canudos ou garrafas esportivas',
          'Oferecer objetos seguros para morder',
          'Introduzir novos sabores/texturas gradualmente',
        ];
    }
  }

  /// Identifica preocupações primárias
  List<String> _identifyPrimaryConcerns(
    Map<SensoryQuadrant, QuadrantAnalysis> quadrantAnalyses,
    Map<SensorySystem, SystemAnalysis> systemAnalyses,
  ) {
    final concerns = <String>[];

    // Quadrantes com diferença definida
    for (final analysis in quadrantAnalyses.values) {
      if (analysis.performance == SensoryPerformance.definiteDifference) {
        concerns.add(
          '⚠️ ${analysis.quadrant.label}: Diferença definida identificada',
        );
      }
    }

    // Sistemas com diferença definida
    for (final analysis in systemAnalyses.values) {
      if (analysis.performance == SensoryPerformance.definiteDifference) {
        concerns.add(
          '⚠️ ${analysis.system.label}: Diferença definida no processamento',
        );
      }
    }

    // Adicionar diferenças prováveis se não houver definidas
    if (concerns.isEmpty) {
      for (final analysis in quadrantAnalyses.values) {
        if (analysis.performance == SensoryPerformance.probableDifference) {
          concerns.add(
            '⚡ ${analysis.quadrant.label}: Diferença provável identificada',
          );
        }
      }
    }

    if (concerns.isEmpty) {
      concerns.add('✅ Perfil sensorial dentro da faixa típica');
    }

    return concerns;
  }

  /// Gera implicações clínicas
  List<String> _generateClinicalImplications(
    Map<SensoryQuadrant, QuadrantAnalysis> quadrantAnalyses,
    Map<SensorySystem, SystemAnalysis> systemAnalyses,
  ) {
    final implications = <String>[];

    // Analisar combinações de quadrantes
    final lowReg = quadrantAnalyses[SensoryQuadrant.lowRegistration]!;
    final seeking = quadrantAnalyses[SensoryQuadrant.sensationSeeking]!;
    final avoiding = quadrantAnalyses[SensoryQuadrant.sensoryAvoidance]!;
    final sensitive = quadrantAnalyses[SensoryQuadrant.sensitiveSensory]!;

    // Padrões específicos
    if (lowReg.performance != SensoryPerformance.typical &&
        seeking.performance != SensoryPerformance.typical) {
      implications.add(
        'Padrão de alto limiar: Criança pode precisar de mais estímulo sensorial '
        'para alcançar estado de alerta adequado.',
      );
    }

    if (avoiding.performance != SensoryPerformance.typical &&
        sensitive.performance != SensoryPerformance.typical) {
      implications.add(
        'Padrão de baixo limiar: Criança pode ficar facilmente sobrecarregada '
        'e precisar de estratégias de regulação.',
      );
    }

    // Impacto funcional
    final tactileAnalysis = systemAnalyses[SensorySystem.tactile]!;
    final proprioceptiveAnalysis = systemAnalyses[SensorySystem.proprioceptive]!;
    
    if (tactileAnalysis.performance != SensoryPerformance.typical ||
        proprioceptiveAnalysis.performance != SensoryPerformance.typical) {
      implications.add(
        'Pode haver impacto em habilidades de motricidade fina e manipulação de objetos.',
      );
    }

    final vestibularAnalysis = systemAnalyses[SensorySystem.vestibular]!;
    if (vestibularAnalysis.performance != SensoryPerformance.typical) {
      implications.add(
        'Pode haver impacto em equilíbrio, coordenação motora grossa e atenção postural.',
      );
    }

    if (implications.isEmpty) {
      implications.add(
        'Perfil sensorial não sugere impactos funcionais significativos no momento.',
      );
    }

    return implications;
  }

  /// Determina o perfil sensorial geral
  SensoryProfile _determineOverallProfile(
    Map<SensoryQuadrant, QuadrantAnalysis> quadrantAnalyses,
    Map<SensorySystem, SystemAnalysis> systemAnalyses,
  ) {
    // Encontrar quadrante dominante
    SensoryQuadrant? dominantQuadrant;
    int maxScore = 0;
    
    for (final entry in quadrantAnalyses.entries) {
      if (entry.value.rawScore > maxScore &&
          entry.value.performance != SensoryPerformance.typical) {
        maxScore = entry.value.rawScore;
        dominantQuadrant = entry.key;
      }
    }

    // Encontrar sistemas afetados
    final affectedSystems = <SensorySystem>[];
    for (final entry in systemAnalyses.entries) {
      if (entry.value.performance != SensoryPerformance.typical) {
        affectedSystems.add(entry.key);
      }
    }

    // Gerar descrição do perfil
    String description;
    if (dominantQuadrant == null && affectedSystems.isEmpty) {
      description = 'Perfil sensorial típico - processamento sensorial dentro do esperado '
          'para a faixa etária. Boa capacidade de modulação sensorial.';
    } else {
      final quadrantDesc = dominantQuadrant != null
          ? 'Tendência predominante para ${dominantQuadrant.label.toLowerCase()}. '
          : '';
      final systemDesc = affectedSystems.isNotEmpty
          ? 'Sistemas mais afetados: ${affectedSystems.map((s) => s.label).join(", ")}.'
          : '';
      description = '$quadrantDesc$systemDesc';
    }

    // Calcular score de regulação (0-100)
    // Quanto mais típico, maior o score
    double regulationScore = 100;
    for (final analysis in quadrantAnalyses.values) {
      if (analysis.performance == SensoryPerformance.probableDifference) {
        regulationScore -= 10;
      } else if (analysis.performance == SensoryPerformance.definiteDifference) {
        regulationScore -= 20;
      }
    }
    regulationScore = regulationScore.clamp(0, 100);

    return SensoryProfile(
      dominantQuadrant: dominantQuadrant,
      affectedSystems: affectedSystems,
      profileDescription: description,
      regulationScore: regulationScore,
    );
  }

  /// Calcula o max score para um quadrante na avaliação
  int _getMaxScoreForQuadrant(SensoryAssessment assessment, SensoryQuadrant quadrant) {
    return assessment.allItems
        .where((item) => item.quadrant == quadrant)
        .length * 5; // Max 5 por item
  }

  /// Calcula o max score para um sistema na avaliação
  int _getMaxScoreForSystem(SensoryAssessment assessment, SensorySystem system) {
    return assessment.allItems
        .where((item) => item.system == system)
        .length * 5;
  }

  /// Compara duas avaliações sensoriais (ex: Casa vs Escola)
  Map<String, dynamic> compareContexts(
    SensoryAnalysisResult result1,
    SensoryAnalysisResult result2,
  ) {
    final comparison = <String, dynamic>{};
    
    // Comparar quadrantes
    final quadrantDiffs = <String, Map<String, dynamic>>{};
    for (final quadrant in SensoryQuadrant.values) {
      final score1 = result1.quadrantAnalyses[quadrant]!.rawScore;
      final score2 = result2.quadrantAnalyses[quadrant]!.rawScore;
      final diff = score2 - score1;
      
      quadrantDiffs[quadrant.label] = {
        '${result1.context.label}': score1,
        '${result2.context.label}': score2,
        'difference': diff,
        'interpretation': _interpretDifference(diff, quadrant),
      };
    }
    
    comparison['quadrantComparison'] = quadrantDiffs;

    // Identificar discrepâncias significativas
    final discrepancies = <String>[];
    for (final entry in quadrantDiffs.entries) {
      final diff = (entry.value['difference'] as int).abs();
      if (diff >= 10) {
        discrepancies.add(
          '${entry.key}: Diferença significativa de $diff pontos entre contextos',
        );
      }
    }
    
    comparison['significantDiscrepancies'] = discrepancies;
    comparison['clinicalNote'] = discrepancies.isEmpty
        ? 'Perfil sensorial consistente entre os contextos avaliados.'
        : 'Diferenças entre contextos sugerem que demandas ambientais afetam o processamento sensorial.';

    return comparison;
  }

  String _interpretDifference(int diff, SensoryQuadrant quadrant) {
    if (diff.abs() < 5) return 'Scores similares entre contextos';
    
    final direction = diff > 0 ? 'mais alto' : 'mais baixo';
    return 'Score $direction no segundo contexto - pode indicar diferenças '
        'nas demandas ou suportes ambientais para ${quadrant.label.toLowerCase()}';
  }
}

/// Gerador de Template de Questionário Sensorial
class SensoryQuestionnaireTemplate {
  /// Gera um questionário sensorial completo
  static SensoryAssessment createBlankAssessment({
    required String patientId,
    required String evaluatorName,
    required String informantName,
    required SensoryContext context,
    AssessmentType type = AssessmentType.sensoryProfile,
  }) {
    final now = DateTime.now();
    
    return SensoryAssessment(
      id: 'sensory_${now.millisecondsSinceEpoch}',
      patientId: patientId,
      assessmentDate: now,
      evaluatorName: evaluatorName,
      informantName: informantName,
      contextIndex: context.index,
      assessmentTypeIndex: type.index,
      sections: _generateSections(context),
      statusIndex: 0,
      createdAt: now,
    );
  }

  static List<SensorySection> _generateSections(SensoryContext context) {
    return [
      _generateAuditorySection(context),
      _generateVisualSection(context),
      _generateTactileSection(context),
      _generateVestibularSection(context),
      _generateProprioceptiveSection(context),
      _generateOralSection(context),
    ];
  }

  static SensorySection _generateAuditorySection(SensoryContext context) {
    final questions = [
      'Distrai-se ou tem dificuldade de funcionar com sons de fundo',
      'Fica ansioso ou angustiado com sons inesperados',
      'Tampa os ouvidos para se proteger de sons',
      'Parece não ouvir o que você diz',
      'Não responde quando chamado pelo nome',
      'Gosta de música alta ou televisão em volume alto',
      'Faz barulhos só pelo prazer de fazê-los',
      'Parece ouvir sons que outros não percebem',
    ];

    return _createSection(
      'auditory',
      'Processamento Auditivo',
      'Como a criança responde a sons e informações auditivas',
      questions,
      SensorySystem.auditory,
      context,
    );
  }

  static SensorySection _generateVisualSection(SensoryContext context) {
    final questions = [
      'Fica incomodado com luzes fortes',
      'Evita contato visual',
      'Prefere estar no escuro',
      'Olha intensamente para objetos ou pessoas',
      'Fica fascinado por luzes ou objetos brilhantes',
      'Tem dificuldade em encontrar objetos em fundos cheios',
      'Move-se ou age sem cuidado podendo esbarrar nas coisas',
      'Prefere ambientes com pouca estimulação visual',
    ];

    return _createSection(
      'visual',
      'Processamento Visual',
      'Como a criança responde a estímulos visuais',
      questions,
      SensorySystem.visual,
      context,
    );
  }

  static SensorySection _generateTactileSection(SensoryContext context) {
    final questions = [
      'Evita ficar sujo (tinta, cola, areia)',
      'Incomoda-se com certas texturas de roupas',
      'Não gosta de ter o cabelo cortado ou lavado',
      'Não tolera toques leves ou inesperados',
      'Toca pessoas e objetos excessivamente',
      'Não parece sentir quando o rosto ou mãos estão sujos',
      'Reage negativamente a texturas de alimentos',
      'Não percebe quando se machuca',
    ];

    return _createSection(
      'tactile',
      'Processamento Tátil',
      'Como a criança responde ao toque e texturas',
      questions,
      SensorySystem.tactile,
      context,
    );
  }

  static SensorySection _generateVestibularSection(SensoryContext context) {
    final questions = [
      'Fica enjoado em veículos',
      'Tem medo de altura ou de atividades com os pés fora do chão',
      'Evita brinquedos de playground que se movem',
      'Busca movimento intenso (balançar, girar)',
      'Adora atividades rápidas e intensas',
      'Parece ter equilíbrio pobre',
      'Cai com frequência',
      'Gira sem ficar tonto',
    ];

    return _createSection(
      'vestibular',
      'Processamento Vestibular',
      'Como a criança responde a movimento e equilíbrio',
      questions,
      SensorySystem.vestibular,
      context,
    );
  }

  static SensorySection _generateProprioceptiveSection(SensoryContext context) {
    final questions = [
      'Usa força excessiva em objetos ou pessoas',
      'Quebra brinquedos com frequência',
      'Gosta de ser apertado ou abraçado com força',
      'Bate os pés ao andar',
      'Mastiga objetos não alimentares',
      'Colide propositalmente com objetos',
      'Parece não ter consciência de onde seu corpo está',
      'Dificuldade em calibrar força ao escrever',
    ];

    return _createSection(
      'proprioceptive',
      'Processamento Proprioceptivo',
      'Como a criança percebe seu corpo no espaço',
      questions,
      SensorySystem.proprioceptive,
      context,
    );
  }

  static SensorySection _generateOralSection(SensoryContext context) {
    final questions = [
      'É seletivo com texturas de alimentos',
      'Recusa alimentos novos',
      'Prefere alimentos de sabor intenso',
      'Coloca objetos na boca',
      'Baba mais do que esperado para idade',
      'Mastiga roupas ou objetos',
      'Evita escovar os dentes',
      'Sensibilidade a temperaturas de alimentos',
    ];

    return _createSection(
      'oral',
      'Processamento Oral',
      'Como a criança responde a sensações orais',
      questions,
      SensorySystem.oral,
      context,
    );
  }

  static SensorySection _createSection(
    String id,
    String title,
    String description,
    List<String> questions,
    SensorySystem system,
    SensoryContext context,
  ) {
    final items = <SensoryQuestionItem>[];
    
    for (int i = 0; i < questions.length; i++) {
      // Alterna entre quadrantes para distribuição
      final quadrantIndex = i % 4;
      
      items.add(SensoryQuestionItem(
        id: '${id}_${i + 1}',
        itemNumber: i + 1,
        question: questions[i],
        metadata: SensoryItemMetadata(
          systemIndex: system.index,
          quadrantIndex: quadrantIndex,
          category: title,
        ),
        contextIndex: context.index,
      ));
    }

    return SensorySection(
      id: id,
      title: title,
      description: description,
      items: items,
    );
  }
}
