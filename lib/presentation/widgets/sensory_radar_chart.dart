/// SensoryRadarChart - Gráfico Radar para Perfil Sensorial
/// Com zonas de risco e comparação entre contextos

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/enums/assessment_enums.dart';

/// Dados para o gráfico radar sensorial
class SensoryRadarData {
  final String label;
  final Map<SensorySystem, double> scores;
  final Color color;

  SensoryRadarData({
    required this.label,
    required this.scores,
    required this.color,
  });
}

/// Widget de gráfico radar para perfil sensorial
class SensoryRadarChart extends StatelessWidget {
  final List<SensoryRadarData> datasets;
  final double maxValue;
  final bool showZones;
  final bool showLegend;

  const SensoryRadarChart({
    super.key,
    required this.datasets,
    this.maxValue = 100,
    this.showZones = true,
    this.showLegend = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Gráfico Radar
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Stack(
              children: [
                // Zonas de risco de fundo
                if (showZones) _buildRiskZones(),
                
                // Gráfico principal
                RadarChart(
                  RadarChartData(
                    radarShape: RadarShape.polygon,
                    tickCount: 4,
                    ticksTextStyle: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 10,
                    ),
                    tickBorderData: BorderSide(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                    gridBorderData: BorderSide(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                    radarBorderData: const BorderSide(
                      color: Color(0xFF0D7377),
                      width: 2,
                    ),
                    titleTextStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    getTitle: (index, angle) {
                      final system = SensorySystem.values[index];
                      return RadarChartTitle(
                        text: _getShortLabel(system),
                        angle: angle,
                        positionPercentageOffset: 0.1,
                      );
                    },
                    dataSets: _buildDataSets(),
                    titlePositionPercentageOffset: 0.2,
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Legenda
        if (showLegend && datasets.isNotEmpty) _buildLegend(),
        
        // Legenda de zonas
        if (showZones) _buildZoneLegend(),
      ],
    );
  }

  List<RadarDataSet> _buildDataSets() {
    return datasets.map((data) {
      final entries = SensorySystem.values.map((system) {
        final value = data.scores[system] ?? 0;
        // Normalizar para percentual
        final normalizedValue = (value / maxValue * 100).clamp(0.0, 100.0);
        return RadarEntry(value: normalizedValue);
      }).toList();

      return RadarDataSet(
        fillColor: data.color.withValues(alpha: 0.2),
        borderColor: data.color,
        borderWidth: 2,
        entryRadius: 4,
        dataEntries: entries,
      );
    }).toList();
  }

  Widget _buildRiskZones() {
    return CustomPaint(
      size: const Size(double.infinity, double.infinity),
      painter: RiskZonesPainter(),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 16,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: datasets.map((data) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: data.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                data.label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildZoneLegend() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildZoneIndicator(Colors.green, 'Típico', '0-40%'),
          _buildZoneIndicator(Colors.amber, 'Risco', '40-70%'),
          _buildZoneIndicator(Colors.red, 'Disfunção', '70-100%'),
        ],
      ),
    );
  }

  Widget _buildZoneIndicator(Color color, String label, String range) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.3),
            border: Border.all(color: color, width: 1),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              range,
              style: TextStyle(
                fontSize: 9,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getShortLabel(SensorySystem system) {
    switch (system) {
      case SensorySystem.auditory:
        return 'AUD';
      case SensorySystem.visual:
        return 'VIS';
      case SensorySystem.tactile:
        return 'TAT';
      case SensorySystem.vestibular:
        return 'VEST';
      case SensorySystem.proprioceptive:
        return 'PROP';
      case SensorySystem.oral:
        return 'ORAL';
    }
  }
}

/// Painter para zonas de risco
class RiskZonesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width < size.height ? size.width / 2 : size.height / 2;
    final usableRadius = maxRadius * 0.7; // Deixar espaço para labels

    // Zona vermelha (disfunção) - externa
    final redPaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, usableRadius, redPaint);

    // Zona amarela (risco) - média
    final yellowPaint = Paint()
      ..color = Colors.amber.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, usableRadius * 0.7, yellowPaint);

    // Zona verde (típico) - centro
    final greenPaint = Paint()
      ..color = Colors.green.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, usableRadius * 0.4, greenPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Widget para detalhes do perfil sensorial
class SensoryProfileDetails extends StatelessWidget {
  final Map<SensorySystem, double> scores;
  final Map<SensorySystem, SensoryPerformance> performances;
  final String? comparisonLabel;
  final Map<SensorySystem, double>? comparisonScores;

