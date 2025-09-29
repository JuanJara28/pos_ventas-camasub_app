import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../../core/models/contacto_model.dart';
import '../widgets/amount_input.dart';
import 'transfer_confirmation_screen.dart';

class TransferByPhoneScreen extends StatefulWidget {
  const TransferByPhoneScreen({super.key});

  @override
  State<TransferByPhoneScreen> createState() => _TransferByPhoneScreenState();
}

class _TransferByPhoneScreenState extends State<TransferByPhoneScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  double _amount = 0.0;
  bool _isLoading = false;
  bool _isValidatingPhone = false;
  String? _phoneValidationError;
  Map<String, dynamic>? _userInfo;

  @override
  void dispose() {
    _phoneController.dispose();
    _descriptionController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  // Función para formatear moneda sin .00 innecesarios
  String _formatCurrency(double amount) {
    if (amount == amount.toInt().toDouble()) {
      // Si es un número entero, no mostrar decimales
      return amount.toInt().toString();
    } else {
      // Si tiene decimales, mostrar hasta 2 lugares pero eliminar .00
      return amount
          .toStringAsFixed(2)
          .replaceAll(RegExp(r'0+$'), '')
          .replaceAll(RegExp(r'\.$'), '');
    }
  }

  Future<void> _validatePhoneNumber() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      setState(() {
        _phoneValidationError = 'Ingresa un número de teléfono';
        _userInfo = null;
      });
      return;
    }

    if (phone.length < 10) {
      setState(() {
        _phoneValidationError = 'El número debe tener al menos 10 dígitos';
        _userInfo = null;
      });
      return;
    }

    setState(() {
      _isValidatingPhone = true;
      _phoneValidationError = null;
      _userInfo = null;
    });

    try {
      final billeteraProvider = Provider.of<BilleteraProvider>(
        context,
        listen: false,
      );

      // Buscar usuario por teléfono
      final user = await billeteraProvider.buscarUsuarioPorTelefono(phone);

      if (user != null) {
        setState(() {
          _userInfo = user;
          _phoneValidationError = null;
        });
      } else {
        setState(() {
          _phoneValidationError = 'No se encontró un usuario con este número';
          _userInfo = null;
        });
      }
    } catch (e) {
      setState(() {
        _phoneValidationError = 'Error al validar el número: $e';
        _userInfo = null;
      });
    } finally {
      setState(() {
        _isValidatingPhone = false;
      });
    }
  }

  Future<void> _performTransfer() async {
    if (_userInfo == null) {
      _showError('Valida el número de teléfono primero');
      return;
    }

    if (_amount <= 0) {
      _showError('El monto debe ser mayor a cero');
      return;
    }

    // Navegar a pantalla de confirmación
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TransferConfirmationScreen(
          contacto: _createContactFromUserInfo(_userInfo!),
          monto: _amount,
          descripcion: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : 'Transferencia a ${_createContactFromUserInfo(_userInfo!).nombreCompleto}',
          onConfirm: () => _confirmTransfer(),
          onCancel: () => Navigator.pop(context, false),
          isLoading: _isLoading,
        ),
      ),
    );

    if (result == true) {
      _resetForm();
    }
  }

  ContactoModel _createContactFromUserInfo(Map<String, dynamic> userInfo) {
    return ContactoModel(
      id: userInfo['id'],
      idUsuarioApp: userInfo['id']
          .toString(), // Usar el ID como idUsuarioApp temporalmente
      nombres: userInfo['nombres'] ?? '',
      apellidos: userInfo['apellidos'] ?? '',
      email: userInfo['email'] ?? '',
      avatarUrl: userInfo['avatar_url'],
      fechaAgregado: DateTime.now(), // Fecha actual como placeholder
    );
  }

  Future<void> _confirmTransfer() async {
    final billeteraProvider = Provider.of<BilleteraProvider>(
      context,
      listen: false,
    );

    setState(() {
      _isLoading = true;
    });

    try {
      final contacto = _createContactFromUserInfo(_userInfo!);
      final success = await billeteraProvider.transferirDinero(
        emailDestino: contacto.email,
        monto: _amount,
        descripcion: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : 'Transferencia a ${contacto.nombreCompleto}',
      );

      if (success) {
        _showSuccess();
        Navigator.pop(context, true);
      } else {
        _showError(
          billeteraProvider.errorMessage ??
              'Error al realizar la transferencia',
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
        content: Text('Transferencia realizada exitosamente'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );
    Navigator.of(context).pop();
  }

  void _resetForm() {
    setState(() {
      _phoneController.clear();
      _descriptionController.clear();
      _amount = 0.0;
      _userInfo = null;
      _phoneValidationError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Enviar por Teléfono',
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
            // Saldo actual
            Consumer<BilleteraProvider>(
              builder: (context, billeteraProvider, child) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Saldo Disponible',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '\$${_formatCurrency(billeteraProvider.saldo)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 30),

            // Número de teléfono
            const Text(
              'Número de Teléfono',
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
                  color: _phoneValidationError != null
                      ? Colors.red
                      : _userInfo != null
                      ? const Color(0xFF10B981)
                      : const Color(0xFFE5E7EB),
                  width: _userInfo != null ? 2 : 1,
                ),
              ),
              child: TextField(
                controller: _phoneController,
                focusNode: _phoneFocusNode,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                onChanged: (value) {
                  if (_userInfo != null) {
                    setState(() {
                      _userInfo = null;
                      _phoneValidationError = null;
                    });
                  }
                },
                decoration: InputDecoration(
                  hintText: 'Ingresa el número de teléfono',
                  prefixIcon: const Icon(Icons.phone, color: Color(0xFF6B7280)),
                  suffixIcon: _isValidatingPhone
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF1E3A8A),
                              ),
                            ),
                          ),
                        )
                      : IconButton(
                          icon: const Icon(
                            Icons.search,
                            color: Color(0xFF1E3A8A),
                          ),
                          onPressed: _validatePhoneNumber,
                        ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                ),
              ),
            ),

            // Error de validación
            if (_phoneValidationError != null) ...[
              const SizedBox(height: 8),
              Text(
                _phoneValidationError!,
                style: const TextStyle(color: Colors.red, fontSize: 14),
              ),
            ],

            // Información del usuario encontrado
            if (_userInfo != null) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF10B981), width: 1),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFF10B981),
                      backgroundImage: _userInfo!['avatar_url'] != null
                          ? NetworkImage(_userInfo!['avatar_url'])
                          : null,
                      child: _userInfo!['avatar_url'] == null
                          ? Text(
                              _userInfo!['nombres']?.isNotEmpty == true
                                  ? _userInfo!['nombres'][0].toUpperCase()
                                  : '?',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_userInfo!['nombres'] ?? ''} ${_userInfo!['apellidos'] ?? ''}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF10B981),
                            ),
                          ),
                          Text(
                            _userInfo!['email'] ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF10B981),
                      size: 24,
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 30),

            // Monto
            const Text(
              'Monto a Enviar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),
            AmountInput(
              amount: _amount,
              onAmountChanged: (amount) {
                setState(() {
                  _amount = amount;
                });
              },
            ),

            const SizedBox(height: 30),

            // Descripción (opcional)
            const Text(
              'Descripción (Opcional)',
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
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Ej: Pago de servicios, préstamo, etc.',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Botón de transferir
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: (_userInfo != null && _amount > 0 && !_isLoading)
                    ? _performTransfer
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
                        'Enviar Dinero',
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
