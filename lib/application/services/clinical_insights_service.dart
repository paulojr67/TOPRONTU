/// ClinicalInsightsService - Serviço de Insights Clínicos
/// Cruza dados de PEDI e Perfil Sensorial para gerar insights automáticos

import '../../domain/entities/pedi_assessment.dart';
import '../../domain/entities/sensory_assessment.dart';
import '../../domain/enums/assessment_enums.dart';
import 'pedi_scoring_service.dart';
import 'sensory_profile_analyzer.dart';

/// Tipo de insight clínico
enum InsightType {
  functional('Funcional', Icons.accessibility_new),
  sensory('Sensorial', Icons.sensors),
  behavioral('Comportamental', Icons.psychology),
  environmental('Ambiental', Icons.home),
  recommendation('Recomendação', Icons.lightbulb);

  final String label;
  final Icons icon;
  
  const InsightType(this.label, this.icon);
}

/// Ícones para usar (workaround para importação)
enum Icons {
  accessibility_new,
  sensors,
  psychology,
  home,
  lightbulb,
  warning,
  info,
  check_circle,
  error,
}

/// Nível de prioridade do insight
enum InsightPriority {
  high('Alta', 1),
  medium('Média', 2),
  low('Baixa', 3);

  final String label;
  final int value;
  
  const InsightPriority(this.label, this.value);
}

/// Insight clínico individual
class ClinicalInsight {
  final String id;
  final InsightType type;
  final InsightPriority priority;
  final String title;
  final String description;
  final String? rationale;
  final List<String> supportingData;
  final List<String> recommendations;
  final DateTime generatedAt;

  ClinicalInsight({
    required this.id,
    required this.type,
    required this.priority,
    required this.title,
    required this.description,
    this.rationale,
    required this.supportingData,
    required this.recommendations,
    required this.generatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.label,
    'priority': priority.label,
    'title': title,
    'description': description,
    'rationale': rationale,
    'supportingData': supportingData,
    'recommendations': recommendations,
    'generatedAt': generatedAt.toIso8601String(),
  };
}

/// Relatório completo de insights clínicos
class ClinicalInsightsReport {
  final String patientId;
  final String patientName;
  final DateTime reportDate;
  final List<ClinicalInsight> insights;
  final String executiveSummary;
  final List<String> priorityRecommendations;
  final Map<String, dynamic> crossAnalysisResults;

  ClinicalInsightsReport({
    required this.patientId,
    required this.patientName,
    required this.reportDate,
    required this.insights,
    required this.executiveSummary,
    required this.priorityRecommendations,
    required this.crossAnalysisResults,
  });

  /// Insights por prioridade
  List<ClinicalInsight> get highPriorityInsights =>
      insights.where((i) => i.priority == InsightPriority.high).toList();

  Map<String, dynamic> toJson() => {
    'patientId': patientId,
    'patientName': patientName,
    'reportDate': reportDate.toIso8601String(),
    'insights': insights.map((i) => i.toJson()).toList(),
    'executiveSummary': executiveSummary,
    'priorityRecommendations': priorityRecommendations,
    'crossAnalysisResults': crossAnalysisResults,
  };
}

/// Serviço de Insights Clínicos
class ClinicalInsightsService {
  final PediScoringService _pediService;
  final SensoryProfileAnalyzer _sensoryAnalyzer;

  ClinicalInsightsService({
    PediScoringService? pediService,
    SensoryProfileAnalyzer? sensoryAnalyzer,
  })  : _pediService = pediService ?? PediScoringService(),
        _sensoryAnalyzer = sensoryAnalyzer ?? SensoryProfileAnalyzer();

