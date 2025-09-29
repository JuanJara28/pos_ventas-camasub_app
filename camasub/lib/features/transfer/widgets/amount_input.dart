import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AmountInput extends StatefulWidget {
  final double amount;
  final Function(double) onAmountChanged;

  const AmountInput({
    super.key,
    required this.amount,
    required this.onAmountChanged,
  });

  @override
  State<AmountInput> createState() => _AmountInputState();
}

class _AmountInputState extends State<AmountInput> {
  late TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.amount > 0 ? _formatAmount(widget.amount) : '',
    );
  }

  @override
  void didUpdateWidget(AmountInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.amount != oldWidget.amount) {
      _controller.text = widget.amount > 0 ? _formatAmount(widget.amount) : '';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    if (value.isEmpty) {
      widget.onAmountChanged(0.0);
      return;
    }

    // Remover caracteres no numéricos excepto el punto decimal
    String cleanValue = value.replaceAll(RegExp(r'[^0-9.]'), '');

    // Asegurar que solo haya un punto decimal
    List<String> parts = cleanValue.split('.');
    if (parts.length > 2) {
      cleanValue = '${parts[0]}.${parts.sublist(1).join('')}';
    }

    // Limitar a 2 decimales
    if (parts.length == 2 && parts[1].length > 2) {
      cleanValue = '${parts[0]}.${parts[1].substring(0, 2)}';
    }

    // Solo actualizar el texto si es diferente para evitar bucles infinitos
    if (_controller.text != cleanValue) {
      _controller.text = cleanValue;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: cleanValue.length),
      );
    }

    // Convertir a double y notificar
    double amount = double.tryParse(cleanValue) ?? 0.0;
    widget.onAmountChanged(amount);
  }

  // Función para formatear montos de manera más limpia
  String _formatAmount(double amount) {
    if (amount == amount.toInt().toDouble()) {
      // Si es un número entero, no mostrar decimales
      return amount.toInt().toString();
    } else {
      // Si tiene decimales, mostrar hasta 2 lugares
      return amount
          .toStringAsFixed(2)
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Campo de entrada principal mejorado
        Container(
          height: 70,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Colors.grey.shade50],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _focusNode.hasFocus
                  ? const Color(0xFF1E3A8A)
                  : widget.amount > 0
                  ? const Color(0xFF10B981)
                  : const Color(0xFFE5E7EB),
              width: _focusNode.hasFocus || widget.amount > 0 ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _focusNode.hasFocus
                    ? const Color(0xFF1E3A8A).withOpacity(0.15)
                    : widget.amount > 0
                    ? const Color(0xFF10B981).withOpacity(0.1)
                    : Colors.black.withOpacity(0.05),
                blurRadius: _focusNode.hasFocus || widget.amount > 0 ? 12 : 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Símbolo de peso con fondo
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1E3A8A).withOpacity(0.1),
                      const Color(0xFF1E3A8A).withOpacity(0.05),
                    ],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
                child: const Text(
                  '\$',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  onChanged: _onTextChanged,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                    letterSpacing: 0.8,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    hintText: 'Ingresa el monto',
                    hintStyle: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF9CA3AF),
                      letterSpacing: 0.5,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                  ),
                ),
              ),
              // Indicador de estado
              if (widget.amount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  margin: const EdgeInsets.only(right: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF10B981),
                        const Color(0xFF059669),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Text(
                    '✓',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Título de botones rápidos
        const Text(
          'Montos Rápidos',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 12),

        // Botones de monto rápido - Primera fila
        Row(
          children: [
            Expanded(
              child: _QuickAmountButton(
                amount: 2000.0,
                onTap: () => _setAmount(2000.0),
                isSelected: widget.amount == 2000.0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAmountButton(
                amount: 5000.0,
                onTap: () => _setAmount(5000.0),
                isSelected: widget.amount == 5000.0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAmountButton(
                amount: 10000.0,
                onTap: () => _setAmount(10000.0),
                isSelected: widget.amount == 10000.0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAmountButton(
                amount: 20000.0,
                onTap: () => _setAmount(20000.0),
                isSelected: widget.amount == 20000.0,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Botones de monto rápido - Segunda fila
        Row(
          children: [
            Expanded(
              child: _QuickAmountButton(
                amount: 50000.0,
                onTap: () => _setAmount(50000.0),
                isSelected: widget.amount == 50000.0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAmountButton(
                amount: 100000.0,
                onTap: () => _setAmount(100000.0),
                isSelected: widget.amount == 100000.0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAmountButton(
                amount: 200000.0,
                onTap: () => _setAmount(200000.0),
                isSelected: widget.amount == 200000.0,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAmountButton(
                amount: 0.0,
                onTap: () => _setAmount(0.0),
                label: 'Limpiar',
                isSelected: false,
                isClearButton: true,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
      ],
    );
  }

  void _setAmount(double amount) {
    _controller.text = amount > 0 ? _formatAmount(amount) : '';
    widget.onAmountChanged(amount);
  }
}

class _QuickAmountButton extends StatefulWidget {
  final double amount;
  final VoidCallback onTap;
  final String? label;
  final bool isSelected;
  final bool isClearButton;

  const _QuickAmountButton({
    required this.amount,
    required this.onTap,
    this.label,
    this.isSelected = false,
    this.isClearButton = false,
  });

  @override
  State<_QuickAmountButton> createState() => _QuickAmountButtonState();
}

class _QuickAmountButtonState extends State<_QuickAmountButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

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

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: widget.isSelected
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF1E3A8A),
                          const Color(0xFF3B82F6),
                        ],
                      )
                    : widget.isClearButton
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.red.shade50, Colors.red.shade100],
                      )
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.white, Colors.grey.shade50],
                      ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.isSelected
                      ? const Color(0xFF1E3A8A)
                      : widget.isClearButton
                      ? Colors.red.shade300
                      : const Color(0xFFE5E7EB),
                  width: widget.isSelected ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: widget.isSelected
                        ? const Color(0xFF1E3A8A).withOpacity(0.2)
                        : widget.isClearButton
                        ? Colors.red.withOpacity(0.1)
                        : Colors.black.withOpacity(0.05),
                    blurRadius: widget.isSelected ? 8 : 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (widget.isClearButton) ...[
                      Icon(Icons.clear, size: 16, color: Colors.red.shade600),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      widget.label ?? '\$${widget.amount.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.isSelected
                            ? Colors.white
                            : widget.isClearButton
                            ? Colors.red.shade600
                            : const Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
