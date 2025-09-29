import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/billetera_provider.dart';
import '../widgets/transaction_history_widget.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  @override
  void initState() {
    super.initState();
    // Cargar historial al inicializar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BilleteraProvider>().cargarHistorial();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Historial de Transacciones'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Consumer<BilleteraProvider>(
            builder: (context, provider, child) {
              return IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: provider.isLoading
                    ? null
                    : () => provider.cargarHistorial(refrescar: true),
                tooltip: 'Actualizar',
              );
            },
          ),
        ],
      ),
      body: Consumer<BilleteraProvider>(
        builder: (context, provider, child) {
          return TransactionHistoryWidget(
            transacciones: provider.transacciones,
            isLoading: provider.isLoading,
            onRefresh: () => provider.cargarHistorial(refrescar: true),
          );
        },
      ),
    );
  }
}
