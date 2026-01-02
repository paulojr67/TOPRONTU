import 'therapy_activity.dart';

/// Banco de atividades pré-definidas por objetivo terapêutico e faixa etária
class ActivityTemplatesDatabase {
  static final List<TherapyActivityTemplate> _templates = [
    // === MOTRICIDADE FINA ===
    // 0-24 meses
    const TherapyActivityTemplate(
      id: 'fm_01',
      name: 'Pegar objetos pequenos',
      description: 'Estimular preensão de objetos de diferentes tamanhos',
      goal: TherapeuticGoal.fineMotor,
      minAgeMonths: 6,
      maxAgeMonths: 24,
      materials: ['Cubos', 'Pompons', 'Cereais grandes'],
    ),
    const TherapyActivityTemplate(
      id: 'fm_02',
      name: 'Encaixe de formas simples',
      description: 'Encaixar formas geométricas básicas em tabuleiro',
      goal: TherapeuticGoal.fineMotor,
      minAgeMonths: 12,
      maxAgeMonths: 36,
      materials: ['Tabuleiro de encaixe', 'Formas geométricas'],
    ),
    // 24-48 meses
    const TherapyActivityTemplate(
      id: 'fm_03',
      name: 'Enfiar contas no barbante',
      description: 'Coordenação olho-mão e preensão em pinça',
      goal: TherapeuticGoal.fineMotor,
      minAgeMonths: 24,
      maxAgeMonths: 60,
      materials: ['Contas grandes', 'Barbante ou cadarço'],
    ),
    const TherapyActivityTemplate(
      id: 'fm_04',
      name: 'Recorte com tesoura',
      description: 'Recortar linhas retas e curvas',
      goal: TherapeuticGoal.fineMotor,
      minAgeMonths: 36,
      maxAgeMonths: 84,
      materials: ['Tesoura sem ponta', 'Papel', 'Linhas impressas'],
    ),
    const TherapyActivityTemplate(
      id: 'fm_05',
      name: 'Pinça com pregadores',
      description: 'Abrir e fechar pregadores para fortalecer músculos da mão',
      goal: TherapeuticGoal.fineMotor,
      minAgeMonths: 30,
      maxAgeMonths: 72,
      materials: ['Pregadores de roupa', 'Caixa ou corda'],
    ),
    const TherapyActivityTemplate(
      id: 'fm_06',
      name: 'Massinha - fazer bolinhas',
      description: 'Manipular massinha para fortalecer musculatura',
      goal: TherapeuticGoal.fineMotor,
      minAgeMonths: 24,
      maxAgeMonths: 84,
      materials: ['Massinha de modelar', 'Forminhas'],
    ),

    // === REGULAÇÃO SENSORIAL ===
    const TherapyActivityTemplate(
      id: 'sr_01',
      name: 'Caixa sensorial com arroz/feijão',
      description: 'Exploração tátil em textura seca',
      goal: TherapeuticGoal.sensoryRegulation,
      minAgeMonths: 12,
      maxAgeMonths: 72,
      materials: ['Caixa plástica', 'Arroz ou feijão', 'Objetos escondidos'],
    ),
    const TherapyActivityTemplate(
      id: 'sr_02',
      name: 'Escovação terapêutica',
      description: 'Protocolo de escovação para modulação sensorial',
      goal: TherapeuticGoal.sensoryRegulation,
      minAgeMonths: 6,
      maxAgeMonths: 144,
      materials: ['Escova terapêutica'],
    ),
    const TherapyActivityTemplate(
      id: 'sr_03',
      name: 'Balanço vestibular',
      description: 'Estimulação vestibular controlada',
      goal: TherapeuticGoal.sensoryRegulation,
      minAgeMonths: 12,
      maxAgeMonths: 120,
      materials: ['Balanço', 'Rede de lycra'],
    ),
    const TherapyActivityTemplate(
      id: 'sr_04',
      name: 'Pressão profunda com almofadas',
      description: 'Propriocepção com pressão em articulações',
      goal: TherapeuticGoal.sensoryRegulation,
      minAgeMonths: 6,
      maxAgeMonths: 144,
      materials: ['Almofadas pesadas', 'Cobertor ponderado'],
    ),
    const TherapyActivityTemplate(
      id: 'sr_05',
      name: 'Brincar com slime/geleca',
      description: 'Exploração de textura viscosa',
      goal: TherapeuticGoal.sensoryRegulation,
      minAgeMonths: 36,
      maxAgeMonths: 120,
      materials: ['Slime', 'Geleca'],
    ),

    // === MOTRICIDADE GROSSA ===
    const TherapyActivityTemplate(
      id: 'gm_01',
      name: 'Circuito motor',
      description: 'Percorrer obstáculos com diferentes desafios motores',
      goal: TherapeuticGoal.grossMotor,
      minAgeMonths: 24,
      maxAgeMonths: 120,
      materials: ['Cones', 'Túnel', 'Banco de equilíbrio'],
    ),
    const TherapyActivityTemplate(
      id: 'gm_02',
      name: 'Pular corda/elástico',
      description: 'Coordenação bilateral e ritmo',
      goal: TherapeuticGoal.grossMotor,
      minAgeMonths: 48,
      maxAgeMonths: 144,
      materials: ['Corda', 'Elástico'],
    ),
    const TherapyActivityTemplate(
      id: 'gm_03',
      name: 'Subir escadas alternando pés',
      description: 'Coordenação e planejamento motor',
      goal: TherapeuticGoal.grossMotor,
      minAgeMonths: 24,
      maxAgeMonths: 60,
      materials: ['Escada ou degraus'],
    ),
    const TherapyActivityTemplate(
      id: 'gm_04',
      name: 'Equilíbrio em um pé só',
      description: 'Manter equilíbrio estático',
      goal: TherapeuticGoal.grossMotor,
      minAgeMonths: 36,
      maxAgeMonths: 96,
      materials: [],
    ),

    // === PERCEPÇÃO VISUAL ===
    const TherapyActivityTemplate(
      id: 'vp_01',
      name: 'Pareamento de cores',
      description: 'Identificar e parear cores iguais',
      goal: TherapeuticGoal.visualPerception,
      minAgeMonths: 18,
      maxAgeMonths: 48,
      materials: ['Cartões coloridos', 'Objetos coloridos'],
    ),
    const TherapyActivityTemplate(
      id: 'vp_02',
      name: 'Quebra-cabeça',
      description: 'Montar quebra-cabeça adequado à idade',
      goal: TherapeuticGoal.visualPerception,
      minAgeMonths: 24,
      maxAgeMonths: 144,
      materials: ['Quebra-cabeça'],
    ),
    const TherapyActivityTemplate(
      id: 'vp_03',
      name: 'Jogo dos 7 erros',
      description: 'Identificar diferenças entre imagens',
      goal: TherapeuticGoal.visualPerception,
      minAgeMonths: 48,
      maxAgeMonths: 144,
      materials: ['Fichas de atividade'],
    ),
    const TherapyActivityTemplate(
      id: 'vp_04',
      name: 'Copiar padrões com blocos',
      description: 'Reproduzir sequências visuais',
      goal: TherapeuticGoal.visualPerception,
      minAgeMonths: 36,
      maxAgeMonths: 96,
      materials: ['Blocos coloridos', 'Cartões de padrão'],
    ),

    // === AUTOCUIDADO (AVDs) ===
    const TherapyActivityTemplate(
      id: 'sc_01',
      name: 'Treino de vestir - botões',
      description: 'Abotoar e desabotoar roupas',
      goal: TherapeuticGoal.selfCare,
      minAgeMonths: 36,
      maxAgeMonths: 72,
      materials: ['Boneco de vestir', 'Roupas com botões'],
    ),
    const TherapyActivityTemplate(
      id: 'sc_02',
      name: 'Treino de vestir - zíper',
      description: 'Abrir e fechar zíperes',
      goal: TherapeuticGoal.selfCare,
      minAgeMonths: 36,
      maxAgeMonths: 72,
      materials: ['Boneco de vestir', 'Roupas com zíper'],
    ),
    const TherapyActivityTemplate(
      id: 'sc_03',
      name: 'Treino de amarrar cadarço',
      description: 'Dar laço no cadarço do sapato',
      goal: TherapeuticGoal.selfCare,
      minAgeMonths: 60,
      maxAgeMonths: 96,
      materials: ['Sapato com cadarço', 'Tabuleiro de treino'],
    ),
    const TherapyActivityTemplate(
      id: 'sc_04',
      name: 'Usar talheres',
      description: 'Treino de alimentação com garfo e faca',
      goal: TherapeuticGoal.selfCare,
      minAgeMonths: 24,
      maxAgeMonths: 72,
      materials: ['Talheres adaptados', 'Massinha ou alimentos'],
    ),
    const TherapyActivityTemplate(
      id: 'sc_05',
      name: 'Escovar os dentes',
      description: 'Sequência de escovação dental',
      goal: TherapeuticGoal.selfCare,
      minAgeMonths: 24,
      maxAgeMonths: 72,
      materials: ['Escova de dentes', 'Boneco demonstrativo'],
    ),

    // === GRAFOMOTRICIDADE ===
    const TherapyActivityTemplate(
      id: 'hw_01',
      name: 'Traçado em areia/sal',
      description: 'Desenhar letras e formas em textura',
      goal: TherapeuticGoal.handwriting,
      minAgeMonths: 36,
      maxAgeMonths: 72,
      materials: ['Bandeja', 'Areia ou sal'],
    ),
    const TherapyActivityTemplate(
      id: 'hw_02',
      name: 'Cobrir pontilhado',
      description: 'Seguir linhas pontilhadas',
      goal: TherapeuticGoal.handwriting,
      minAgeMonths: 36,
      maxAgeMonths: 84,
      materials: ['Fichas de atividade', 'Lápis ou giz'],
    ),
    const TherapyActivityTemplate(
      id: 'hw_03',
      name: 'Treino de preensão do lápis',
      description: 'Exercícios para posicionamento correto do lápis',
      goal: TherapeuticGoal.handwriting,
      minAgeMonths: 36,
      maxAgeMonths: 96,
      materials: ['Lápis triangular', 'Engrossador'],
    ),
    const TherapyActivityTemplate(
      id: 'hw_04',
      name: 'Copiar formas geométricas',
      description: 'Reproduzir círculo, quadrado, triângulo',
      goal: TherapeuticGoal.handwriting,
      minAgeMonths: 36,
      maxAgeMonths: 72,
      materials: ['Papel', 'Lápis', 'Modelos de formas'],
    ),

    // === PRAXIA ===
    const TherapyActivityTemplate(
      id: 'px_01',
      name: 'Imitar gestos',
      description: 'Copiar movimentos do terapeuta',
      goal: TherapeuticGoal.praxis,
      minAgeMonths: 18,
      maxAgeMonths: 72,
      materials: [],
    ),
    const TherapyActivityTemplate(
      id: 'px_02',
      name: 'Sequência de ações',
      description: 'Executar série de movimentos em ordem',
      goal: TherapeuticGoal.praxis,
      minAgeMonths: 36,
      maxAgeMonths: 96,
      materials: ['Cartões de sequência'],
    ),
    const TherapyActivityTemplate(
      id: 'px_03',
      name: 'Construir com blocos seguindo modelo',
      description: 'Reproduzir construções 3D',
      goal: TherapeuticGoal.praxis,
      minAgeMonths: 24,
      maxAgeMonths: 96,
      materials: ['Blocos de montar', 'Fotos de modelos'],
    ),

    // === HABILIDADES SOCIAIS ===
    const TherapyActivityTemplate(
      id: 'ss_01',
      name: 'Jogo de turnos',
      description: 'Aguardar a vez em jogos simples',
      goal: TherapeuticGoal.socialSkills,
      minAgeMonths: 24,
      maxAgeMonths: 84,
      materials: ['Jogos de tabuleiro simples'],
    ),
    const TherapyActivityTemplate(
      id: 'ss_02',
      name: 'Identificar emoções',
      description: 'Reconhecer expressões faciais',
      goal: TherapeuticGoal.socialSkills,
      minAgeMonths: 24,
      maxAgeMonths: 96,
      materials: ['Cartões de emoções', 'Espelho'],
    ),
    const TherapyActivityTemplate(
      id: 'ss_03',
      name: 'Brincadeira simbólica',
      description: 'Faz de conta com roteiros simples',
      goal: TherapeuticGoal.socialSkills,
      minAgeMonths: 24,
      maxAgeMonths: 72,
      materials: ['Bonecos', 'Kit de cozinha', 'Fantasias'],
    ),

    // === COGNIÇÃO ===
    const TherapyActivityTemplate(
      id: 'cg_01',
      name: 'Classificar objetos',
      description: 'Separar por cor, forma ou tamanho',
      goal: TherapeuticGoal.cognition,
      minAgeMonths: 18,
      maxAgeMonths: 60,
      materials: ['Objetos variados', 'Potes ou bandejas'],
    ),
    const TherapyActivityTemplate(
      id: 'cg_02',
      name: 'Sequência lógica',
      description: 'Ordenar eventos ou padrões',
      goal: TherapeuticGoal.cognition,
      minAgeMonths: 36,
      maxAgeMonths: 96,
      materials: ['Cartões de sequência'],
    ),
    const TherapyActivityTemplate(
      id: 'cg_03',
      name: 'Jogo da memória',
      description: 'Encontrar pares iguais',
      goal: TherapeuticGoal.cognition,
      minAgeMonths: 30,
      maxAgeMonths: 96,
      materials: ['Cartões de memória'],
    ),

    // === BRINCAR FUNCIONAL ===
    const TherapyActivityTemplate(
      id: 'pl_01',
      name: 'Exploração livre de brinquedos',
      description: 'Manipular brinquedos de forma funcional',
      goal: TherapeuticGoal.playSkills,
      minAgeMonths: 6,
      maxAgeMonths: 36,
      materials: ['Brinquedos variados'],
    ),
    const TherapyActivityTemplate(
      id: 'pl_02',
      name: 'Construção com blocos',
      description: 'Empilhar e construir livremente',
      goal: TherapeuticGoal.playSkills,
      minAgeMonths: 12,
      maxAgeMonths: 72,
      materials: ['Blocos de madeira ou plástico'],
    ),
    const TherapyActivityTemplate(
      id: 'pl_03',
      name: 'Brincar com carrinhos/bonecas',
      description: 'Criar narrativas simples com brinquedos',
      goal: TherapeuticGoal.playSkills,
      minAgeMonths: 18,
      maxAgeMonths: 72,
      materials: ['Carrinhos', 'Bonecas', 'Acessórios'],
    ),
  ];

