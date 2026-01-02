/// PediScoringService - Serviço de Pontuação PEDI
/// Camada de Aplicação para cálculo de scores PEDI

import '../../domain/entities/pedi_assessment.dart';
import '../../domain/enums/assessment_enums.dart';

/// Resultado da pontuação PEDI
class PediScore {
  final PediDomain domain;
  final int rawScore;
  final int maxPossibleScore;
  final double percentage;
  final double? normativeScore; // Score normalizado (futura implementação)
  final int? percentileRank; // Percentil (futura implementação)

  PediScore({
    required this.domain,
    required this.rawScore,
    required this.maxPossibleScore,
    required this.percentage,
    this.normativeScore,
    this.percentileRank,
  });

  /// Classifica o nível de funcionalidade
  String get functionalLevel {
    if (percentage >= 0.8) return 'Funcionalidade Alta';
    if (percentage >= 0.6) return 'Funcionalidade Moderada';
    if (percentage >= 0.4) return 'Funcionalidade Limitada';
    return 'Funcionalidade Baixa';
  }

  Map<String, dynamic> toJson() => {
    'domain': domain.label,
    'rawScore': rawScore,
    'maxPossibleScore': maxPossibleScore,
    'percentage': percentage,
    'normativeScore': normativeScore,
    'percentileRank': percentileRank,
    'functionalLevel': functionalLevel,
  };
}

/// Resultado da assistência do cuidador
class CaregiverAssistanceScore {
  final PediDomain domain;
  final int rawScore;
  final int maxPossibleScore;
  final double averageAssistance;
  final AssistanceLevel predominantLevel;

  CaregiverAssistanceScore({
    required this.domain,
    required this.rawScore,
    required this.maxPossibleScore,
    required this.averageAssistance,
    required this.predominantLevel,
  });

  /// Descrição do nível de independência
  String get independenceDescription {
    if (averageAssistance >= 4.5) return 'Muito Independente';
    if (averageAssistance >= 3.5) return 'Moderadamente Independente';
    if (averageAssistance >= 2.5) return 'Necessita Supervisão';
    if (averageAssistance >= 1.5) return 'Necessita Assistência Moderada';
    return 'Necessita Assistência Máxima';
  }

  Map<String, dynamic> toJson() => {
    'domain': domain.label,
    'rawScore': rawScore,
    'maxPossibleScore': maxPossibleScore,
    'averageAssistance': averageAssistance,
    'predominantLevel': predominantLevel.label,
    'independenceDescription': independenceDescription,
  };
}

/// Resultado completo da avaliação PEDI
class PediAssessmentResult {
  final String assessmentId;
  final String patientId;
  final DateTime assessmentDate;
  final List<PediScore> functionalSkillsScores;
  final List<CaregiverAssistanceScore> caregiverAssistanceScores;
  final Map<PediDomain, EnvironmentModification> environmentModifications;
  final double overallFunctionalPercentage;
  final double overallIndependenceScore;
  final List<String> clinicalRecommendations;

  PediAssessmentResult({
    required this.assessmentId,
    required this.patientId,
    required this.assessmentDate,
    required this.functionalSkillsScores,
    required this.caregiverAssistanceScores,
    required this.environmentModifications,
    required this.overallFunctionalPercentage,
    required this.overallIndependenceScore,
    required this.clinicalRecommendations,
  });

  Map<String, dynamic> toJson() => {
    'assessmentId': assessmentId,
    'patientId': patientId,
    'assessmentDate': assessmentDate.toIso8601String(),
    'functionalSkillsScores': functionalSkillsScores.map((s) => s.toJson()).toList(),
    'caregiverAssistanceScores': caregiverAssistanceScores.map((s) => s.toJson()).toList(),
    'environmentModifications': environmentModifications.map(
      (k, v) => MapEntry(k.label, v.label),
    ),
    'overallFunctionalPercentage': overallFunctionalPercentage,
    'overallIndependenceScore': overallIndependenceScore,
    'clinicalRecommendations': clinicalRecommendations,
  };
}