  /// Gera relatório completo de insights cruzando PEDI e Perfil Sensorial
  Future<ClinicalInsightsReport> generateReport({
    required String patientId,
    required String patientName,
    required PediAssessment pediAssessment,
    SensoryAssessment? sensoryAssessment,
    int? patientAgeInMonths,
  }) async {
    final insights = <ClinicalInsight>[];
    final crossAnalysis = <String, dynamic>{};

    // Calcular scores PEDI
    final pediResult = await _pediService.calculateScores(
      pediAssessment,
      patientAgeInMonths: patientAgeInMonths,
    );

    // Analisar perfil sensorial se disponível
    SensoryAnalysisResult? sensoryResult;
    if (sensoryAssessment != null) {
      sensoryResult = _sensoryAnalyzer.analyze(sensoryAssessment);
    }

    // Gerar insights funcionais (PEDI)
    insights.addAll(_generateFunctionalInsights(pediResult));

    // Gerar insights sensoriais
    if (sensoryResult != null) {
      insights.addAll(_generateSensoryInsights(sensoryResult));
    }

    // Cruzar dados se ambas avaliações disponíveis
    if (sensoryResult != null) {
      final crossInsights = _generateCrossAnalysisInsights(
        pediResult,
        sensoryResult,
      );
      insights.addAll(crossInsights);
      crossAnalysis['functionalSensoryCorrelation'] = 
          _calculateCorrelation(pediResult, sensoryResult);
    }

    // Gerar insights comportamentais
    insights.addAll(_generateBehavioralInsights(pediResult, sensoryResult));

    // Gerar insights ambientais
    insights.addAll(_generateEnvironmentalInsights(pediAssessment));

    // Ordenar por prioridade
    insights.sort((a, b) => a.priority.value.compareTo(b.priority.value));

    // Gerar resumo executivo
    final summary = _generateExecutiveSummary(pediResult, sensoryResult);

    // Extrair recomendações prioritárias
    final priorityRecs = _extractPriorityRecommendations(insights);

    return ClinicalInsightsReport(
      patientId: patientId,
      patientName: patientName,
      reportDate: DateTime.now(),
      insights: insights,
      executiveSummary: summary,
      priorityRecommendations: priorityRecs,
      crossAnalysisResults: crossAnalysis,
    );
  }

  /// Gera insights baseados nos resultados funcionais (PEDI)
  List<ClinicalInsight> _generateFunctionalInsights(
    PediAssessmentResult pediResult,
  ) {
    final insights = <ClinicalInsight>[];
    final now = DateTime.now();

    // Analisar cada domínio funcional
    for (final score in pediResult.functionalSkillsScores) {
      if (score.percentage < 0.5) {
        insights.add(ClinicalInsight(
          id: 'func_${score.domain.name}_low',
          type: InsightType.functional,
          priority: InsightPriority.high,
          title: 'Déficit significativo em ${score.domain.label}',
          description: 'A criança demonstra habilidades funcionais '
              'abaixo do esperado no domínio de ${score.domain.label.toLowerCase()}, '
              'com apenas ${(score.percentage * 100).toInt()}% das habilidades desenvolvidas.',
          supportingData: [
            'Score bruto: ${score.rawScore}/${score.maxPossibleScore}',
            'Nível funcional: ${score.functionalLevel}',
          ],
          recommendations: [
            'Priorizar intervenção intensiva em ${score.domain.label.toLowerCase()}',
            'Considerar avaliação complementar para identificar barreiras específicas',
            'Estabelecer metas de curto prazo com progressão gradual',
          ],
          generatedAt: now,
        ));
      } else if (score.percentage < 0.7) {
        insights.add(ClinicalInsight(
          id: 'func_${score.domain.name}_moderate',
          type: InsightType.functional,
          priority: InsightPriority.medium,
          title: 'Área de desenvolvimento em ${score.domain.label}',
          description: 'Há espaço para melhoria no domínio de '
              '${score.domain.label.toLowerCase()} (${(score.percentage * 100).toInt()}% das habilidades).',
          supportingData: [
            'Score: ${score.rawScore}/${score.maxPossibleScore}',
          ],
          recommendations: [
            'Incluir atividades direcionadas no plano terapêutico',
            'Treinar cuidadores para reforço em ambiente doméstico',
          ],
          generatedAt: now,
        ));
      }
    }

    // Analisar assistência do cuidador
    for (final score in pediResult.caregiverAssistanceScores) {
      if (score.averageAssistance < 2.5) {
        insights.add(ClinicalInsight(
          id: 'assist_${score.domain.name}_high',
          type: InsightType.functional,
          priority: InsightPriority.high,
          title: 'Alta dependência em ${score.domain.label}',
          description: 'A criança requer assistência moderada a máxima do cuidador '
              'para atividades de ${score.domain.label.toLowerCase()} '
              '(média: ${score.averageAssistance.toStringAsFixed(1)}/5).',
          rationale: 'O nível de assistência indica que o cuidador realiza '
              'mais da metade da tarefa pela criança.',
          supportingData: [
            'Nível predominante: ${score.predominantLevel.label}',
            '${score.independenceDescription}',
          ],
          recommendations: [
            'Implementar programa de redução gradual de assistência',
            'Treinar técnicas de fading (retirada gradual) com cuidadores',
            'Adaptar atividades para promover maior participação ativa',
          ],
          generatedAt: now,
        ));
      }
    }

    return insights;
  }

