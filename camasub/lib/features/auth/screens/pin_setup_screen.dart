import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../../core/providers/auth_provider.dart';

class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key});

  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();
  final FocusNode _confirmPinFocusNode = FocusNode();

  bool _isPinValid = false;
  bool _isConfirmPinValid = false;
  bool _showPinError = false;
  bool _showConfirmPinError = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _pinController.addListener(_validatePin);
    _confirmPinController.addListener(_validateConfirmPin);
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    _pinFocusNode.dispose();
    _confirmPinFocusNode.dispose();
    super.dispose();
  }

  void _validatePin() {
    final pin = _pinController.text;
    setState(() {
      _isPinValid = pin.length == 4 && RegExp(r'^\d{4}$').hasMatch(pin);
      _showPinError = false;
    });
  }

  void _validateConfirmPin() {
    final confirmPin = _confirmPinController.text;
    final originalPin = _pinController.text;

    setState(() {
      _isConfirmPinValid =
          confirmPin.length == 4 &&
          RegExp(r'^\d{4}$').hasMatch(confirmPin) &&
          confirmPin == originalPin;
      _showConfirmPinError = false;
    });
  }

  Future<void> _setupPin() async {
    if (!_isPinValid || !_isConfirmPinValid) {
      setState(() {
        _showPinError = !_isPinValid;
        _showConfirmPinError = !_isConfirmPinValid;
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final billeteraProvider = Provider.of<BilleteraProvider>(
        context,
        listen: false,
      );

      final success = await billeteraProvider.configurarPin(
        _pinController.text,
      );

      if (success) {
        _showSuccess();
        Navigator.of(context).pop(true); // Retornar true para indicar éxito
      } else {
        _showError(
          billeteraProvider.errorMessage ?? 'Error al configurar el PIN',
        );
      }
    } catch (e) {
      _showError('Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PIN configurado exitosamente'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Configurar PIN',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF1E3A8A),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Información
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                children: [
                  Icon(Icons.security, color: Colors.blue.shade700, size: 48),
                  const SizedBox(height: 16),
                  const Text(
                    'Configura tu PIN de seguridad',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tu PIN te permitirá realizar transferencias de forma segura. Debe tener 4 dígitos.',
                    style: TextStyle(fontSize: 14, color: Colors.blue.shade700),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // Campo de PIN
            const Text(
              'Ingresa tu PIN',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _showPinError
                      ? Colors.red
                      : _isPinValid
                      ? const Color(0xFF10B981)
                      : const Color(0xFFE5E7EB),
                  width: _isPinValid ? 2 : 1,
                ),
              ),
              child: TextField(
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
                decoration: const InputDecoration(
                  hintText: '••••',
                  hintStyle: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    color: Color(0xFF9CA3AF),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
            ),

            // Error de PIN
            if (_showPinError) ...[
              const SizedBox(height: 8),
              const Text(
                'PIN inválido. Debe tener 4 dígitos.',
                style: TextStyle(color: Colors.red, fontSize: 14),
              ),
            ],

            const SizedBox(height: 30),

            // Campo de confirmación de PIN
            const Text(
              'Confirma tu PIN',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _showConfirmPinError
                      ? Colors.red
                      : _isConfirmPinValid
                      ? const Color(0xFF10B981)
                      : const Color(0xFFE5E7EB),
                  width: _isConfirmPinValid ? 2 : 1,
                ),
              ),
              child: TextField(
                controller: _confirmPinController,
                focusNode: _confirmPinFocusNode,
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
                decoration: const InputDecoration(
                  hintText: '••••',
                  hintStyle: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                    color: Color(0xFF9CA3AF),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
            ),

            // Error de confirmación de PIN
            if (_showConfirmPinError) ...[
              const SizedBox(height: 8),
              const Text(
                'Los PINs no coinciden.',
                style: TextStyle(color: Colors.red, fontSize: 14),
              ),
            ],

            const SizedBox(height: 40),

            // Botón de configurar
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: (_isPinValid && _isConfirmPinValid && !_isLoading)
                    ? _setupPin
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Configurar PIN',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
