import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/billetera_provider.dart';

class PinVerificationDialog extends StatefulWidget {
  final VoidCallback onPinVerified;
  final VoidCallback onCancel;

  const PinVerificationDialog({
    super.key,
    required this.onPinVerified,
    required this.onCancel,
  });

  @override
  State<PinVerificationDialog> createState() => _PinVerificationDialogState();
}

class _PinVerificationDialogState extends State<PinVerificationDialog> {
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();
  bool _isPinValid = false;
  bool _showPinError = false;
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    _pinController.addListener(_validatePin);
    // Auto-focus en el campo PIN
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pinFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  void _validatePin() {
    final pin = _pinController.text;
    setState(() {
      _isPinValid = pin.length == 4 && RegExp(r'^\d{4}$').hasMatch(pin);
      _showPinError = false;
    });
  }

  void _verifyPin() async {
    if (!_isPinValid) {
      setState(() {
        _showPinError = true;
      });
      return;
    }

    setState(() {
      _isValidating = true;
    });

    try {
      final billeteraProvider = Provider.of<BilleteraProvider>(
        context,
        listen: false,
      );

      final pinValido = await billeteraProvider.validarPin(_pinController.text);

      if (pinValido) {
        Navigator.of(context).pop();
        widget.onPinVerified();
      } else {
        setState(() {
          _showPinError = true;
          _isValidating = false;
        });
        // Limpiar el campo PIN para reintentar
        _pinController.clear();
        _pinFocusNode.requestFocus();
      }
    } catch (e) {
      setState(() {
        _showPinError = true;
        _isValidating = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error validando PIN: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Verificación de Seguridad',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E3A8A),
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.security, size: 48, color: Color(0xFF1E3A8A)),
          const SizedBox(height: 16),
          const Text(
            'Ingresa tu PIN de 4 dígitos para continuar con la edición del perfil',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _pinController,
            focusNode: _pinFocusNode,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            obscureText: true,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
            ),
            decoration: InputDecoration(
              hintText: '••••',
              hintStyle: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
                color: Colors.grey.shade400,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: _showPinError ? Colors.red : Colors.grey,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF1E3A8A),
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
            ),
            onSubmitted: (_) => _verifyPin(),
          ),
          if (_showPinError) ...[
            const SizedBox(height: 12),
            const Text(
              'PIN incorrecto. Inténtalo de nuevo.',
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isValidating ? null : widget.onCancel,
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isValidating ? null : _verifyPin,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E3A8A),
            foregroundColor: Colors.white,
          ),
          child: _isValidating
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Text('Verificar'),
        ),
      ],
    );
  }
}
