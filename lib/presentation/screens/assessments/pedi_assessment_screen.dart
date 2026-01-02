/// Tela de Avaliação PEDI
/// Com paginação por domínio e widgets de alta produtividade

import 'package:flutter/material.dart';
import '../../../domain/entities/pedi_assessment.dart';
import '../../../domain/enums/assessment_enums.dart';
import '../../../application/services/pedi_scoring_service.dart';
import '../../widgets/binary_skill_tile.dart';
import '../../widgets/assistance_slider.dart';

class PediAssessmentScreen extends StatefulWidget {
  final String patientId;
  final String patientName;
  final String evaluatorName;
  final String informantName;
  final PediAssessment? existingAssessment;

  const PediAssessmentScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    required this.evaluatorName,
    required this.informantName,
    this.existingAssessment,
  });

  @override
  State<PediAssessmentScreen> createState() => _PediAssessmentScreenState();
}

class _PediAssessmentScreenState extends State<PediAssessmentScreen>
    with TickerProviderStateMixin {
  late TabController _mainTabController;
  late TabController _part1TabController;
  late TabController _part2TabController;
  
  late PediAssessment _assessment;
  bool _isLoading = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _mainTabController = TabController(length: 3, vsync: this);
    _part1TabController = TabController(length: 3, vsync: this);
    _part2TabController = TabController(length: 3, vsync: this);
    
    _initializeAssessment();
  }

  void _initializeAssessment() {
    if (widget.existingAssessment != null) {
      _assessment = widget.existingAssessment!;
    } else {
      _assessment = PediItemsTemplate.createBlankAssessment(
        patientId: widget.patientId,
        evaluatorName: widget.evaluatorName,
        informantName: widget.informantName,
      );
    }
  }

  @override
  void dispose() {
    _mainTabController.dispose();
    _part1TabController.dispose();
    _part2TabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: _buildAppBar(),
        body: Column(
          children: [
            // Progresso geral
            _buildOverallProgress(),
            
            // Tabs principais
            _buildMainTabs(),
            
            // Conteúdo
            Expanded(
              child: TabBarView(
                controller: _mainTabController,
                children: [
                  _buildPart1Content(),
                  _buildPart2Content(),
                  _buildPart3Content(),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomBar(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF0D7377),
      foregroundColor: Colors.white,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Avaliação PEDI',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Text(
            widget.patientName,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
      actions: [
        if (_hasChanges)
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Salvar',
            onPressed: _saveAssessment,
          ),
        IconButton(
          icon: const Icon(Icons.info_outline),
          tooltip: 'Informações',
          onPressed: _showInfoDialog,
        ),
      ],
    );
  }

  Widget _buildOverallProgress() {
    final progress = _assessment.overallProgress;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Progresso da Avaliação',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D7377),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: progress == 1.0
                      ? Colors.green.withValues(alpha: 0.1)
                      : const Color(0xFF0D7377).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: progress == 1.0 ? Colors.green : const Color(0xFF0D7377),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(
                progress == 1.0 ? Colors.green : const Color(0xFF0D7377),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainTabs() {
    return Container(
      color: const Color(0xFF0D7377),
      child: TabBar(
        controller: _mainTabController,
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        tabs: const [
          Tab(text: 'Parte 1\nHabilidades'),
          Tab(text: 'Parte 2\nAssistência'),
          Tab(text: 'Parte 3\nAmbiente'),
        ],
      ),
    );
  }

  Widget _buildPart1Content() {
    return Column(
      children: [
        // Tabs de domínios
        Container(
          color: Colors.grey.shade100,
          child: TabBar(
            controller: _part1TabController,
            labelColor: const Color(0xFF0D7377),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFF0D7377),
            tabs: PediDomain.values.map((domain) {
              final domainData = _assessment.functionalSkills
                  .firstWhere((d) => d.domainIndex == domain.index);
              final progress = domainData.progress;
              
              return Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(domain.label),
                    if (progress > 0) ...[
                      const SizedBox(width: 4),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: progress == 1.0 ? Colors.green : Colors.orange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        
        // Conteúdo do domínio
        Expanded(
          child: TabBarView(
            controller: _part1TabController,
            children: PediDomain.values.map((domain) {
              return _buildFunctionalSkillsDomain(domain.index);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFunctionalSkillsDomain(int domainIndex) {
    final domainData = _assessment.functionalSkills
        .firstWhere((d) => d.domainIndex == domainIndex);
    
    final capableCount = domainData.items
        .where((item) => item.isCapable == true)
        .length;

    return FunctionalSkillsList(
      domainTitle: domainData.domainName,
      totalItems: domainData.items.length,
      evaluatedItems: domainData.evaluatedCount,
      capableCount: capableCount,
      onMarkAllCapable: () => _markAllItems(domainIndex, true),
      onMarkAllIncapable: () => _markAllItems(domainIndex, false),
      onClearAll: () => _clearAllItems(domainIndex),
      children: domainData.items.map((item) {
        return BinarySkillTile(
          key: ValueKey(item.id),
          itemNumber: item.itemNumber,
          description: item.description,
          isCapable: item.isCapable,
          onChanged: (value) => _updateFunctionalSkillItem(domainIndex, item.id, value),
        );
      }).toList(),
    );
  }

  Widget _buildPart2Content() {
    return Column(
      children: [
        // Tabs de domínios
        Container(
          color: Colors.grey.shade100,
          child: TabBar(
            controller: _part2TabController,
            labelColor: const Color(0xFF0D7377),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFF0D7377),
            tabs: PediDomain.values.map((domain) {
              final domainData = _assessment.caregiverAssistance
                  .firstWhere((d) => d.domainIndex == domain.index);
              final progress = domainData.progress;
              
              return Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(domain.label),
                    if (progress > 0) ...[
                      const SizedBox(width: 4),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: progress == 1.0 ? Colors.green : Colors.orange,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        
        // Legenda
        const AssistanceScaleLegend(),
        
        // Conteúdo do domínio
        Expanded(
          child: TabBarView(
            controller: _part2TabController,
            children: PediDomain.values.map((domain) {
              return _buildCaregiverAssistanceDomain(domain.index);
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildCaregiverAssistanceDomain(int domainIndex) {
    final domainData = _assessment.caregiverAssistance
        .firstWhere((d) => d.domainIndex == domainIndex);

    return CaregiverAssistanceList(
      domainTitle: domainData.domainName,
      totalItems: domainData.items.length,
      evaluatedItems: domainData.evaluatedCount,
      averageAssistance: domainData.averageAssistance,
      children: domainData.items.map((item) {
        return AssistanceSlider(
          key: ValueKey(item.id),
          itemNumber: item.itemNumber,
          activityDescription: item.activityDescription,
          currentLevel: item.assistanceLevel,
          onChanged: (value) => _updateCaregiverAssistanceItem(
            domainIndex,
            item.id,
            value,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPart3Content() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Modificações do Ambiente',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D7377),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Indique o nível de modificação ambiental necessária para cada área.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          
          ...PediDomain.values.map((domain) {
            return _buildEnvironmentModificationCard(domain);
          }),
        ],
      ),
    );
  }

  Widget _buildEnvironmentModificationCard(PediDomain domain) {
    final existingMod = _assessment.environmentModifications
        .where((m) => m.domainIndex == domain.index)
        .firstOrNull;
    
    final currentModIndex = existingMod?.modificationIndex ?? 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              domain.label,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D7377),
              ),
            ),
            const SizedBox(height: 12),
            
            ...EnvironmentModification.values.asMap().entries.map((entry) {
              final index = entry.key;
              final mod = entry.value;
              final isSelected = currentModIndex == index;
              
              return RadioListTile<int>(
                value: index,
                groupValue: currentModIndex,
                onChanged: (value) => _updateEnvironmentModification(
                  domain.index,
                  value!,
                ),
                title: Text(
                  mod.label,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? const Color(0xFF0D7377) : Colors.black87,
                  ),
                ),
                subtitle: Text(
                  mod.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                activeColor: const Color(0xFF0D7377),
                contentPadding: EdgeInsets.zero,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Botão anterior
            if (_mainTabController.index > 0)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _goToPreviousPart,
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Anterior'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF0D7377),
                    side: const BorderSide(color: Color(0xFF0D7377)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              )
            else
              Expanded(child: Container()),
            
            const SizedBox(width: 16),
            
            // Botão próximo/concluir
            Expanded(
              child: _mainTabController.index < 2
                  ? ElevatedButton.icon(
                      onPressed: _goToNextPart,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Próximo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D7377),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    )
                  : ElevatedButton.icon(
                      onPressed: _assessment.isComplete ? _finishAssessment : null,
                      icon: const Icon(Icons.check),
                      label: const Text('Concluir'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // Métodos de Atualização
  // ============================================================================

  void _updateFunctionalSkillItem(int domainIndex, String itemId, bool? value) {
    setState(() {
      final updatedSkills = _assessment.functionalSkills.map((domain) {
        if (domain.domainIndex == domainIndex) {
          final updatedItems = domain.items.map((item) {
            if (item.id == itemId) {
              return item.copyWith(isCapable: value);
            }
            return item;
          }).toList();
          return domain.copyWith(items: updatedItems);
        }
        return domain;
      }).toList();

      _assessment = _assessment.copyWith(functionalSkills: updatedSkills);
      _hasChanges = true;
    });
  }

  void _updateCaregiverAssistanceItem(int domainIndex, String itemId, int value) {
    setState(() {
      final updatedAssistance = _assessment.caregiverAssistance.map((domain) {
        if (domain.domainIndex == domainIndex) {
          final updatedItems = domain.items.map((item) {
            if (item.id == itemId) {
              return item.copyWith(assistanceLevel: value);
            }
            return item;
          }).toList();
          return CaregiverAssistanceDomain(
            domainIndex: domain.domainIndex,
            items: updatedItems,
          );
        }
        return domain;
      }).toList();

      _assessment = _assessment.copyWith(caregiverAssistance: updatedAssistance);
      _hasChanges = true;
    });
  }

  void _updateEnvironmentModification(int domainIndex, int modIndex) {
    setState(() {
      final updatedMods = _assessment.environmentModifications
          .where((m) => m.domainIndex != domainIndex)
          .toList();
      
      updatedMods.add(EnvironmentModificationItem(
        id: 'env_$domainIndex',
        areaDescription: PediDomain.values[domainIndex].label,
        domainIndex: domainIndex,
        modificationIndex: modIndex,
      ));

      _assessment = _assessment.copyWith(environmentModifications: updatedMods);
      _hasChanges = true;
    });
  }

  void _markAllItems(int domainIndex, bool value) {
    setState(() {
      final updatedSkills = _assessment.functionalSkills.map((domain) {
        if (domain.domainIndex == domainIndex) {
          final updatedItems = domain.items.map((item) {
            return item.copyWith(isCapable: value);
          }).toList();
          return domain.copyWith(items: updatedItems);
        }
        return domain;
      }).toList();

      _assessment = _assessment.copyWith(functionalSkills: updatedSkills);
      _hasChanges = true;
    });
  }

  void _clearAllItems(int domainIndex) {
    setState(() {
      final updatedSkills = _assessment.functionalSkills.map((domain) {
        if (domain.domainIndex == domainIndex) {
          final updatedItems = domain.items.map((item) {
            return FunctionalSkillItem(
              id: item.id,
              description: item.description,
              domainIndex: item.domainIndex,
              itemNumber: item.itemNumber,
              isCapable: null,
            );
          }).toList();
          return domain.copyWith(items: updatedItems);
        }
        return domain;
      }).toList();

      _assessment = _assessment.copyWith(functionalSkills: updatedSkills);
      _hasChanges = true;
    });
  }

  // ============================================================================
  // Navegação
  // ============================================================================

  void _goToNextPart() {
    _mainTabController.animateTo(_mainTabController.index + 1);
  }

  void _goToPreviousPart() {
    _mainTabController.animateTo(_mainTabController.index - 1);
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Descartar alterações?'),
        content: const Text(
          'Você tem alterações não salvas. Deseja descartar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Descartar'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  void _saveAssessment() async {
    setState(() => _isLoading = true);

    try {
      // Salvar no banco de dados local (implementar com Hive)
      // await DatabaseService.savePediAssessment(_assessment);
      
      setState(() {
        _hasChanges = false;
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Avaliação salva com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _finishAssessment() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Concluir Avaliação'),
        content: const Text(
          'Deseja marcar esta avaliação como concluída? '
          'Você poderá visualizar os resultados após a conclusão.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('Concluir'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _assessment = _assessment.copyWith(
        statusIndex: AssessmentStatus.completed.index,
        completedAt: DateTime.now(),
      );
      
      _saveAssessment();
      
      // Navegar para tela de resultados
      // Navigator.of(context).pushReplacement(...)
    }
  }

  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sobre o PEDI'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pediatric Evaluation of Disability Inventory',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                'Parte 1 - Habilidades Funcionais\n'
                'Avalia a capacidade da criança de realizar atividades funcionais '
                '(0 = incapaz, 1 = capaz).',
              ),
              SizedBox(height: 8),
              Text(
                'Parte 2 - Assistência do Cuidador\n'
                'Avalia quanto de assistência o cuidador fornece '
                '(0 = total a 5 = independente).',
              ),
              SizedBox(height: 8),
              Text(
                'Parte 3 - Modificações do Ambiente\n'
                'Documenta modificações ambientais necessárias.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Fechar'),
          ),
        ],
      ),
    );
  }
}