  /// Gera insights baseados no perfil sensorial
  List<ClinicalInsight> _generateSensoryInsights(
    SensoryAnalysisResult sensoryResult,
  ) {
    final insights = <ClinicalInsight>[];
    final now = DateTime.now();

    // Analisar quadrantes com diferença
    for (final entry in sensoryResult.quadrantAnalyses.entries) {
      final analysis = entry.value;
      
      if (analysis.performance == SensoryPerformance.definiteDifference) {
        insights.add(ClinicalInsight(
          id: 'sensory_quadrant_${entry.key.name}',
          type: InsightType.sensory,
          priority: InsightPriority.high,
          title: 'Diferença definida: ${entry.key.label}',
          description: analysis.interpretation,
          supportingData: [
            'Score: ${analysis.rawScore}',
            ...analysis.behavioralIndicators.take(3),
          ],
          recommendations: _getQuadrantRecommendations(entry.key),
          generatedAt: now,
        ));
      }
    }

    // Analisar sistemas sensoriais afetados
    for (final entry in sensoryResult.systemAnalyses.entries) {
      final analysis = entry.value;
      
      if (analysis.performance != SensoryPerformance.typical) {
        final priority = analysis.performance == SensoryPerformance.definiteDifference
            ? InsightPriority.high
            : InsightPriority.medium;

        insights.add(ClinicalInsight(
          id: 'sensory_system_${entry.key.name}',
          type: InsightType.sensory,
          priority: priority,
          title: 'Processamento ${entry.key.label}',
          description: analysis.interpretation,
          supportingData: [
            'Score: ${analysis.rawScore} (${(analysis.percentage * 100).toInt()}%)',
          ],
          recommendations: analysis.recommendations,
          generatedAt: now,
        ));
      }
    }

    return insights;
  }

