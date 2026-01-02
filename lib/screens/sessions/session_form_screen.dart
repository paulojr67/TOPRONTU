import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_theme.dart';

class SessionFormScreen extends StatefulWidget {
  final Patient patient;
  final TherapySession? session;

  const SessionFormScreen({
    super.key,
    required this.patient,
    this.session,
  });

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  late List<SessionActivity> _activities;
  late TextEditingController _notesController;
  late TextEditingController _behaviorController;
  late TextEditingController _recommendationsController;
  DateTime _sessionDate = DateTime.now();
  bool _isLoading = false;

  bool get isEditing => widget.session != null;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.session?.generalNotes ?? '');
    _behaviorController = TextEditingController(text: widget.session?.behavior ?? '');
    _recommendationsController = TextEditingController(text: widget.session?.recommendations ?? '');
    
    if (widget.session != null) {
      _activities = List.from(widget.session!.activities);
      _sessionDate = widget.session!.sessionDate;
    } else {
      _activities = [];
      _loadSuggestedActivities();
    }
  }

  void _loadSuggestedActivities() {
    final suggestions = ActivityTemplatesDatabase.suggestForPatient(
      therapeuticGoals: widget.patient.therapeuticGoals,
      ageInMonths: widget.patient.ageInMonths,
    );

    // Pega as primeiras 5 sugestões
    for (var i = 0; i < suggestions.length && i < 5; i++) {
      final template = suggestions[i];
      _activities.add(SessionActivity(
        id: const Uuid().v4(),
        activityName: template.name,
        goal: template.goal,
      ));
    }
    setState(() {});
  }

  @override
  void dispose() {
    _notesController.dispose();
    _behaviorController.dispose();
    _recommendationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Sessão' : 'Nova Sessão'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSession,
            ),
        ],
      ),
      body: Column(
        children: [
          // Header com info do paciente
          _buildPatientHeader(),
          // Conteúdo
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Data da sessão
                _buildDateSelector(),
                const SizedBox(height: 24),

                // Atividades
                _buildActivitiesSection(),
                const SizedBox(height: 24),

                // Observações
                _buildNotesSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _saveSession,
        icon: _isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : const Icon(Icons.save),
        label: Text(_isLoading ? 'Salvando...' : 'Salvar Sessão'),
      ),
    );
  }

  Widget _buildPatientHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppTheme.primaryColor.withValues(alpha: 0.1),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.primaryColor,
            child: Text(
              widget.patient.name[0].toUpperCase(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.patient.name, style: AppTheme.headingSmall),
                Text(
                  widget.patient.ageFormatted,
                  style: AppTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return InkWell(
      onTap: _selectDate,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Data da Sessão',
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Text(
          '${_sessionDate.day.toString().padLeft(2, '0')}/${_sessionDate.month.toString().padLeft(2, '0')}/${_sessionDate.year}',
        ),
      ),
    );
  }

  Widget _buildActivitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Atividades', style: AppTheme.headingSmall),
            Row(
              children: [
                TextButton.icon(
                  onPressed: _showAddActivityDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Adicionar'),
                ),
                TextButton.icon(
                  onPressed: _showSuggestionsDialog,
                  icon: const Icon(Icons.lightbulb_outline),
                  label: const Text('Sugerir'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_activities.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.assignment_outlined,
                        size: 48, color: AppTheme.textHint),
                    const SizedBox(height: 8),
                    Text(
                      'Nenhuma atividade adicionada',
                      style: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...List.generate(_activities.length, (index) {
            return _ActivityCard(
              activity: _activities[index],
              onUpdate: (activity) {
                setState(() => _activities[index] = activity);
              },
              onDelete: () {
                setState(() => _activities.removeAt(index));
              },
            );
          }),
      ],
    );
  }

  Widget _buildNotesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Observações', style: AppTheme.headingSmall),
        const SizedBox(height: 12),
        TextFormField(
          controller: _behaviorController,
          decoration: const InputDecoration(
            labelText: 'Comportamento durante a sessão',
            prefixIcon: Icon(Icons.mood),
            alignLabelWithHint: true,
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _notesController,
          decoration: const InputDecoration(
            labelText: 'Observações gerais',
            prefixIcon: Icon(Icons.notes),
            alignLabelWithHint: true,
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _recommendationsController,
          decoration: const InputDecoration(
            labelText: 'Recomendações para próxima sessão',
            prefixIcon: Icon(Icons.recommend),
            alignLabelWithHint: true,
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sessionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _sessionDate = picked);
    }
  }

  void _showAddActivityDialog() {
    final nameController = TextEditingController();
    TherapeuticGoal? selectedGoal;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Adicionar Atividade'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nome da atividade',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TherapeuticGoal>(
                value: selectedGoal,
                decoration: const InputDecoration(
                  labelText: 'Objetivo terapêutico',
                ),
                items: TherapeuticGoal.values.map((goal) {
                  return DropdownMenuItem(
                    value: goal,
                    child: Text('${goal.icon} ${goal.label}'),
                  );
                }).toList(),
                onChanged: (value) {
                  setDialogState(() => selectedGoal = value);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty && selectedGoal != null) {
                  setState(() {
                    _activities.add(SessionActivity(
                      id: const Uuid().v4(),
                      activityName: nameController.text,
                      goal: selectedGoal!,
                    ));
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Adicionar'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuggestionsDialog() {
    final suggestions = ActivityTemplatesDatabase.suggestForPatient(
      therapeuticGoals: widget.patient.therapeuticGoals,
      ageInMonths: widget.patient.ageInMonths,
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sugestões de Atividades'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: suggestions.length,
            itemBuilder: (context, index) {
              final template = suggestions[index];
              final alreadyAdded = _activities.any(
                (a) => a.activityName == template.name,
              );

              return ListTile(
                leading: Text(template.goal.icon, style: const TextStyle(fontSize: 24)),
                title: Text(template.name),
                subtitle: Text(template.goal.label),
                trailing: alreadyAdded
                    ? const Icon(Icons.check, color: AppTheme.successColor)
                    : IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () {
                          setState(() {
                            _activities.add(SessionActivity(
                              id: const Uuid().v4(),
                              activityName: template.name,
                              goal: template.goal,
                            ));
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${template.name} adicionada'),
                            ),
                          );
                        },
                      ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveSession() async {
    if (_activities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione pelo menos uma atividade'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final session = TherapySession(
        id: widget.session?.id ?? const Uuid().v4(),
        patientId: widget.patient.id,
        sessionDate: _sessionDate,
        activities: _activities,
        generalNotes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        behavior: _behaviorController.text.trim().isEmpty
            ? null
            : _behaviorController.text.trim(),
        recommendations: _recommendationsController.text.trim().isEmpty
            ? null
            : _recommendationsController.text.trim(),
        isCompleted: _activities.every((a) => a.completed),
        createdAt: widget.session?.createdAt,
      );

      await context.read<SessionProvider>().addSession(session);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sessão salva com sucesso!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _deleteSession() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Sessão'),
        content: const Text('Tem certeza que deseja excluir esta sessão?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context
                  .read<SessionProvider>()
                  .deleteSession(widget.session!.id);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back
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
}

class _ActivityCard extends StatelessWidget {
  final SessionActivity activity;
  final Function(SessionActivity) onUpdate;
  final VoidCallback onDelete;

  const _ActivityCard({
    required this.activity,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Checkbox
                Checkbox(
                  value: activity.completed,
                  onChanged: (value) {
                    final updated = SessionActivity(
                      id: activity.id,
                      activityName: activity.activityName,
                      goal: activity.goal,
                      completed: value ?? false,
                      assistanceLevel: activity.assistanceLevel,
                      notes: activity.notes,
                      completedAt: value == true ? DateTime.now() : null,
                    );
                    onUpdate(updated);
                  },
                  activeColor: AppTheme.successColor,
                ),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.activityName,
                        style: AppTheme.bodyLarge.copyWith(
                          decoration: activity.completed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Row(
                        children: [
                          Text(activity.goal.icon),
                          const SizedBox(width: 4),
                          Text(
                            activity.goal.label,
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppTheme.errorColor),
                  onPressed: onDelete,
                ),
              ],
            ),
            if (activity.completed) ...[
              const Divider(),
              const SizedBox(height: 8),
              Text('Nível de ajuda:', style: AppTheme.labelStyle),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: AssistanceLevel.values.map((level) {
                  final isSelected = activity.assistanceLevel == level;
                  final color = Color(int.parse('0xFF${level.color}'));

                  return ChoiceChip(
                    label: Text(level.label),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        final updated = SessionActivity(
                          id: activity.id,
                          activityName: activity.activityName,
                          goal: activity.goal,
                          completed: activity.completed,
                          assistanceLevel: level,
                          notes: activity.notes,
                          completedAt: activity.completedAt,
                        );
                        onUpdate(updated);
                      }
                    },
                    selectedColor: color.withValues(alpha: 0.3),
                    labelStyle: TextStyle(
                      color: isSelected ? color : AppTheme.textPrimary,
                      fontWeight: isSelected ? FontWeight.bold : null,
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
