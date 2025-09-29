import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../../core/providers/contacts_provider.dart';
import '../../../core/models/contacto_model.dart';
import '../widgets/contact_selector.dart';
import '../widgets/amount_input.dart';
import 'transfer_confirmation_screen.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  ContactoModel? _selectedContact;
  double _amount = 0.0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Cargar contactos al inicializar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContactsProvider>().cargarContactosGuardados();
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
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

  Future<void> _performTransfer() async {
    if (_selectedContact == null) {
      _showError('Selecciona un contacto');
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
          contacto: _selectedContact!,
          monto: _amount,
          descripcion: _descriptionController.text.isNotEmpty
              ? _descriptionController.text
              : 'Transferencia a ${_selectedContact!.nombres}',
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

  Future<void> _confirmTransfer() async {
    final billeteraProvider = Provider.of<BilleteraProvider>(
      context,
      listen: false,
    );

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await billeteraProvider.transferirDinero(
        emailDestino: _selectedContact!.email,
        monto: _amount,
        descripcion: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : 'Transferencia a ${_selectedContact!.nombres}',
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
      _selectedContact = null;
      _amount = 0.0;
      _descriptionController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Enviar Dinero',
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

            // Seleccionar contacto
            const Text(
              'Seleccionar Contacto',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),
            ContactSelector(
              selectedContact: _selectedContact,
              onContactSelected: (contact) {
                setState(() {
                  _selectedContact = contact;
                });
              },
            ),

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
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(
                hintText: 'Ej: Pago de servicios, préstamo, etc.',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF1E3A8A),
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              maxLines: 2,
            ),

            const SizedBox(height: 40),

            // Botón de transferir
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _performTransfer,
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