  /// Gera insights de cruzamento de dados PEDI x Sensorial
  List<ClinicalInsight> _generateCrossAnalysisInsights(
    PediAssessmentResult pediResult,
    SensoryAnalysisResult sensoryResult,
  ) {
    final insights = <ClinicalInsight>[];
    final now = DateTime.now();

    // Verificar correlação Autocuidado x Processamento Tátil
    final selfCareScore = pediResult.functionalSkillsScores
        .where((s) => s.domain == PediDomain.selfCare)
        .firstOrNull;
    final tactileAnalysis = sensoryResult.systemAnalyses[SensorySystem.tactile];

    if (selfCareScore != null && 
        selfCareScore.percentage < 0.6 &&
        tactileAnalysis != null &&
        tactileAnalysis.performance != SensoryPerformance.typical) {
      insights.add(ClinicalInsight(
        id: 'cross_selfcare_tactile',
        type: InsightType.behavioral,
        priority: InsightPriority.high,
        title: 'Correlação Autocuidado-Tátil identificada',
        description: 'As dificuldades em autocuidado podem estar relacionadas '
            'ao processamento tátil atípico. A criança pode evitar ou ter '
            'dificuldade com atividades que envolvem diferentes texturas '
            '(alimentação, vestimenta, higiene).',
        rationale: 'Estudos mostram forte correlação entre processamento tátil '
            'e desempenho em atividades de autocuidado.',
        supportingData: [
          'Autocuidado: ${(selfCareScore.percentage * 100).toInt()}%',
          'Processamento Tátil: ${tactileAnalysis.performance.label}',
        ],
        recommendations: [
          'Adaptar texturas de roupas e utensílios às preferências da criança',
          'Introduzir gradualmente novas texturas com dessensibilização',
          'Usar atividades de pressão profunda antes de tarefas de autocuidado',
          'Considerar dieta sensorial tátil integrada à rotina',
        ],
        generatedAt: now,
      ));
    }

    // Verificar correlação Mobilidade x Vestibular/Proprioceptivo
    final mobilityScore = pediResult.functionalSkillsScores
        .where((s) => s.domain == PediDomain.mobility)
        .firstOrNull;
    final vestibularAnalysis = sensoryResult.systemAnalyses[SensorySystem.vestibular];
    final proprioAnalysis = sensoryResult.systemAnalyses[SensorySystem.proprioceptive];

    if (mobilityScore != null && 
        mobilityScore.percentage < 0.7 &&
        (vestibularAnalysis?.performance != SensoryPerformance.typical ||
         proprioAnalysis?.performance != SensoryPerformance.typical)) {
      insights.add(ClinicalInsight(
        id: 'cross_mobility_vestibular',
        type: InsightType.behavioral,
        priority: InsightPriority.high,
        title: 'Correlação Mobilidade-Vestibular/Proprioceptivo',
        description: 'As limitações de mobilidade podem ter componente sensorial '
            'significativo. Dificuldades vestibulares e/ou proprioceptivas '
            'afetam equilíbrio, coordenação e planejamento motor.',
        supportingData: [
          'Mobilidade: ${(mobilityScore.percentage * 100).toInt()}%',
          if (vestibularAnalysis != null)
            'Vestibular: ${vestibularAnalysis.performance.label}',
          if (proprioAnalysis != null)
            'Proprioceptivo: ${proprioAnalysis.performance.label}',
        ],
        recommendations: [
          'Integrar atividades vestibulares antes de tarefas de mobilidade',
          'Oferecer mais input proprioceptivo para consciência corporal',
          'Usar equipamentos adaptativos que forneçam feedback sensorial',
          'Trabalhar equilíbrio em superfícies variadas progressivamente',
        ],
        generatedAt: now,
      ));
    }

    // Verificar correlação Função Social x Auditivo/Visual
    final socialScore = pediResult.functionalSkillsScores
        .where((s) => s.domain == PediDomain.socialFunction)
        .firstOrNull;
    final auditoryAnalysis = sensoryResult.systemAnalyses[SensorySystem.auditory];
    final visualAnalysis = sensoryResult.systemAnalyses[SensorySystem.visual];

    if (socialScore != null &&
        socialScore.percentage < 0.6 &&
        (auditoryAnalysis?.performance != SensoryPerformance.typical ||
         visualAnalysis?.performance != SensoryPerformance.typical)) {
      insights.add(ClinicalInsight(
        id: 'cross_social_auditory_visual',
        type: InsightType.behavioral,
        priority: InsightPriority.medium,
        title: 'Impacto Sensorial na Função Social',
        description: 'Dificuldades no processamento auditivo e/ou visual podem '
            'estar afetando a participação social. A criança pode ter '
            'dificuldade em ambientes com muitos estímulos ou em '
            'compreender pistas sociais.',
        supportingData: [
          'Função Social: ${(socialScore.percentage * 100).toInt()}%',
          if (auditoryAnalysis != null)
            'Auditivo: ${auditoryAnalysis.performance.label}',
          if (visualAnalysis != null)
            'Visual: ${visualAnalysis.performance.label}',
        ],
        recommendations: [
          'Preparar a criança antes de ambientes sociais estimulantes',
          'Oferecer pausas sensoriais durante atividades de grupo',
          'Usar pistas visuais claras para comunicação',
          'Considerar ambientes com menor poluição sensorial inicialmente',
        ],
        generatedAt: now,
      ));
    }

    // Verificar padrão de alto limiar geral
    final lowReg = sensoryResult.quadrantAnalyses[SensoryQuadrant.lowRegistration];
    final seeking = sensoryResult.quadrantAnalyses[SensoryQuadrant.sensationSeeking];
    
    if (lowReg != null && 
        seeking != null &&
        lowReg.performance != SensoryPerformance.typical &&
        seeking.performance != SensoryPerformance.typical) {
      
      final avgFunctional = pediResult.overallFunctionalPercentage;
      if (avgFunctional < 0.7) {
        insights.add(ClinicalInsight(
          id: 'cross_high_threshold_pattern',
          type: InsightType.behavioral,
          priority: InsightPriority.high,
          title: 'Padrão de Alto Limiar Sensorial',
          description: 'A criança apresenta padrão de alto limiar sensorial '
              '(Registro Baixo e Procura Sensorial elevados), o que pode '
              'explicar dificuldades em manter atenção e engajamento nas '
              'atividades funcionais.',
          rationale: 'Crianças com alto limiar precisam de mais input sensorial '
              'para alcançar estado de alerta adequado para aprendizagem.',
          supportingData: [
            'Registro Baixo: ${lowReg.rawScore}',
            'Procura Sensorial: ${seeking.rawScore}',
            'Funcionalidade geral: ${(avgFunctional * 100).toInt()}%',
          ],
          recommendations: [
            'Implementar dieta sensorial rica em input proprioceptivo e vestibular',
            'Usar atividades alertadoras antes de tarefas que exigem atenção',
            'Permitir movimento durante atividades de mesa',
            'Oferecer materiais com feedback sensorial intenso',
            'Estruturar pausas ativas ao longo do dia',
          ],
          generatedAt: now,
        ));
      }
    }

    return insights;
  }