  /// Retorna todas as atividades
  static List<TherapyActivityTemplate> get all => _templates;

  /// Filtra atividades por objetivo terapêutico
  static List<TherapyActivityTemplate> byGoal(TherapeuticGoal goal) {
    return _templates.where((t) => t.goal == goal).toList();
  }

  /// Filtra atividades apropriadas para idade (em meses)
  static List<TherapyActivityTemplate> byAge(int ageInMonths) {
    return _templates.where((t) => t.isAppropriateForAge(ageInMonths)).toList();
  }

  /// Filtra por objetivo e idade
  static List<TherapyActivityTemplate> byGoalAndAge(
    TherapeuticGoal goal,
    int ageInMonths,
  ) {
    return _templates
        .where((t) => t.goal == goal && t.isAppropriateForAge(ageInMonths))
        .toList();
  }

  /// Sugere atividades para um paciente baseado em seus objetivos e idade
  static List<TherapyActivityTemplate> suggestForPatient({
    required List<String> therapeuticGoals,
    required int ageInMonths,
  }) {
    final goals = therapeuticGoals
        .map((g) {
          try {
            return TherapeuticGoal.values.firstWhere(
              (tg) => tg.name == g || tg.label == g,
            );
          } catch (_) {
            return null;
          }
        })
        .whereType<TherapeuticGoal>()
        .toList();

    if (goals.isEmpty) {
      // Se não houver objetivos definidos, retorna atividades gerais para a idade
      return byAge(ageInMonths);
    }

    final suggestions = <TherapyActivityTemplate>[];
    for (final goal in goals) {
      suggestions.addAll(byGoalAndAge(goal, ageInMonths));
    }
    return suggestions;
  }
}
