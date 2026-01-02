import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_theme.dart';

class FamilyPortalScreen extends StatefulWidget {
  const FamilyPortalScreen({super.key});

  @override
  State<FamilyPortalScreen> createState() => _FamilyPortalScreenState();
}

class _FamilyPortalScreenState extends State<FamilyPortalScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appProvider = context.read<AppProvider>();
      if (appProvider.familyPatient != null) {
        context.read<FamilyRecordProvider>().loadRecordsForPatient(
              appProvider.familyPatient!.id,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    final patient = appProvider.familyPatient;

    if (patient == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portal da Família'),
        leading: IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Sair'),
                content: const Text('Deseja sair do Portal da Família?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancelar'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      context.read<AppProvider>().familyLogout();
                      Navigator.pop(context);
                    },
                    child: const Text('Sair'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      body: Column(
        children: [
          // Header com info do paciente
          _buildPatientHeader(patient),
          // Ações rápidas
          _buildQuickActions(context, patient),
          // Lista de registros
          Expanded(child: _buildRecordsList(context, patient)),
        ],
      ),
    );
  }

  Widget _buildPatientHeader(Patient patient) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Text(
              patient.name[0].toUpperCase(),
              style: const TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  patient.ageFormatted,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.family_restroom, color: Colors.white, size: 40),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, Patient patient) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Registrar', style: AppTheme.headingSmall),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _QuickActionButton(
                  icon: Icons.check_circle,
                  label: 'Atividade\nRealizada',
                  color: AppTheme.activityDoneColor,
                  onTap: () => _showRecordDialog(
                    context,
                    patient,
                    FamilyRecordType.activityDone,
                  ),
                ),
                const SizedBox(width: 12),
                _QuickActionButton(
                  icon: Icons.warning,
                  label: 'Crise',
                  color: AppTheme.crisisColor,
                  onTap: () => _showRecordDialog(
                    context,
                    patient,
                    FamilyRecordType.crisis,
                  ),
                ),
                const SizedBox(width: 12),
                _QuickActionButton(
                  icon: Icons.hearing,
                  label: 'Problema\nSensorial',
                  color: AppTheme.sensoryIssueColor,
                  onTap: () => _showRecordDialog(
                    context,
                    patient,
                    FamilyRecordType.sensoryIssue,
                  ),
                ),
                const SizedBox(width: 12),
                _QuickActionButton(
                  icon: Icons.star,
                  label: 'Marco',
                  color: AppTheme.milestoneColor,
                  onTap: () => _showRecordDialog(
                    context,
                    patient,
                    FamilyRecordType.milestone,
                  ),
                ),
                const SizedBox(width: 12),
                _QuickActionButton(
                  icon: Icons.note_add,
                  label: 'Observação',
                  color: AppTheme.behaviorNoteColor,
                  onTap: () => _showRecordDialog(
                    context,
                    patient,
                    FamilyRecordType.behaviorNote,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsList(BuildContext context, Patient patient) {
    final recordProvider = context.watch<FamilyRecordProvider>();
    final records = recordProvider.records;

    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: AppTheme.textHint),
            const SizedBox(height: 16),
            Text(
              'Nenhum registro ainda',
              style: AppTheme.headingSmall.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Use os botões acima para registrar',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        final color = Color(int.parse('0xFF${record.type.color}'));

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(record.type.icon, style: const TextStyle(fontSize: 20)),
            ),
            title: Text(record.type.label),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(
                  '${record.recordDate.day.toString().padLeft(2, '0')}/${record.recordDate.month.toString().padLeft(2, '0')}/${record.recordDate.year}',
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
            trailing: record.viewedByTherapist
                ? const Icon(Icons.check_circle, color: AppTheme.successColor)
                : const Icon(Icons.schedule, color: AppTheme.warningColor),
            isThreeLine: true,
          ),
        );
      },
    );
  }

  void _showRecordDialog(
    BuildContext context,
    Patient patient,
    FamilyRecordType type,
  ) {
    final descController = TextEditingController();
    final triggerController = TextEditingController();
    final durationController = TextEditingController();
    final interventionController = TextEditingController();
    EventIntensity? intensity;
    DateTime recordDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Text(type.icon, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Text('Registrar ${type.label}', style: AppTheme.headingSmall),
                  ],
                ),
                const SizedBox(height: 20),

                // Data
                InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: recordDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 30)),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      setModalState(() => recordDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Data',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      '${recordDate.day.toString().padLeft(2, '0')}/${recordDate.month.toString().padLeft(2, '0')}/${recordDate.year}',
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Descrição
                TextField(
                  controller: descController,
                  decoration: InputDecoration(
                    labelText: 'O que aconteceu?',
                    hintText: type == FamilyRecordType.activityDone
                        ? 'Ex: Conseguiu abotoar a camisa sozinho'
                        : type == FamilyRecordType.crisis
                            ? 'Descreva a crise'
                            : 'Descreva o ocorrido',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // Campos específicos para crises e problemas sensoriais
                if (type == FamilyRecordType.crisis ||
                    type == FamilyRecordType.sensoryIssue) ...[
                  // Intensidade
                  Text('Intensidade:', style: AppTheme.labelStyle),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: EventIntensity.values.map((level) {
                      return ChoiceChip(
                        label: Text(level.label),
                        selected: intensity == level,
                        onSelected: (selected) {
                          setModalState(() => intensity = selected ? level : null);
                        },
                        selectedColor: level == EventIntensity.high
                            ? AppTheme.errorColor.withValues(alpha: 0.3)
                            : level == EventIntensity.medium
                                ? AppTheme.warningColor.withValues(alpha: 0.3)
                                : AppTheme.successColor.withValues(alpha: 0.3),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Gatilho
                  TextField(
                    controller: triggerController,
                    decoration: const InputDecoration(
                      labelText: 'O que causou? (gatilho)',
                      hintText: 'Ex: Barulho alto, mudança de rotina...',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Duração
                  TextField(
                    controller: durationController,
                    decoration: const InputDecoration(
                      labelText: 'Quanto tempo durou?',
                      hintText: 'Ex: 10 minutos, 1 hora...',
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Intervenção
                  TextField(
                    controller: interventionController,
                    decoration: const InputDecoration(
                      labelText: 'O que foi feito para ajudar?',
                      hintText: 'Ex: Ambiente calmo, abraço, música...',
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),
                ],

                // Botões
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (descController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Descreva o que aconteceu'),
                                backgroundColor: AppTheme.errorColor,
                              ),
                            );
                            return;
                          }

                          final record = FamilyRecord(
                            id: const Uuid().v4(),
                            patientId: patient.id,
                            type: type,
                            recordDate: recordDate,
                            description: descController.text.trim(),
                            intensity: intensity,
                            trigger: triggerController.text.trim().isEmpty
                                ? null
                                : triggerController.text.trim(),
                            duration: durationController.text.trim().isEmpty
                                ? null
                                : durationController.text.trim(),
                            intervention: interventionController.text.trim().isEmpty
                                ? null
                                : interventionController.text.trim(),
                          );

                          await context.read<FamilyRecordProvider>().addRecord(record);

                          if (context.mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${type.label} registrado!'),
                                backgroundColor: AppTheme.successColor,
                              ),
                            );
                          }
                        },
                        child: const Text('Salvar'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 90,
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
