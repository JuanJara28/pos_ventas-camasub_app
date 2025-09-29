import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../auth/screens/pin_setup_screen.dart';

class PinCheckWidget extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPinRequired;

  const PinCheckWidget({super.key, required this.child, this.onPinRequired});

  @override
  State<PinCheckWidget> createState() => _PinCheckWidgetState();
}

class _PinCheckWidgetState extends State<PinCheckWidget> {
  bool _isCheckingPin = true;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _checkPinStatus();
  }

  Future<void> _checkPinStatus() async {
    try {
      final billeteraProvider = Provider.of<BilleteraProvider>(
        context,
        listen: false,
      );

      final tienePin = await billeteraProvider.tienePinConfigurado();

      setState(() {
        _hasPin = tienePin;
        _isCheckingPin = false;
      });

      // Si no tiene PIN y hay callback, ejecutarlo
      if (!tienePin && widget.onPinRequired != null) {
        widget.onPinRequired!();
      }
    } catch (e) {
      setState(() {
        _isCheckingPin = false;
      });
    }
  }

  Future<void> _showPinSetup() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const PinSetupScreen()),
    );

    if (result == true) {
      _checkPinStatus();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCheckingPin) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_hasPin) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: const Text(
            'Configuración Requerida',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFF1E3A8A),
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono de seguridad
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.orange.shade200, width: 2),
                ),
                child: Icon(
                  Icons.security,
                  size: 60,
                  color: Colors.orange.shade600,
                ),
              ),

              const SizedBox(height: 32),

              // Título
              const Text(
                'PIN de Seguridad Requerido',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Descripción
              Text(
                'Para realizar transferencias de forma segura, necesitas configurar un PIN de 4 dígitos.',
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // Botón de configurar PIN
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _showPinSetup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A8A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Configurar PIN',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Información adicional
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.blue.shade700,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tu PIN se almacena de forma segura y solo tú lo conoces.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return widget.child;
  }
}