  /// Gera insights comportamentais
  List<ClinicalInsight> _generateBehavioralInsights(
    PediAssessmentResult pediResult,
    SensoryAnalysisResult? sensoryResult,
  ) {
    final insights = <ClinicalInsight>[];
    final now = DateTime.now();

    // Verificar discrepância entre habilidade e independência
    for (int i = 0; i < pediResult.functionalSkillsScores.length; i++) {
      final functional = pediResult.functionalSkillsScores[i];
      final assistance = pediResult.caregiverAssistanceScores[i];
      
      // Alta habilidade mas baixa independência = possível fator comportamental
      if (functional.percentage > 0.7 && assistance.averageAssistance < 3.0) {
        insights.add(ClinicalInsight(
          id: 'behavior_skill_independence_gap_${functional.domain.name}',
          type: InsightType.behavioral,
          priority: InsightPriority.medium,
          title: 'Discrepância Habilidade-Independência em ${functional.domain.label}',
          description: 'A criança demonstra capacidade funcional adequada '
              '(${(functional.percentage * 100).toInt()}%), porém mantém '
              'dependência do cuidador (média ${assistance.averageAssistance.toStringAsFixed(1)}/5). '
              'Isso pode indicar fatores comportamentais, motivacionais ou '
              'ambientais afetando a independência.',
          supportingData: [
            'Habilidades: ${(functional.percentage * 100).toInt()}%',
            'Assistência média: ${assistance.averageAssistance.toStringAsFixed(1)}/5',
          ],
          recommendations: [
            'Investigar fatores motivacionais e de autoconfiança',
            'Avaliar dinâmica familiar e expectativas dos cuidadores',
            'Implementar programa de reforço para comportamento independente',
            'Estabelecer rotinas que promovam autonomia',
          ],
          generatedAt: now,
        ));
      }
    }

    return insights;
  }

  /// Gera insights ambientais baseados nas modificações
  List<ClinicalInsight> _generateEnvironmentalInsights(
    PediAssessment assessment,
  ) {
    final insights = <ClinicalInsight>[];
    final now = DateTime.now();

    final extensiveMods = assessment.environmentModifications
        .where((m) => m.modification == EnvironmentModification.extensive ||
                      m.modification == EnvironmentModification.rehabilitation)
        .toList();

    if (extensiveMods.isNotEmpty) {
      final domains = extensiveMods.map((m) => m.domain.label).join(', ');
      
      insights.add(ClinicalInsight(
        id: 'env_extensive_modifications',
        type: InsightType.environmental,
        priority: InsightPriority.medium,
        title: 'Modificações Ambientais Extensivas Necessárias',
        description: 'Foram identificadas necessidades de modificações '
            'ambientais extensivas ou de reabilitação nos domínios: $domains.',
        supportingData: extensiveMods.map((m) => 
          '${m.domain.label}: ${m.modification.label}'
        ).toList(),
        recommendations: [
          'Realizar avaliação ambiental detalhada do domicílio',
          'Considerar encaminhamento para serviço de tecnologia assistiva',
          'Avaliar necessidade de equipamentos adaptativos específicos',
          'Orientar família sobre adaptações de baixo custo',
        ],
        generatedAt: now,
      ));
    }

    return insights;
  }

  /// Calcula correlação entre resultados funcionais e sensoriais
  Map<String, dynamic> _calculateCorrelation(
    PediAssessmentResult pediResult,
    SensoryAnalysisResult sensoryResult,
  ) {
    // Implementação simplificada de correlação
    final correlations = <String, double>{};
    
    // Correlacionar domínios funcionais com sistemas sensoriais relevantes
    final selfCare = pediResult.functionalSkillsScores
        .where((s) => s.domain == PediDomain.selfCare)
        .firstOrNull;
    final tactile = sensoryResult.systemAnalyses[SensorySystem.tactile];
    
    if (selfCare != null && tactile != null) {
      // Correlação inversa (maior score sensorial = mais dificuldade)
      correlations['selfCare_tactile'] = _simpleCorrelation(
        selfCare.percentage,
        1 - tactile.percentage,
      );
    }

    return {
      'correlations': correlations,
      'interpretation': _interpretCorrelations(correlations),
    };
  }