  const SensoryProfileDetails({
    super.key,
    required this.scores,
    required this.performances,
    this.comparisonLabel,
    this.comparisonScores,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Detalhes por Sistema',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D7377),
            ),
          ),
          const SizedBox(height: 12),
          ...SensorySystem.values.map((system) => _buildSystemRow(system)),
        ],
      ),
    );
  }

  Widget _buildSystemRow(SensorySystem system) {
    final score = scores[system] ?? 0;
    final performance = performances[system] ?? SensoryPerformance.typical;
    final comparisonScore = comparisonScores?[system];

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getPerformanceColor(performance).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _getPerformanceColor(performance).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    _getSystemIcon(system),
                    color: _getPerformanceColor(performance),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    system.label,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              _buildPerformanceBadge(performance),
            ],
          ),
          const SizedBox(height: 8),
          
          // Barra de score
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: score / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(
                      _getPerformanceColor(performance),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${score.toInt()}%',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _getPerformanceColor(performance),
                ),
              ),
            ],
          ),
          
          // Comparação (se disponível)
          if (comparisonScore != null && comparisonLabel != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  comparisonLabel!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: comparisonScore / 100,
                      minHeight: 4,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation(
                        Colors.blue.shade400,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${comparisonScore.toInt()}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue.shade600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPerformanceBadge(SensoryPerformance performance) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getPerformanceColor(performance),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getPerformanceShortLabel(performance),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getPerformanceColor(SensoryPerformance performance) {
    switch (performance) {
      case SensoryPerformance.typical:
        return Colors.green;
      case SensoryPerformance.probableDifference:
        return Colors.amber.shade700;
      case SensoryPerformance.definiteDifference:
        return Colors.red;
    }
  }

  String _getPerformanceShortLabel(SensoryPerformance performance) {
    switch (performance) {
      case SensoryPerformance.typical:
        return 'TÍPICO';
      case SensoryPerformance.probableDifference:
        return 'PROVÁVEL';
      case SensoryPerformance.definiteDifference:
        return 'DEFINIDA';
    }
  }

  IconData _getSystemIcon(SensorySystem system) {
    switch (system) {
      case SensorySystem.auditory:
        return Icons.hearing;
      case SensorySystem.visual:
        return Icons.visibility;
      case SensorySystem.tactile:
        return Icons.touch_app;
      case SensorySystem.vestibular:
        return Icons.rotate_left;
      case SensorySystem.proprioceptive:
        return Icons.accessibility_new;
      case SensorySystem.oral:
        return Icons.restaurant;
    }
  }
}

/// Widget para quadrantes sensoriais
class SensoryQuadrantWidget extends StatelessWidget {
  final Map<SensoryQuadrant, double> quadrantScores;
  final SensoryQuadrant? dominantQuadrant;

  const SensoryQuadrantWidget({
    super.key,
    required this.quadrantScores,
    this.dominantQuadrant,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quadrantes Sensoriais (Dunn)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D7377),
            ),
          ),
          const SizedBox(height: 16),
          
          // Grid 2x2 para quadrantes
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: SensoryQuadrant.values.map((quadrant) {
              return _buildQuadrantCard(quadrant);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuadrantCard(SensoryQuadrant quadrant) {
    final score = quadrantScores[quadrant] ?? 0;
    final isDominant = quadrant == dominantQuadrant;
    final color = _getQuadrantColor(quadrant);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDominant ? color.withValues(alpha: 0.2) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDominant ? color : Colors.grey.shade200,
          width: isDominant ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _getQuadrantIcon(quadrant),
                color: isDominant ? color : Colors.grey.shade600,
                size: 20,
              ),
              if (isDominant) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.star,
                  color: Colors.amber,
                  size: 14,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _getQuadrantShortLabel(quadrant),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDominant ? color : Colors.grey.shade700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '${score.toInt()}%',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDominant ? color : Colors.grey.shade800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            quadrant.description,
            style: TextStyle(
              fontSize: 9,
              color: Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getQuadrantShortLabel(SensoryQuadrant quadrant) {
    switch (quadrant) {
      case SensoryQuadrant.lowRegistration:
        return 'Registro\nBaixo';
      case SensoryQuadrant.sensationSeeking:
        return 'Procura\nSensorial';
      case SensoryQuadrant.sensoryAvoidance:
        return 'Esquiva\nSensorial';
      case SensoryQuadrant.sensitiveSensory:
        return 'Sensibilidade\nSensorial';
    }
  }

  Color _getQuadrantColor(SensoryQuadrant quadrant) {
    switch (quadrant) {
      case SensoryQuadrant.lowRegistration:
        return Colors.blue;
      case SensoryQuadrant.sensationSeeking:
        return Colors.orange;
      case SensoryQuadrant.sensoryAvoidance:
        return Colors.purple;
      case SensoryQuadrant.sensitiveSensory:
        return Colors.teal;
    }
  }

  IconData _getQuadrantIcon(SensoryQuadrant quadrant) {
    switch (quadrant) {
      case SensoryQuadrant.lowRegistration:
        return Icons.remove_red_eye_outlined;
      case SensoryQuadrant.sensationSeeking:
        return Icons.flash_on;
      case SensoryQuadrant.sensoryAvoidance:
        return Icons.block;
      case SensoryQuadrant.sensitiveSensory:
        return Icons.sensors;
    }
  }
}

/// Widget para resumo do perfil sensorial
class SensoryProfileSummary extends StatelessWidget {
  final double regulationScore;
  final String profileDescription;
  final List<String> primaryConcerns;
  final List<String> recommendations;

  const SensoryProfileSummary({
    super.key,
    required this.regulationScore,
    required this.profileDescription,
    required this.primaryConcerns,
    required this.recommendations,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0D7377),
            const Color(0xFF0D7377).withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D7377).withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Score de regulação
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Text(
                    '${regulationScore.toInt()}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Score de Regulação',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      _getRegulationLabel(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Descrição do perfil
          Text(
            profileDescription,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.white,
              height: 1.4,
            ),
          ),
          
          // Preocupações primárias
          if (primaryConcerns.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text(
              'Pontos de Atenção:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            ...primaryConcerns.take(3).map((concern) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: Colors.white)),
                  Expanded(
                    child: Text(
                      concern,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  String _getRegulationLabel() {
    if (regulationScore >= 80) return 'Excelente';
    if (regulationScore >= 60) return 'Bom';
    if (regulationScore >= 40) return 'Moderado';
    return 'Necessita Atenção';
  }
}
