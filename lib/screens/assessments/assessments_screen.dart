/// Tela de Avaliações - Acesso às avaliações PEDI e Perfil Sensorial

import 'package:flutter/material.dart';
import '../../presentation/screens/assessments/pedi_assessment_screen.dart';
import '../../domain/enums/assessment_enums.dart';

class AssessmentsScreen extends StatelessWidget {
  const AssessmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D7377),
        foregroundColor: Colors.white,
        title: const Text('Avaliações'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho
            _buildHeader(),
            const SizedBox(height: 24),
            
            // Avaliações Funcionais
            _buildSectionTitle('Avaliações Funcionais'),
            const SizedBox(height: 12),
            _buildAssessmentCard(
              context,
              title: 'PEDI',
              subtitle: 'Pediatric Evaluation of Disability Inventory',
              description: 'Avaliação completa de habilidades funcionais, '
                  'assistência do cuidador e modificações ambientais.',
              icon: Icons.accessibility_new,
              color: Colors.blue,
              parts: [
                'Parte 1: Habilidades Funcionais (197 itens)',
                'Parte 2: Assistência do Cuidador (50 itens)',
                'Parte 3: Modificações do Ambiente',
              ],
              onTap: () => _openPediAssessment(context),
            ),
            const SizedBox(height: 16),
            
            // Avaliações Sensoriais
            _buildSectionTitle('Avaliações Sensoriais'),
            const SizedBox(height: 12),
            _buildAssessmentCard(
              context,
              title: 'Perfil Sensorial',
              subtitle: 'Perfil Sensorial de Dunn',
              description: 'Questionário para avaliar padrões de processamento '
                  'sensorial nos diferentes sistemas e quadrantes.',
              icon: Icons.sensors,
              color: Colors.purple,
              parts: [
                'Sistemas: Auditivo, Visual, Tátil, Vestibular, Proprioceptivo, Oral',
                'Quadrantes: Registro Baixo, Procura, Esquiva, Sensibilidade',
                'Contextos: Casa, Escola, Comunidade',
              ],
              onTap: () => _showSensoryAssessmentOptions(context),
            ),
            const SizedBox(height: 16),
            _buildAssessmentCard(
              context,
              title: 'SPM',
              subtitle: 'Sensory Processing Measure',
              description: 'Avaliação do processamento sensorial em diferentes '
                  'contextos e ambientes.',
              icon: Icons.psychology,
              color: Colors.teal,
              parts: [
                'Questionário para pais/cuidadores',
                'Questionário para escola',
                'Análise de integração sensorial',
              ],
              onTap: () => _showComingSoon(context, 'SPM'),
            ),
            const SizedBox(height: 24),
            
            // Avaliações Adicionais
            _buildSectionTitle('Outras Avaliações'),
            const SizedBox(height: 12),
            _buildAssessmentCard(
              context,
              title: 'Avaliação Personalizada',
              subtitle: 'Crie sua própria avaliação',
              description: 'Monte uma avaliação customizada com os itens '
                  'relevantes para seu paciente.',
              icon: Icons.edit_note,
              color: Colors.orange,
              parts: [
                'Selecione domínios e itens',
                'Defina escalas de pontuação',
                'Gere relatórios personalizados',
              ],
              onTap: () => _showComingSoon(context, 'Avaliação Personalizada'),
            ),
            const SizedBox(height: 32),
            
            // Insights Clínicos
            _buildInsightsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0D7377),
            const Color(0xFF0D7377).withValues(alpha: 0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.assessment, color: Colors.white, size: 48),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Centro de Avaliações',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'PEDI, Perfil Sensorial, SPM e mais',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF0D7377),
      ),
    );
  }

  Widget _buildAssessmentCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String description,
    required IconData icon,
    required Color color,
    required List<String> parts,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, 
                      color: Colors.grey.shade400, size: 20),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),
              ...parts.map((part) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.check_circle_outline, 
                        color: color, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        part,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInsightsSection(BuildContext context) {
    return Card(
      color: Colors.amber.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.amber.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber.shade700),
                const SizedBox(width: 8),
                Text(
                  'Insights Clínicos',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Complete avaliações PEDI e Perfil Sensorial para o mesmo paciente '
              'e obtenha insights clínicos automáticos que cruzam dados funcionais '
              'e sensoriais.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.amber.shade900,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFeatureChip(Icons.compare_arrows, 'Correlação PEDI x Sensorial'),
                _buildFeatureChip(Icons.psychology, 'Análise Comportamental'),
                _buildFeatureChip(Icons.recommend, 'Recomendações Automáticas'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureChip(IconData icon, String label) {
    return Chip(
      avatar: Icon(icon, size: 16, color: Colors.amber.shade700),
      label: Text(
        label,
        style: TextStyle(fontSize: 12, color: Colors.amber.shade900),
      ),
      backgroundColor: Colors.amber.shade100,
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  void _openPediAssessment(BuildContext context) {
    // Mostrar diálogo para selecionar paciente ou criar nova avaliação
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildPatientSelectionSheet(context),
    );
  }

  Widget _buildPatientSelectionSheet(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Nova Avaliação PEDI',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D7377),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Preencha as informações para iniciar a avaliação:',
                style: TextStyle(
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),
              
              // Formulário simples para demo
              _buildDemoForm(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDemoForm(BuildContext context) {
    final patientNameController = TextEditingController(text: 'Paciente Demo');
    final evaluatorController = TextEditingController(text: 'Terapeuta');
    final informantController = TextEditingController(text: 'Mãe');

    return Column(
      children: [
        TextField(
          controller: patientNameController,
          decoration: const InputDecoration(
            labelText: 'Nome do Paciente',
            prefixIcon: Icon(Icons.person),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: evaluatorController,
          decoration: const InputDecoration(
            labelText: 'Avaliador',
            prefixIcon: Icon(Icons.medical_services),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: informantController,
          decoration: const InputDecoration(
            labelText: 'Informante',
            prefixIcon: Icon(Icons.family_restroom),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PediAssessmentScreen(
                    patientId: 'demo_patient',
                    patientName: patientNameController.text,
                    evaluatorName: evaluatorController.text,
                    informantName: informantController.text,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Iniciar Avaliação PEDI'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D7377),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  void _showSensoryAssessmentOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Perfil Sensorial',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0D7377),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.home, color: Colors.blue),
              ),
              title: const Text('Contexto: Casa'),
              subtitle: const Text('Avaliação do ambiente doméstico'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.pop(context);
                _showComingSoon(context, 'Perfil Sensorial - Casa');
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.school, color: Colors.green),
              ),
              title: const Text('Contexto: Escola'),
              subtitle: const Text('Avaliação do ambiente escolar'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.pop(context);
                _showComingSoon(context, 'Perfil Sensorial - Escola');
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.compare, color: Colors.orange),
              ),
              title: const Text('Comparar Contextos'),
              subtitle: const Text('Análise Casa vs Escola'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.pop(context);
                _showComingSoon(context, 'Comparação de Contextos');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text('$feature - Em desenvolvimento'),
            ),
          ],
        ),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