  double _simpleCorrelation(double a, double b) {
    // Correlação simplificada (diferença normalizada)
    return 1 - (a - b).abs();
  }

  String _interpretCorrelations(Map<String, double> correlations) {
    if (correlations.isEmpty) return 'Dados insuficientes para correlação';
    
    final avgCorrelation = correlations.values.reduce((a, b) => a + b) / 
        correlations.length;
    
    if (avgCorrelation > 0.7) {
      return 'Forte correlação entre aspectos funcionais e sensoriais identificada';
    } else if (avgCorrelation > 0.5) {
      return 'Correlação moderada entre aspectos funcionais e sensoriais';
    } else {
      return 'Correlação fraca - fatores independentes podem estar envolvidos';
    }
  }

  /// Gera resumo executivo
  String _generateExecutiveSummary(
    PediAssessmentResult pediResult,
    SensoryAnalysisResult? sensoryResult,
  ) {
    final buffer = StringBuffer();
    
    // Funcionalidade geral
    final funcLevel = pediResult.overallFunctionalPercentage;
    buffer.write('A criança apresenta nível funcional ');
    if (funcLevel >= 0.8) {
      buffer.write('adequado para a idade');
    } else if (funcLevel >= 0.6) {
      buffer.write('com algumas áreas de desenvolvimento');
    } else if (funcLevel >= 0.4) {
      buffer.write('com limitações moderadas');
    } else {
      buffer.write('com limitações significativas');
    }
    buffer.write(' (${(funcLevel * 100).toInt()}% das habilidades avaliadas). ');

    // Independência
    final indLevel = pediResult.overallIndependenceScore;
    buffer.write('O nível de independência é ');
    if (indLevel >= 4.0) {
      buffer.write('alto');
    } else if (indLevel >= 3.0) {
      buffer.write('moderado');
    } else {
      buffer.write('baixo, requerendo assistência frequente do cuidador');
    }
    buffer.write('. ');

    // Sensorial se disponível
    if (sensoryResult != null) {
      final affected = sensoryResult.overallProfile.affectedSystems;
      if (affected.isNotEmpty) {
        buffer.write('Foram identificadas diferenças no processamento sensorial, ');
        buffer.write('especialmente nos sistemas: ');
        buffer.write(affected.map((s) => s.label.toLowerCase()).join(', '));
        buffer.write('. ');
      } else {
        buffer.write('O perfil sensorial está dentro da faixa típica. ');
      }
    }

    return buffer.toString();
  }

  /// Extrai recomendações prioritárias
  List<String> _extractPriorityRecommendations(List<ClinicalInsight> insights) {
    final recommendations = <String>[];
    
    // Pegar primeira recomendação de cada insight de alta prioridade
    for (final insight in insights.where((i) => i.priority == InsightPriority.high)) {
      if (insight.recommendations.isNotEmpty) {
        recommendations.add(insight.recommendations.first);
      }
    }
    
    // Limitar a 5 recomendações prioritárias
    return recommendations.take(5).toList();
  }

  /// Obtém recomendações específicas por quadrante
  List<String> _getQuadrantRecommendations(SensoryQuadrant quadrant) {
    switch (quadrant) {
      case SensoryQuadrant.lowRegistration:
        return [
          'Aumentar intensidade dos estímulos sensoriais',
          'Usar chamadas verbais e visuais mais enfáticas',
          'Incorporar movimento nas atividades de atenção',
          'Criar rotina com atividades alertadoras regulares',
        ];
      case SensoryQuadrant.sensationSeeking:
        return [
          'Oferecer oportunidades estruturadas de busca sensorial',
          'Canalizar busca para atividades funcionais',
          'Usar materiais com alto feedback sensorial',
          'Programar pausas de movimento ao longo do dia',
        ];
      case SensoryQuadrant.sensoryAvoidance:
        return [
          'Introduzir estímulos gradualmente e previsivamente',
          'Respeitar limites sensoriais da criança',
          'Criar espaços de escape sensorial',
          'Usar dessensibilização sistemática',
        ];
      case SensoryQuadrant.sensitiveSensory:
        return [
          'Modificar ambiente para reduzir estímulos excessivos',
          'Preparar criança para mudanças sensoriais',
          'Oferecer ferramentas de autorregulação',
          'Treinar estratégias de enfrentamento',
        ];
    }
  }
}
