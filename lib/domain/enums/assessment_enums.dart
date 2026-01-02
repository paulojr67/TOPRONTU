/// Enums para Avaliações de Terapia Ocupacional
/// PEDI e Perfil Sensorial

// ============================================================================
// PEDI - Pediatric Evaluation of Disability Inventory
// ============================================================================

/// Domínios do PEDI
enum PediDomain {
  selfCare('Autocuidado', 73),
  mobility('Mobilidade', 59),
  socialFunction('Função Social', 65);

  final String label;
  final int totalItems;
  
  const PediDomain(this.label, this.totalItems);
}

/// Níveis de Assistência do Cuidador (Parte 2 do PEDI)
/// Escala de 0 a 5
enum AssistanceLevel {
  totalAssistance(0, 'Assistência Total', 'Cuidador faz tudo pela criança'),
  maximalAssistance(1, 'Assistência Máxima', 'Cuidador faz mais da metade'),
  moderateAssistance(2, 'Assistência Moderada', 'Cuidador faz menos da metade'),
  minimalAssistance(3, 'Assistência Mínima', 'Cuidador faz supervisão/orientação'),
  supervisionOnly(4, 'Apenas Supervisão', 'Cuidador supervisiona/orienta verbalmente'),
  independent(5, 'Independente', 'Criança realiza sem assistência');

  final int value;
  final String label;
  final String description;
  
  const AssistanceLevel(this.value, this.label, this.description);
  
  static AssistanceLevel fromValue(int value) {
    return AssistanceLevel.values.firstWhere(
      (level) => level.value == value,
      orElse: () => AssistanceLevel.totalAssistance,
    );
  }
}

/// Modificações do Ambiente (Parte 3 do PEDI)
enum EnvironmentModification {
  none('Nenhuma', 'Nenhuma modificação necessária'),
  childSpecific('Específica da Criança', 'Equipamentos comuns para crianças'),
  rehabilitation('Reabilitação', 'Equipamentos de reabilitação'),
  extensive('Extensiva', 'Modificações extensivas no ambiente');

  final String label;
  final String description;
  
  const EnvironmentModification(this.label, this.description);
}

// ============================================================================
// PERFIL SENSORIAL - Dunn
// ============================================================================

/// Sistemas Sensoriais
enum SensorySystem {
  auditory('Auditivo', 'Processamento de sons'),
  visual('Visual', 'Processamento visual'),
  tactile('Tátil', 'Processamento do toque'),
  vestibular('Vestibular', 'Equilíbrio e movimento'),
  proprioceptive('Proprioceptivo', 'Consciência corporal'),
  oral('Oral', 'Processamento oral/gustativo');

  final String label;
  final String description;
  
  const SensorySystem(this.label, this.description);
}

/// Quadrantes de Processamento Sensorial (Modelo Dunn)
enum SensoryQuadrant {
  lowRegistration('Registro Baixo', 'Alto limiar + Resposta passiva'),
  sensationSeeking('Procura Sensorial', 'Alto limiar + Resposta ativa'),
  sensoryAvoidance('Esquiva Sensorial', 'Baixo limiar + Resposta ativa'),
  sensitiveSensory('Sensibilidade Sensorial', 'Baixo limiar + Resposta passiva');

  final String label;
  final String description;
  
  const SensoryQuadrant(this.label, this.description);
}

/// Escala Likert para Perfil Sensorial
enum SensoryFrequency {
  never(1, 'Nunca', 'Nunca ou quase nunca'),
  seldom(2, 'Raramente', 'Ocasionalmente (25%)'),
  occasionally(3, 'Ocasionalmente', 'Às vezes (50%)'),
  frequently(4, 'Frequentemente', 'Frequentemente (75%)'),
  always(5, 'Sempre', 'Sempre ou quase sempre');

  final int value;
  final String label;
  final String description;
  
  const SensoryFrequency(this.value, this.label, this.description);
  
  static SensoryFrequency fromValue(int value) {
    return SensoryFrequency.values.firstWhere(
      (freq) => freq.value == value,
      orElse: () => SensoryFrequency.never,
    );
  }
}

/// Classificação do Desempenho Sensorial
enum SensoryPerformance {
  typical('Desempenho Típico', 'Dentro da faixa esperada'),
  probableDifference('Diferença Provável', 'Possível diferença no processamento'),
  definiteDifference('Diferença Definida', 'Diferença significativa no processamento');

  final String label;
  final String description;
  
  const SensoryPerformance(this.label, this.description);
}

/// Contexto da Avaliação Sensorial
enum SensoryContext {
  home('Casa', 'Ambiente doméstico'),
  school('Escola', 'Ambiente escolar'),
  community('Comunidade', 'Ambientes comunitários');

  final String label;
  final String description;
  
  const SensoryContext(this.label, this.description);
}

// ============================================================================
// ENUMS GERAIS DE AVALIAÇÃO
// ============================================================================

/// Status da Avaliação
enum AssessmentStatus {
  notStarted('Não Iniciada'),
  inProgress('Em Andamento'),
  completed('Concluída'),
  reviewed('Revisada');

  final String label;
  
  const AssessmentStatus(this.label);
}

/// Tipo de Avaliação
enum AssessmentType {
  pedi('PEDI', 'Pediatric Evaluation of Disability Inventory'),
  spm('SPM', 'Sensory Processing Measure'),
  sensoryProfile('Perfil Sensorial', 'Perfil Sensorial de Dunn'),
  custom('Personalizada', 'Avaliação personalizada');

  final String label;
  final String fullName;
  
  const AssessmentType(this.label, this.fullName);
}
