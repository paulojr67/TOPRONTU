import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Patient? _selectedPatient;
  TherapeuticGoal? _selectedGoal;

  @override
  Widget build(BuildContext context) {
    final patientProvider = context.watch<PatientProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatórios'),
        actions: [
          if (_selectedPatient != null)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: _generatePdfReport,
              tooltip: 'Exportar PDF',
            ),
        ],
      ),
      body: Column(
        children: [
          // Seletor de paciente
          _buildPatientSelector(patientProvider.patients),
          
          if (_selectedPatient != null) ...[
            // Seletor de objetivo
            _buildGoalSelector(),
            // Conteúdo dos relatórios
            Expanded(child: _buildReportsContent()),
          ] else
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.analytics_outlined, size: 80, color: AppTheme.textHint),
                    const SizedBox(height: 16),
                    Text(
                      'Selecione um paciente',
                      style: AppTheme.headingSmall.copyWith(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'para visualizar os relatórios',
                      style: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPatientSelector(List<Patient> patients) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.primaryColor.withValues(alpha: 0.1),
      child: DropdownButtonFormField<Patient>(
        value: _selectedPatient,
        decoration: const InputDecoration(
          labelText: 'Paciente',
          prefixIcon: Icon(Icons.person),
          filled: true,
          fillColor: Colors.white,
        ),
        items: patients.map((patient) {
          return DropdownMenuItem(
            value: patient,
            child: Text(patient.name),
          );
        }).toList(),
        onChanged: (patient) {
          setState(() {
            _selectedPatient = patient;
            _selectedGoal = null;
          });
        },
      ),
    );
  }

  Widget _buildGoalSelector() {
    if (_selectedPatient == null) return const SizedBox();

    final goals = _selectedPatient!.therapeuticGoals.map((g) {
      return TherapeuticGoal.values.firstWhere(
        (tg) => tg.label == g,
        orElse: () => TherapeuticGoal.fineMotor,
      );
    }).toList();

    if (goals.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Nenhum objetivo terapêutico definido'),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          FilterChip(
            label: const Text('Visão Geral'),
            selected: _selectedGoal == null,
            onSelected: (_) => setState(() => _selectedGoal = null),
            selectedColor: AppTheme.primaryLight.withValues(alpha: 0.3),
          ),
          const SizedBox(width: 8),
          ...goals.map((goal) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: Text(goal.icon),
                label: Text(goal.label),
                selected: _selectedGoal == goal,
                onSelected: (_) => setState(() => _selectedGoal = goal),
                selectedColor: AppTheme.primaryLight.withValues(alpha: 0.3),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildReportsContent() {
    if (_selectedPatient == null) return const SizedBox();

    final stats = DatabaseService.getPatientStats(_selectedPatient!.id);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Cards de estatísticas
        _buildStatsCards(stats),
        const SizedBox(height: 24),

        // Gráfico de evolução
        if (_selectedGoal != null) ...[
          _buildLearningCurveChart(),
        ] else ...[
          _buildOverallProgressChart(),
        ],
        const SizedBox(height: 24),

        // Distribuição de níveis de ajuda
        _buildAssistanceLevelDistribution(),
        const SizedBox(height: 24),

        // Templates de avaliação
        _buildAssessmentTemplates(),
      ],
    );
  }

  Widget _buildStatsCards(Map<String, dynamic> stats) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _StatCard(
          icon: Icons.event_note,
          value: '${stats['totalSessions']}',
          label: 'Sessões',
          color: AppTheme.primaryColor,
        ),
        _StatCard(
          icon: Icons.check_circle,
          value: '${stats['totalActivities']}',
          label: 'Atividades',
          color: AppTheme.successColor,
        ),
        _StatCard(
          icon: Icons.star,
          value: '${(stats['independenceRate'] as double).toStringAsFixed(0)}%',
          label: 'Independência',
          color: AppTheme.warningColor,
        ),
        _StatCard(
          icon: Icons.trending_up,
          value: (stats['averageScore'] as double).toStringAsFixed(1),
          label: 'Score Médio',
          color: AppTheme.infoColor,
        ),
      ],
    );
  }

  Widget _buildLearningCurveChart() {
    if (_selectedPatient == null || _selectedGoal == null) return const SizedBox();

    final curve = DatabaseService.getLearningCurve(
      _selectedPatient!.id,
      _selectedGoal!,
    );

    if (curve.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.show_chart, size: 48, color: AppTheme.textHint),
                const SizedBox(height: 8),
                Text(
                  'Sem dados suficientes para ${_selectedGoal!.label}',
                  style: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final spots = curve.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value['score'] as double);
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(_selectedGoal!.icon, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Text(
                  'Curva de Aprendizado - ${_selectedGoal!.label}',
                  style: AppTheme.headingSmall,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 1,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: AppTheme.dividerColor,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          String text;
                          switch (value.toInt()) {
                            case 0:
                              text = 'N/R';
                              break;
                            case 1:
                              text = 'FIS';
                              break;
                            case 2:
                              text = 'VER';
                              break;
                            case 3:
                              text = 'IND';
                              break;
                            default:
                              return const SizedBox();
                          }
                          return Text(text, style: AppTheme.bodySmall);
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= 0 && value.toInt() < curve.length) {
                            final date = curve[value.toInt()]['date'] as DateTime;
                            return Text(
                              '${date.day}/${date.month}',
                              style: AppTheme.bodySmall,
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: spots.length - 1 > 0 ? spots.length - 1 : 1,
                  minY: 0,
                  maxY: 3,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppTheme.primaryColor,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 5,
                            color: AppTheme.primaryColor,
                            strokeWidth: 2,
                            strokeColor: Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryColor.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Legenda
            Wrap(
              spacing: 16,
              children: [
                _LegendItem(color: AppTheme.independentColor, label: 'IND - Independente'),
                _LegendItem(color: AppTheme.verbalColor, label: 'VER - Ajuda Verbal'),
                _LegendItem(color: AppTheme.physicalColor, label: 'FIS - Ajuda Física'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallProgressChart() {
    if (_selectedPatient == null) return const SizedBox();

    final sessions = DatabaseService.getSessionsForPatient(_selectedPatient!.id);
    
    if (sessions.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.show_chart, size: 48, color: AppTheme.textHint),
                const SizedBox(height: 8),
                Text(
                  'Nenhuma sessão registrada ainda',
                  style: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final sortedSessions = sessions.toList()
      ..sort((a, b) => a.sessionDate.compareTo(b.sessionDate));

    final spots = sortedSessions.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.averageScore);
    }).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Evolução Geral', style: AppTheme.headingSmall),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          return Text('${value.toInt()}', style: AppTheme.bodySmall);
                        },
                      ),
                    ),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  minY: 0,
                  maxY: 3,
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: AppTheme.primaryColor,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryColor.withValues(alpha: 0.2),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssistanceLevelDistribution() {
    if (_selectedPatient == null) return const SizedBox();

    final sessions = DatabaseService.getSessionsForPatient(_selectedPatient!.id);
    final allActivities = sessions.expand((s) => s.activities).toList();
    
    if (allActivities.isEmpty) return const SizedBox();

    final counts = <AssistanceLevel, int>{};
    for (final level in AssistanceLevel.values) {
      counts[level] = allActivities.where((a) => a.assistanceLevel == level).length;
    }

    final total = counts.values.fold<int>(0, (sum, count) => sum + count);
    if (total == 0) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Distribuição de Níveis de Ajuda', style: AppTheme.headingSmall),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: AssistanceLevel.values.where((level) => counts[level]! > 0).map((level) {
                    final count = counts[level]!;
                    final percentage = (count / total) * 100;
                    final color = Color(int.parse('0xFF${level.color}'));

                    return PieChartSectionData(
                      color: color,
                      value: count.toDouble(),
                      title: '${percentage.toStringAsFixed(0)}%',
                      radius: 80,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Legenda
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: AssistanceLevel.values.map((level) {
                final color = Color(int.parse('0xFF${level.color}'));
                return _LegendItem(
                  color: color,
                  label: '${level.label} (${counts[level]})',
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssessmentTemplates() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Avaliações Padronizadas', style: AppTheme.headingSmall),
        const SizedBox(height: 12),
        _AssessmentCard(
          name: 'PEDI',
          description: 'Pediatric Evaluation of Disability Inventory',
          icon: Icons.assessment,
          onTap: () => _showAssessmentInfo('PEDI'),
        ),
        _AssessmentCard(
          name: 'SPM',
          description: 'Sensory Processing Measure',
          icon: Icons.hearing,
          onTap: () => _showAssessmentInfo('SPM'),
        ),
        _AssessmentCard(
          name: 'BOT-2',
          description: 'Bruininks-Oseretsky Test',
          icon: Icons.sports_gymnastics,
          onTap: () => _showAssessmentInfo('BOT-2'),
        ),
        _AssessmentCard(
          name: 'GMFM',
          description: 'Gross Motor Function Measure',
          icon: Icons.directions_walk,
          onTap: () => _showAssessmentInfo('GMFM'),
        ),
      ],
    );
  }

  void _showAssessmentInfo(String assessmentName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Avaliação $assessmentName'),
        content: Text(
          'Em breve: integração completa com o protocolo $assessmentName para registro e acompanhamento dos resultados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _generatePdfReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Gerando relatório PDF... (em desenvolvimento)'),
        backgroundColor: AppTheme.infoColor,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTheme.headingMedium.copyWith(color: color),
            ),
            Text(label, style: AppTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTheme.bodySmall),
      ],
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  final String name;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const _AssessmentCard({
    required this.name,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
          child: Icon(icon, color: AppTheme.primaryColor),
        ),
        title: Text(name, style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
        subtitle: Text(description, style: AppTheme.bodySmall),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
