import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../services/database_service.dart';
import '../../utils/app_theme.dart';
import '../sessions/session_form_screen.dart';
import 'patient_form_screen.dart';

class PatientDetailScreen extends StatefulWidget {
  final Patient patient;

  const PatientDetailScreen({super.key, required this.patient});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late Patient _patient;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _patient = widget.patient;
    _loadData();
  }

  void _loadData() {
    context.read<SessionProvider>().loadSessionsForPatient(_patient.id);
    context.read<FamilyRecordProvider>().loadRecordsForPatient(_patient.id);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_patient.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _editPatient(context),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                _deletePatient(context);
              } else if (value == 'share_code') {
                _showFamilyCode(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'share_code',
                child: Row(
                  children: [
                    Icon(Icons.share, color: AppTheme.primaryColor),
                    SizedBox(width: 8),
                    Text('Código da Família'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: AppTheme.errorColor),
                    SizedBox(width: 8),
                    Text('Excluir Paciente'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.person), text: 'Perfil'),
            Tab(icon: Icon(Icons.event_note), text: 'Sessões'),
            Tab(icon: Icon(Icons.family_restroom), text: 'Família'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProfileTab(),
          _buildSessionsTab(),
          _buildFamilyTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _startNewSession(context),
        icon: const Icon(Icons.play_arrow),
        label: const Text('Nova Sessão'),
      ),
    );
  }

  Widget _buildProfileTab() {
    final stats = DatabaseService.getPatientStats(_patient.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppTheme.primaryLight,
                    child: Text(
                      _patient.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_patient.name, style: AppTheme.headingMedium),
                        const SizedBox(height: 4),
                        Text(
                          _patient.ageFormatted,
                          style: AppTheme.bodyLarge.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        if (_patient.diagnosis != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            _patient.diagnosis!,
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Estatísticas
          Text('Estatísticas', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Sessões',
                  '${stats['totalSessions']}',
                  Icons.event_note,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Atividades',
                  '${stats['totalActivities']}',
                  Icons.check_circle,
                  AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Independência',
                  '${(stats['independenceRate'] as double).toStringAsFixed(0)}%',
                  Icons.star,
                  AppTheme.warningColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Crises',
                  '${stats['crisisCount']}',
                  Icons.warning,
                  AppTheme.errorColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Objetivos terapêuticos
          Text('Objetivos Terapêuticos', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          if (_patient.therapeuticGoals.isEmpty)
            Text(
              'Nenhum objetivo definido',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _patient.therapeuticGoals.map((goal) {
                final therapeuticGoal = TherapeuticGoal.values.firstWhere(
                  (g) => g.label == goal,
                  orElse: () => TherapeuticGoal.fineMotor,
                );
                return Chip(
                  avatar: Text(therapeuticGoal.icon),
                  label: Text(goal),
                  backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                );
              }).toList(),
            ),

          if (_patient.notes != null && _patient.notes!.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Observações', style: AppTheme.headingSmall),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(_patient.notes!, style: AppTheme.bodyMedium),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value, style: AppTheme.headingMedium.copyWith(color: color)),
            Text(label, style: AppTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildSessionsTab() {
    final sessionProvider = context.watch<SessionProvider>();
    final sessions = sessionProvider.getSessionsForPatient(_patient.id);

    if (sessions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_note_outlined, size: 80, color: AppTheme.textHint),
            const SizedBox(height: 16),
            Text(
              'Nenhuma sessão registrada',
              style: AppTheme.headingSmall.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Toque em "Nova Sessão" para começar',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sessions.length,
      itemBuilder: (context, index) {
        final session = sessions[index];
        return _SessionCard(session: session, patient: _patient);
      },
    );
  }

  Widget _buildFamilyTab() {
    final familyProvider = context.watch<FamilyRecordProvider>();
    final records = familyProvider.records
        .where((r) => r.patientId == _patient.id)
        .toList();

    return Column(
      children: [
        // Código da família
        Card(
          margin: const EdgeInsets.all(16),
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.vpn_key, color: AppTheme.primaryColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Código de Acesso da Família',
                          style: AppTheme.bodySmall),
                      Text(
                        _patient.familyAccessCode ?? 'N/A',
                        style: AppTheme.headingSmall.copyWith(
                          color: AppTheme.primaryColor,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy, color: AppTheme.primaryColor),
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: _patient.familyAccessCode ?? ''),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Código copiado!')),
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // Lista de registros
        Expanded(
          child: records.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.family_restroom,
                          size: 80, color: AppTheme.textHint),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhum registro da família',
                        style: AppTheme.headingSmall
                            .copyWith(color: AppTheme.textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Compartilhe o código acima com a família',
                        style:
                            AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final record = records[index];
                    return _FamilyRecordCard(
                      record: record,
                      onMarkViewed: () {
                        familyProvider.markAsViewed(record.id);
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _editPatient(BuildContext context) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PatientFormScreen(patient: _patient),
      ),
    );
    if (result != null && mounted) {
      // Reload patient data
      final updatedPatient = DatabaseService.getPatient(_patient.id);
      if (updatedPatient != null) {
        setState(() => _patient = updatedPatient);
      }
    }
  }

  void _deletePatient(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Paciente'),
        content: Text(
          'Tem certeza que deseja excluir ${_patient.name}?\n\nTodas as sessões e registros serão perdidos.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<PatientProvider>().deletePatient(_patient.id);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to list
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  void _showFamilyCode(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.family_restroom, color: AppTheme.primaryColor),
            SizedBox(width: 8),
            Text('Código da Família'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Compartilhe este código com a família do paciente para que possam registrar atividades e eventos em casa:',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SelectableText(
                _patient.familyAccessCode ?? 'N/A',
                style: AppTheme.headingLarge.copyWith(
                  color: AppTheme.primaryColor,
                  letterSpacing: 4,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Clipboard.setData(
                ClipboardData(text: _patient.familyAccessCode ?? ''),
              );
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Código copiado!')),
              );
            },
            icon: const Icon(Icons.copy),
            label: const Text('Copiar'),
          ),
        ],
      ),
    );
  }

  void _startNewSession(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SessionFormScreen(patient: _patient),
      ),
    ).then((_) => _loadData());
  }
}

class _SessionCard extends StatelessWidget {
  final TherapySession session;
  final Patient patient;

  const _SessionCard({required this.session, required this.patient});

  @override
  Widget build(BuildContext context) {
    final counts = session.assistanceLevelCounts;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SessionFormScreen(
                patient: patient,
                session: session,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    session.isCompleted
                        ? Icons.check_circle
                        : Icons.pending,
                    color: session.isCompleted
                        ? AppTheme.successColor
                        : AppTheme.warningColor,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${session.sessionDate.day.toString().padLeft(2, '0')}/${session.sessionDate.month.toString().padLeft(2, '0')}/${session.sessionDate.year}',
                    style: AppTheme.headingSmall,
                  ),
                  const Spacer(),
                  Text(
                    '${session.activities.length} atividades',
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Níveis de ajuda
              Row(
                children: [
                  _buildLevelChip(
                    'IND',
                    counts[AssistanceLevel.independent] ?? 0,
                    AppTheme.independentColor,
                  ),
                  const SizedBox(width: 8),
                  _buildLevelChip(
                    'VER',
                    counts[AssistanceLevel.verbal] ?? 0,
                    AppTheme.verbalColor,
                  ),
                  const SizedBox(width: 8),
                  _buildLevelChip(
                    'FIS',
                    counts[AssistanceLevel.physical] ?? 0,
                    AppTheme.physicalColor,
                  ),
                ],
              ),
              if (session.generalNotes != null &&
                  session.generalNotes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  session.generalNotes!,
                  style: AppTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelChip(String label, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _FamilyRecordCard extends StatelessWidget {
  final FamilyRecord record;
  final VoidCallback onMarkViewed;

  const _FamilyRecordCard({
    required this.record,
    required this.onMarkViewed,
  });

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse('0xFF${record.type.color}'));

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(record.type.icon, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(record.type.label, style: AppTheme.headingSmall),
                      Text(
                        '${record.recordDate.day.toString().padLeft(2, '0')}/${record.recordDate.month.toString().padLeft(2, '0')}/${record.recordDate.year}',
                        style: AppTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (!record.viewedByTherapist)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.errorColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'NOVO',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(record.description, style: AppTheme.bodyMedium),
            if (record.intensity != null) ...[
              const SizedBox(height: 8),
              Text(
                'Intensidade: ${record.intensity!.label}',
                style: AppTheme.bodySmall.copyWith(color: color),
              ),
            ],
            if (record.trigger != null) ...[
              const SizedBox(height: 4),
              Text(
                'Gatilho: ${record.trigger}',
                style: AppTheme.bodySmall,
              ),
            ],
            if (!record.viewedByTherapist) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onMarkViewed,
                  icon: const Icon(Icons.check),
                  label: const Text('Marcar como visto'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