/// Interface para repositório de dados normativos (futura implementação)
abstract class INormativeDataRepository {
  Future<double?> getNormativeScore(PediDomain domain, int rawScore, int ageInMonths);
  Future<int?> getPercentileRank(PediDomain domain, int rawScore, int ageInMonths);
}

/// Serviço de Pontuação PEDI
class PediScoringService {
  final INormativeDataRepository? normativeRepository;

  PediScoringService({this.normativeRepository});

  /// Calcula os scores completos da avaliação PEDI
  Future<PediAssessmentResult> calculateScores(
    PediAssessment assessment, {
    int? patientAgeInMonths,
  }) async {
    // Calcular scores das habilidades funcionais (Parte 1)
    final functionalScores = <PediScore>[];
    for (final domain in assessment.functionalSkills) {
      final score = await _calculateFunctionalSkillScore(
        domain,
        patientAgeInMonths,
      );
      functionalScores.add(score);
    }

    // Calcular scores da assistência do cuidador (Parte 2)
    final assistanceScores = <CaregiverAssistanceScore>[];
    for (final domain in assessment.caregiverAssistance) {
      final score = _calculateCaregiverAssistanceScore(domain);
      assistanceScores.add(score);
    }

    // Processar modificações do ambiente (Parte 3)
    final modifications = <PediDomain, EnvironmentModification>{};
    for (final mod in assessment.environmentModifications) {
      modifications[mod.domain] = mod.modification;
    }

    // Calcular médias gerais
    final overallFunctional = functionalScores.isEmpty
        ? 0.0
        : functionalScores.map((s) => s.percentage).reduce((a, b) => a + b) /
            functionalScores.length;

    final overallIndependence = assistanceScores.isEmpty
        ? 0.0
        : assistanceScores.map((s) => s.averageAssistance).reduce((a, b) => a + b) /
            assistanceScores.length;

    // Gerar recomendações clínicas
    final recommendations = _generateClinicalRecommendations(
      functionalScores,
      assistanceScores,
      modifications,
    );

    return PediAssessmentResult(
      assessmentId: assessment.id,
      patientId: assessment.patientId,
      assessmentDate: assessment.assessmentDate,
      functionalSkillsScores: functionalScores,
      caregiverAssistanceScores: assistanceScores,
      environmentModifications: modifications,
      overallFunctionalPercentage: overallFunctional,
      overallIndependenceScore: overallIndependence,
      clinicalRecommendations: recommendations,
    );
  }

  /// Calcula o score de habilidades funcionais para um domínio
  Future<PediScore> _calculateFunctionalSkillScore(
    FunctionalSkillsDomain domain,
    int? ageInMonths,
  ) async {
    final rawScore = domain.calculateRawScore();
    final maxScore = domain.totalItems;
    final percentage = maxScore > 0 ? rawScore / maxScore : 0.0;

    double? normativeScore;
    int? percentile;

    // Buscar dados normativos se disponível
    if (normativeRepository != null && ageInMonths != null) {
      normativeScore = await normativeRepository!.getNormativeScore(
        domain.domain,
        rawScore,
        ageInMonths,
      );
      percentile = await normativeRepository!.getPercentileRank(
        domain.domain,
        rawScore,
        ageInMonths,
      );
    }

    return PediScore(
      domain: domain.domain,
      rawScore: rawScore,
      maxPossibleScore: maxScore,
      percentage: percentage,
      normativeScore: normativeScore,
      percentileRank: percentile,
    );
  }

  /// Calcula o score de assistência do cuidador para um domínio
  CaregiverAssistanceScore _calculateCaregiverAssistanceScore(
    CaregiverAssistanceDomain domain,
  ) {
    final rawScore = domain.calculateRawScore();
    final maxScore = domain.maxPossibleScore;
    final avgAssistance = domain.averageAssistance;

    // Determinar o nível predominante
    final levels = <int, int>{};
    for (final item in domain.items) {
      if (item.assistanceLevel != null) {
        levels[item.assistanceLevel!] = (levels[item.assistanceLevel!] ?? 0) + 1;
      }
    }

    int predominantLevelValue = 0;
    int maxCount = 0;
    for (final entry in levels.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        predominantLevelValue = entry.key;
      }
    }

