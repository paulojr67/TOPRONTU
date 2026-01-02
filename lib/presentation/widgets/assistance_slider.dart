/// AssistanceSlider - Slider para Assistência do Cuidador (PEDI Parte 2)
/// Escala 0-5 com labels dinâmicos

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/enums/assessment_enums.dart';

/// Slider para avaliação de assistência do cuidador
class AssistanceSlider extends StatefulWidget {
  final int itemNumber;
  final String activityDescription;
  final int? currentLevel;
  final ValueChanged<int> onChanged;
  final bool enabled;
  final bool compact;

  const AssistanceSlider({
    super.key,
    required this.itemNumber,
    required this.activityDescription,
    required this.currentLevel,
    required this.onChanged,
    this.enabled = true,
    this.compact = false,
  });

  @override
  State<AssistanceSlider> createState() => _AssistanceSliderState();
}

class _AssistanceSliderState extends State<AssistanceSlider> {
  late double _sliderValue;

  @override
  void initState() {
    super.initState();
    _sliderValue = (widget.currentLevel ?? 0).toDouble();
  }

  @override
  void didUpdateWidget(AssistanceSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentLevel != widget.currentLevel) {
      _sliderValue = (widget.currentLevel ?? 0).toDouble();
    }
  }

  Color _getLevelColor(int level) {
    switch (level) {
      case 0:
        return Colors.red.shade700;
      case 1:
        return Colors.red.shade400;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.amber;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  AssistanceLevel _getLevel(int value) {
    return AssistanceLevel.fromValue(value);
  }

  @override
  Widget build(BuildContext context) {
    final currentLevelInt = _sliderValue.round();
    final level = _getLevel(currentLevelInt);
    final color = _getLevelColor(currentLevelInt);

    if (widget.compact) {
      return _buildCompactLayout(level, color, currentLevelInt);
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.currentLevel != null 
              ? color.withValues(alpha: 0.5)
              : Colors.grey.shade300,
          width: widget.currentLevel != null ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D7377).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${widget.itemNumber}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0D7377),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.activityDescription,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: widget.enabled ? Colors.black87 : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Indicador de nível atual
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  _getLevelIcon(currentLevelInt),
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        level.description,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(
                      '$currentLevelInt',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Slider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: color,
                inactiveTrackColor: Colors.grey.shade300,
                thumbColor: color,
                overlayColor: color.withValues(alpha: 0.2),
                trackHeight: 6,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
                tickMarkShape: const RoundSliderTickMarkShape(tickMarkRadius: 3),
                activeTickMarkColor: Colors.white,
                inactiveTickMarkColor: Colors.grey.shade400,
              ),
              child: Slider(
                value: _sliderValue,
                min: 0,
                max: 5,
                divisions: 5,
                onChanged: widget.enabled
                    ? (value) {
                        setState(() {
                          _sliderValue = value;
                        });
                      }
                    : null,
                onChangeEnd: widget.enabled
                    ? (value) {
                        HapticFeedback.selectionClick();
                        widget.onChanged(value.round());
                      }
                    : null,
              ),
            ),
          ),

          // Labels da escala
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (index) {
                final isSelected = currentLevelInt == index;
                return GestureDetector(
                  onTap: widget.enabled
                      ? () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _sliderValue = index.toDouble();
                          });
                          widget.onChanged(index);
                        }
                      : null,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: isSelected ? 32 : 24,
                    height: isSelected ? 32 : 24,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _getLevelColor(index)
                          : _getLevelColor(index).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(isSelected ? 16 : 12),
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 2)
                          : null,
                    ),
                    child: Center(
                      child: Text(
                        '$index',
                        style: TextStyle(
                          fontSize: isSelected ? 12 : 10,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : _getLevelColor(index),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactLayout(AssistanceLevel level, Color color, int currentLevelInt) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF0D7377).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                '${widget.itemNumber}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D7377),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.activityDescription,
              style: const TextStyle(fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          // Chips de seleção rápida
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(6, (index) {
              final isSelected = currentLevelInt == index;
              return GestureDetector(
                onTap: widget.enabled
                    ? () {
                        HapticFeedback.selectionClick();
                        setState(() {
                          _sliderValue = index.toDouble();
                        });
                        widget.onChanged(index);
                      }
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 24,
                  height: 24,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? _getLevelColor(index)
                        : _getLevelColor(index).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '$index',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : _getLevelColor(index),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  IconData _getLevelIcon(int level) {
    switch (level) {
      case 0:
        return Icons.accessibility_new;
      case 1:
        return Icons.pan_tool;
      case 2:
        return Icons.handshake;
      case 3:
        return Icons.visibility;
      case 4:
        return Icons.record_voice_over;
      case 5:
        return Icons.self_improvement;
      default:
        return Icons.help_outline;
    }
  }
}

/// Lista de assistência do cuidador com progresso
class CaregiverAssistanceList extends StatelessWidget {
  final String domainTitle;
  final int totalItems;
  final int evaluatedItems;
  final double averageAssistance;
  final List<Widget> children;

  const CaregiverAssistanceList({
    super.key,
    required this.domainTitle,
    required this.totalItems,
    required this.evaluatedItems,
    required this.averageAssistance,
    required this.children,
  });

  double get progress => totalItems > 0 ? evaluatedItems / totalItems : 0;

  Color _getAverageColor() {
    if (averageAssistance >= 4.0) return Colors.green;
    if (averageAssistance >= 3.0) return Colors.lightGreen;
    if (averageAssistance >= 2.0) return Colors.orange;
    return Colors.red;
  }

  String _getAverageLabel() {
    if (averageAssistance >= 4.5) return 'Muito Independente';
    if (averageAssistance >= 3.5) return 'Independente';
    if (averageAssistance >= 2.5) return 'Supervisão';
    if (averageAssistance >= 1.5) return 'Assistência Moderada';
    return 'Alta Dependência';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Cabeçalho
        Container(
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    domainTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D7377),
                    ),
                  ),
                  // Média de assistência
                  if (evaluatedItems > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: _getAverageColor().withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.analytics,
                            size: 16,
                            color: _getAverageColor(),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Média: ${averageAssistance.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: _getAverageColor(),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if (evaluatedItems > 0) ...[
                const SizedBox(height: 4),
                Text(
                  _getAverageLabel(),
                  style: TextStyle(
                    fontSize: 12,
                    color: _getAverageColor(),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              
              // Barra de progresso
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation(
                    progress == 1.0 ? Colors.green : const Color(0xFF0D7377),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$evaluatedItems de $totalItems avaliados (${(progress * 100).toInt()}%)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        
        // Lista de itens
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: children,
          ),
        ),
      ],
    );
  }
}

/// Legenda da escala de assistência
class AssistanceScaleLegend extends StatelessWidget {
  const AssistanceScaleLegend({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Escala de Assistência',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D7377),
            ),
          ),
          const SizedBox(height: 12),
          ...AssistanceLevel.values.map((level) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _getLevelColor(level.value),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '${level.value}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        level.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        level.description,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Color _getLevelColor(int level) {
    switch (level) {
      case 0:
        return Colors.red.shade700;
      case 1:
        return Colors.red.shade400;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.amber;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
}
