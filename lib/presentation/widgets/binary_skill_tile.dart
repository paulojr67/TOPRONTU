/// BinarySkillTile - Widget para marcação rápida Capaz/Incapaz
/// Com feedback tátil e gestos de deslizamento

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widget para avaliação binária de habilidades (PEDI Parte 1)
class BinarySkillTile extends StatefulWidget {
  final int itemNumber;
  final String description;
  final bool? isCapable;
  final ValueChanged<bool?> onChanged;
  final bool enabled;

  const BinarySkillTile({
    super.key,
    required this.itemNumber,
    required this.description,
    required this.isCapable,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  State<BinarySkillTile> createState() => _BinarySkillTileState();
}

class _BinarySkillTileState extends State<BinarySkillTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.enabled) {
      _animationController.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  void _handleTapCancel() {
    _animationController.reverse();
  }

  void _handleHorizontalDragUpdate(DragUpdateDetails details) {
    if (!widget.enabled) return;
    setState(() {
      _dragOffset += details.delta.dx;
    });
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    if (!widget.enabled) return;
    
    // Threshold para ação
    const threshold = 50.0;
    
    if (_dragOffset > threshold) {
      // Deslizou para direita = Capaz
      HapticFeedback.lightImpact();
      widget.onChanged(true);
    } else if (_dragOffset < -threshold) {
      // Deslizou para esquerda = Incapaz
      HapticFeedback.lightImpact();
      widget.onChanged(false);
    }
    
    setState(() {
      _dragOffset = 0;
    });
  }

  Color _getBackgroundColor() {
    if (widget.isCapable == null) {
      return Colors.grey.shade100;
    }
    return widget.isCapable! 
        ? Colors.green.withValues(alpha: 0.1)
        : Colors.red.withValues(alpha: 0.1);
  }

  Color _getBorderColor() {
    if (widget.isCapable == null) {
      return Colors.grey.shade300;
    }
    return widget.isCapable! ? Colors.green : Colors.red;
  }

  IconData _getStatusIcon() {
    if (widget.isCapable == null) {
      return Icons.radio_button_unchecked;
    }
    return widget.isCapable! ? Icons.check_circle : Icons.cancel;
  }

  Color _getStatusIconColor() {
    if (widget.isCapable == null) {
      return Colors.grey;
    }
    return widget.isCapable! ? Colors.green : Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    // Cálculo de opacidade baseado no arraste
    final dragProgress = (_dragOffset.abs() / 100).clamp(0.0, 1.0);
    final isSwipingRight = _dragOffset > 0;
    
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        );
      },
      child: GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onHorizontalDragUpdate: _handleHorizontalDragUpdate,
        onHorizontalDragEnd: _handleHorizontalDragEnd,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          decoration: BoxDecoration(
            color: _getBackgroundColor(),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _getBorderColor(),
              width: widget.isCapable != null ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Indicador de arraste
              if (_dragOffset != 0)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(11),
                    child: Container(
                      alignment: isSwipingRight
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        width: _dragOffset.abs(),
                        decoration: BoxDecoration(
                          color: (isSwipingRight ? Colors.green : Colors.red)
                              .withValues(alpha: 0.2 + (dragProgress * 0.3)),
                        ),
                        child: Center(
                          child: Icon(
                            isSwipingRight ? Icons.check : Icons.close,
                            color: (isSwipingRight ? Colors.green : Colors.red)
                                .withValues(alpha: dragProgress),
                            size: 24 + (dragProgress * 8),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              
              // Conteúdo principal
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    // Número do item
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
                    
                    // Descrição
                    Expanded(
                      child: Text(
                        widget.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: widget.enabled ? Colors.black87 : Colors.grey,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    
                    // Botões de ação
                    _buildActionButtons(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Botão Incapaz
        _buildActionButton(
          icon: Icons.close,
          isSelected: widget.isCapable == false,
          color: Colors.red,
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onChanged(false);
          },
          tooltip: 'Incapaz',
        ),
        const SizedBox(width: 8),
        
        // Botão Capaz
        _buildActionButton(
          icon: Icons.check,
          isSelected: widget.isCapable == true,
          color: Colors.green,
          onTap: () {
            HapticFeedback.selectionClick();
            widget.onChanged(true);
          },
          tooltip: 'Capaz',
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
    required String tooltip,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: widget.enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.grey.shade200,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Icon(
            icon,
            color: isSelected ? Colors.white : Colors.grey.shade600,
            size: 20,
          ),
        ),
      ),
    );
  }
}

/// Widget para lista de habilidades com progresso
class FunctionalSkillsList extends StatelessWidget {
  final String domainTitle;
  final int totalItems;
  final int evaluatedItems;
  final int capableCount;
  final List<Widget> children;
  final VoidCallback? onMarkAllCapable;
  final VoidCallback? onMarkAllIncapable;
  final VoidCallback? onClearAll;

  const FunctionalSkillsList({
    super.key,
    required this.domainTitle,
    required this.totalItems,
    required this.evaluatedItems,
    required this.capableCount,
    required this.children,
    this.onMarkAllCapable,
    this.onMarkAllIncapable,
    this.onClearAll,
  });

  double get progress => totalItems > 0 ? evaluatedItems / totalItems : 0;
  int get incapableCount => evaluatedItems - capableCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Cabeçalho com progresso
        _buildHeader(context),
        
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

  Widget _buildHeader(BuildContext context) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Título e ações rápidas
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
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Color(0xFF0D7377)),
                onSelected: (value) {
                  switch (value) {
                    case 'all_capable':
                      onMarkAllCapable?.call();
                      break;
                    case 'all_incapable':
                      onMarkAllIncapable?.call();
                      break;
                    case 'clear':
                      onClearAll?.call();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'all_capable',
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Marcar todos Capaz'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'all_incapable',
                    child: Row(
                      children: [
                        Icon(Icons.cancel, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Marcar todos Incapaz'),
                      ],
                    ),
                  ),
                  const PopupMenuDivider(),
                  const PopupMenuItem(
                    value: 'clear',
                    child: Row(
                      children: [
                        Icon(Icons.refresh, color: Colors.grey),
                        SizedBox(width: 8),
                        Text('Limpar seleção'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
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
          
          // Estatísticas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$evaluatedItems de $totalItems avaliados (${(progress * 100).toInt()}%)',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              Row(
                children: [
                  _buildStatBadge(
                    Icons.check_circle,
                    capableCount,
                    Colors.green,
                  ),
                  const SizedBox(width: 12),
                  _buildStatBadge(
                    Icons.cancel,
                    incapableCount,
                    Colors.red,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatBadge(IconData icon, int count, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Text(
          '$count',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Widget para transição suave entre domínios
class DomainPageTransition extends StatelessWidget {
  final Widget child;
  final Animation<double> animation;

  const DomainPageTransition({
    super.key,
    required this.child,
    required this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.1, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        )),
        child: child,
      ),
    );
  }
}