    return CaregiverAssistanceScore(
      domain: domain.domain,
      rawScore: rawScore,
      maxPossibleScore: maxScore,
      averageAssistance: avgAssistance,
      predominantLevel: AssistanceLevel.fromValue(predominantLevelValue),
    );
  }

  /// Gera recomendações clínicas baseadas nos scores
  List<String> _generateClinicalRecommendations(
    List<PediScore> functionalScores,
    List<CaregiverAssistanceScore> assistanceScores,
    Map<PediDomain, EnvironmentModification> modifications,
  ) {
    final recommendations = <String>[];

    // Analisar habilidades funcionais
    for (final score in functionalScores) {
      if (score.percentage < 0.5) {
        recommendations.add(
          '${score.domain.label}: Necessita intervenção intensiva em habilidades funcionais.',
        );
      } else if (score.percentage < 0.7) {
        recommendations.add(
          '${score.domain.label}: Recomenda-se programa de treino de habilidades específicas.',
        );
      }
    }

    // Analisar assistência do cuidador
    for (final score in assistanceScores) {
      if (score.averageAssistance < 2.5) {
        recommendations.add(
          '${score.domain.label}: Alta dependência - considerar treino de cuidadores.',
        );
      } else if (score.averageAssistance < 3.5) {
        recommendations.add(
          '${score.domain.label}: Trabalhar estratégias para aumentar independência.',
        );
      }
    }

    // Analisar modificações do ambiente
    for (final entry in modifications.entries) {
      if (entry.value == EnvironmentModification.extensive ||
          entry.value == EnvironmentModification.rehabilitation) {
        recommendations.add(
          '${entry.key.label}: Revisar adaptações ambientais e equipamentos.',
        );
      }
    }

    if (recommendations.isEmpty) {
      recommendations.add(
        'Manter programa atual de intervenção com monitoramento regular.',
      );
    }

    return recommendations;
  }

  /// Compara duas avaliações PEDI para análise de evolução
  Map<String, dynamic> compareAssessments(
    PediAssessmentResult baseline,
    PediAssessmentResult followUp,
  ) {
    final comparison = <String, dynamic>{};
    final changes = <String, Map<String, dynamic>>{};

    // Comparar habilidades funcionais
    for (int i = 0; i < baseline.functionalSkillsScores.length; i++) {
      final base = baseline.functionalSkillsScores[i];
      final follow = followUp.functionalSkillsScores[i];
      
      final diff = follow.rawScore - base.rawScore;
      final percentDiff = follow.percentage - base.percentage;
      
      changes[base.domain.label] = {
        'baselineScore': base.rawScore,
        'followUpScore': follow.rawScore,
        'difference': diff,
        'percentageChange': percentDiff,
        'trend': diff > 0 ? 'Melhora' : (diff < 0 ? 'Declínio' : 'Estável'),
      };
    }

    comparison['functionalSkillsChanges'] = changes;
    comparison['overallFunctionalChange'] = 
        followUp.overallFunctionalPercentage - baseline.overallFunctionalPercentage;
    comparison['overallIndependenceChange'] = 
        followUp.overallIndependenceScore - baseline.overallIndependenceScore;

    return comparison;
  }
}

/// Gerador de Itens PEDI (Template de Itens)
class PediItemsTemplate {
  /// Gera itens do domínio Autocuidado (73 itens)
  static List<FunctionalSkillItem> generateSelfCareItems() {
    final items = <FunctionalSkillItem>[];
    final descriptions = [
      // Textura de Alimentos (1-4)
      'Come alimentos amassados/em purê',
      'Come alimentos moídos/picados',
      'Come alimentos de mesa',
      'Come todos os tipos de alimentos',
      // Uso de Utensílios (5-9)
      'Come com os dedos',
      'Usa colher',
      'Usa garfo',
      'Usa faca para espalhar',
      'Usa faca para cortar',
      // Recipientes (10-13)
      'Bebe em copo com tampa',
      'Bebe em copo aberto',
      'Abre recipientes',
      'Serve líquidos',
      // Higiene Oral (14-17)
      'Abre a boca para escovação',
      'Segura a escova',
      'Escova os dentes',
      'Escova os dentes completamente',
      // Cuidados com Cabelo (18-20)
      'Tolera pentear/escovar',
      'Escova/penteia o cabelo',
      'Arruma o cabelo sozinho',
      // Cuidados com Nariz (21-22)
      'Assoa o nariz',
      'Cuida do nariz independente',
      // Lavagem das Mãos (23-24)
      'Esfrega as mãos',
      'Lava e seca as mãos',
      // Lavagem do Corpo/Face (25-28)
      'Tenta lavar o corpo',
      'Lava o corpo',
      'Lava o corpo completamente',
      'Enxuga-se com toalha',
      // Vestimenta - Camisas (29-35)
      'Ajuda a vestir camisas',
      'Tira camisas sem botões',
      'Veste camisas sem botões',
      'Abotoa/desabotoa',
      'Usa zíper',
      'Veste camisas com fechos',
      'Veste-se independente (parte superior)',
      // Vestimenta - Calças (36-41)
      'Ajuda a vestir calças',
      'Tira calças',
      'Veste calças',
      'Usa fechos de calças',
      'Veste calças completamente',
      'Veste-se independente (parte inferior)',
      // Calçados/Meias (42-47)
      'Tira meias',
      'Veste meias',
      'Tira sapatos',
      'Calça sapatos',
      'Amarra sapatos',
      'Cuida de calçados independente',
      // Banheiro (48-54)
      'Indica necessidade',
      'Vai ao banheiro',
      'Usa o vaso',
      'Limpa-se',
      'Usa o banheiro independente',
      'Cuida de necessidades noturnas',
      'Programa intestinal',
      // Controle Vesical (55-60)
      'Continência diurna ocasional',
      'Continência diurna',
      'Continência noturna',
      'Programa vesical',
      'Cateterismo',
      'Controle vesical completo',
      // Banho (61-65)
      'Tolera o banho',
      'Participa do banho',
      'Toma banho com ajuda',
      'Toma banho supervisionado',
      'Toma banho independente',
      // Tarefas de Cuidado (66-73)
      'Prepara lanches simples',
      'Prepara refeições simples',
      'Cozinha',
      'Arruma a mesa',
      'Limpa o quarto',
      'Faz tarefas domésticas',
      'Cuida de pertences',
      'Gerencia cuidados pessoais',
    ];

    for (int i = 0; i < descriptions.length && i < 73; i++) {
      items.add(FunctionalSkillItem(
        id: 'sc_${i + 1}',
        description: descriptions[i],
        domainIndex: 0,
        itemNumber: i + 1,
      ));
    }

    return items;
  }

  /// Gera itens do domínio Mobilidade (59 itens)
  static List<FunctionalSkillItem> generateMobilityItems() {
    final items = <FunctionalSkillItem>[];
    final descriptions = [
      // Transferências (1-15)
      'Transferência cama/cadeira com ajuda total',
      'Transferência cama/cadeira com ajuda',
      'Transferência independente cama/cadeira',
      'Transferência cadeira/vaso',
      'Transferência carro',
      'Transferência banheira',
      'Transferência chuveiro',
      'Transferência chão',
      'Transferência cadeira de rodas',
      'Entra/sai da piscina',
      'Move-se na cama',
      'Senta-se na cama',
      'Muda de posição',
      'Levanta do chão',
      'Transferências independentes',
      // Locomoção Interna (16-28)
      'Rola',
      'Arrasta-se',
      'Engatinha',
      'Anda com apoio',
      'Anda independente',
      'Anda dentro de casa',
      'Anda em superfícies irregulares',
      'Sobe escadas',
      'Desce escadas',
      'Sobe/desce escadas alternando',
      'Corre',
      'Pula',
      'Locomoção interna independente',
      // Locomoção Externa (29-42)
      'Move-se na calçada',
      'Atravessa ruas',
      'Move-se em terrenos irregulares',
      'Move-se em rampas',
      'Move-se em ladeiras',
      'Anda distâncias curtas',
      'Anda distâncias longas',
      'Usa transporte público',
      'Move-se em multidões',
      'Move-se em lojas',
      'Move-se no shopping',
      'Move-se em parques',
      'Move-se na comunidade',
      'Locomoção externa independente',
      // Cadeira de Rodas (43-50)
      'Manobra cadeira manual',
      'Manobra cadeira motorizada',
      'Move-se curtas distâncias',
      'Move-se longas distâncias',
      'Manobra em espaços apertados',
      'Sobe rampas',
      'Desce rampas',
      'Uso independente de cadeira',
      // Velocidade/Resistência (51-59)
      'Caminha devagar',
      'Caminha velocidade normal',
      'Caminha rápido',
      'Corre curtas distâncias',
      'Corre longas distâncias',
      'Mantém ritmo',
      'Resistência em atividades',
      'Participa de esportes',
      'Mobilidade funcional completa',
    ];

    for (int i = 0; i < descriptions.length && i < 59; i++) {
      items.add(FunctionalSkillItem(
        id: 'mob_${i + 1}',
        description: descriptions[i],
        domainIndex: 1,
        itemNumber: i + 1,
      ));
    }

    return items;
  }

  /// Gera itens do domínio Função Social (65 itens)
  static List<FunctionalSkillItem> generateSocialFunctionItems() {
    final items = <FunctionalSkillItem>[];
    final descriptions = [
      // Compreensão (1-15)
      'Orienta-se para sons',
      'Responde ao nome',
      'Entende gestos simples',
      'Entende instruções simples',
      'Entende instruções complexas',
      'Compreende conceitos',
      'Segue histórias',
      'Compreende regras',
      'Compreende sequências',
      'Compreende tempo',
      'Compreende dinheiro',
      'Compreende símbolos',
      'Lê palavras',
      'Lê frases',
      'Compreensão completa',
      // Expressão (16-30)
      'Usa sons',
      'Usa gestos',
      'Usa palavras isoladas',
      'Usa frases curtas',
      'Usa frases complexas',
      'Expressa necessidades',
      'Conta experiências',
      'Faz perguntas',
      'Mantém conversa',
      'Expressa ideias',
      'Usa telefone',
      'Escreve palavras',
      'Escreve frases',
      'Escreve textos',
      'Expressão completa',
      // Resolução de Problemas (31-40)
      'Identifica problemas',
      'Busca ajuda',
      'Tenta soluções',
      'Resolve problemas simples',
      'Resolve problemas complexos',
      'Planeja ações',
      'Avalia resultados',
      'Ajusta estratégias',
      'Toma decisões',
      'Resolução independente',
      // Interação Social (41-55)
      'Olha para pessoas',
      'Sorri',
      'Brinca sozinho',
      'Brinca ao lado',
      'Brinca junto',
      'Compartilha',
      'Espera a vez',
      'Segue regras sociais',
      'Faz amizades',
      'Mantém amizades',
      'Resolve conflitos',
      'Ajuda outros',
      'Participa de grupos',
      'Coopera em atividades',
      'Interação social completa',
      // Jogo/Lazer (56-65)
      'Brinca com brinquedos',
      'Brinca de faz-de-conta',
      'Joga jogos simples',
      'Joga jogos complexos',
      'Participa de esportes',
      'Hobbies/passatempos',
      'Assiste TV/filmes',
      'Usa computador/tablet',
      'Participa de eventos',
      'Lazer independente',
    ];

    for (int i = 0; i < descriptions.length && i < 65; i++) {
      items.add(FunctionalSkillItem(
        id: 'sf_${i + 1}',
        description: descriptions[i],
        domainIndex: 2,
        itemNumber: i + 1,
      ));
    }

    return items;
  }

  /// Cria uma avaliação PEDI em branco com todos os itens
  static PediAssessment createBlankAssessment({
    required String patientId,
    required String evaluatorName,
    required String informantName,
  }) {
    final now = DateTime.now();
    
    return PediAssessment(
      id: 'pedi_${now.millisecondsSinceEpoch}',
      patientId: patientId,
      assessmentDate: now,
      evaluatorName: evaluatorName,
      informantName: informantName,
      functionalSkills: [
        FunctionalSkillsDomain(domainIndex: 0, items: generateSelfCareItems()),
        FunctionalSkillsDomain(domainIndex: 1, items: generateMobilityItems()),
        FunctionalSkillsDomain(domainIndex: 2, items: generateSocialFunctionItems()),
      ],
      caregiverAssistance: [
        CaregiverAssistanceDomain(
          domainIndex: 0,
          items: _generateCaregiverItems(0, 'Autocuidado', 20),
        ),
        CaregiverAssistanceDomain(
          domainIndex: 1,
          items: _generateCaregiverItems(1, 'Mobilidade', 15),
        ),
        CaregiverAssistanceDomain(
          domainIndex: 2,
          items: _generateCaregiverItems(2, 'Função Social', 15),
        ),
      ],
      environmentModifications: [],
      statusIndex: 0,
      createdAt: now,
    );
  }

  static List<CaregiverAssistanceItem> _generateCaregiverItems(
    int domainIndex,
    String domainName,
    int count,
  ) {
    final items = <CaregiverAssistanceItem>[];
    final activities = _getCaregiverActivities(domainIndex);
    
    for (int i = 0; i < count && i < activities.length; i++) {
      items.add(CaregiverAssistanceItem(
        id: 'ca_${domainIndex}_${i + 1}',
        activityDescription: activities[i],
        domainIndex: domainIndex,
        itemNumber: i + 1,
      ));
    }
    
    return items;
  }

  static List<String> _getCaregiverActivities(int domainIndex) {
    switch (domainIndex) {
      case 0: // Autocuidado
        return [
          'Alimentação (texturas)',
          'Alimentação (utensílios)',
          'Alimentação (recipientes)',
          'Higiene oral',
          'Cuidados com cabelo',
          'Cuidados com nariz',
          'Lavagem das mãos',
          'Lavagem do corpo',
          'Vestimenta (parte superior)',
          'Vestimenta (parte inferior)',
          'Vestimenta (fechos)',
          'Calçados/meias',
          'Uso do banheiro',
          'Controle vesical',
          'Controle intestinal',
          'Banho',
          'Tarefas de higiene',
          'Tarefas domésticas (leves)',
          'Tarefas domésticas (pesadas)',
          'Gerenciamento pessoal',
        ];
      case 1: // Mobilidade
        return [
          'Transferências cama/cadeira',
          'Transferências banheiro',
          'Transferências banheira/chuveiro',
          'Transferências carro',
          'Locomoção interna',
          'Locomoção externa',
          'Escadas',
          'Uso de cadeira de rodas',
          'Transporte comunitário',
          'Segurança ao mover-se',
          'Velocidade de locomoção',
          'Resistência física',
          'Mobilidade em terrenos',
          'Mobilidade em multidões',
          'Participação em atividades físicas',
        ];
      case 2: // Função Social
        return [
          'Compreensão de instruções',
          'Expressão verbal',
          'Comunicação escrita',
          'Resolução de problemas',
          'Interação com pares',
          'Brincar/lazer',
          'Segurança comunitária',
          'Tarefas escolares',
          'Consciência de tempo',
          'Uso de dinheiro',
          'Uso de tecnologia',
          'Participação em grupos',
          'Relacionamentos',
          'Autodireção',
          'Responsabilidade social',
        ];
      default:
        return [];
    }
  }
}
