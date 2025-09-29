import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../../core/models/billetera_model.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BilleteraProvider>(
      builder: (context, billeteraProvider, child) {
        final transacciones = billeteraProvider.transacciones.take(5).toList();

        if (transacciones.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(Icons.receipt_long, size: 48, color: Colors.grey.shade400),
                const SizedBox(height: 16),
                Text(
                  'No hay transacciones',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tus movimientos aparecerán aquí',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                ),
              ],
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Últimos Movimientos',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pushNamed(context, '/historial'),
                      child: const Text(
                        'Ver todos',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1E3A8A),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Lista de transacciones
              ...transacciones.asMap().entries.map((entry) {
                final index = entry.key;
                final transaccion = entry.value;
                final isLast = index == transacciones.length - 1;

                return _TransactionItem(
                  transaccion: transaccion,
                  showDivider: !isLast,
                );
              }).toList(),
            ],
          ),
        );
      },
    );
  }
}

class _TransactionItem extends StatelessWidget {
  final TransaccionModel transaccion;
  final bool showDivider;

  const _TransactionItem({
    required this.transaccion,
    required this.showDivider,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );

    final formatDate = DateFormat('dd/MM/yyyy HH:mm');

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Icono de la transacción
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _getTransactionColor(
                    transaccion.tipo,
                  ).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getTransactionIcon(transaccion.tipo),
                  color: _getTransactionColor(transaccion.tipo),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // Información de la transacción
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _getTransactionTitle(transaccion.tipo),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      transaccion.descripcion,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatDate.format(transaccion.fecha),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),

              // Monto
              Text(
                '${transaccion.monto >= 0 ? '+' : ''}${formatCurrency.format(transaccion.monto)}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: transaccion.monto >= 0
                      ? const Color(0xFF10B981)
                      : const Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ),

        if (showDivider)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey.shade200,
            ),
          ),
      ],
    );
  }

  IconData _getTransactionIcon(String tipo) {
    switch (tipo) {
      case 'recarga':
        return Icons.add_circle;
      case 'pago':
        return Icons.shopping_bag;
      case 'transferencia_salida':
        return Icons.arrow_upward;
      case 'transferencia_entrada':
        return Icons.arrow_downward;
      default:
        return Icons.swap_horiz;
    }
  }

  Color _getTransactionColor(String tipo) {
    switch (tipo) {
      case 'recarga':
      case 'transferencia_entrada':
        return const Color(0xFF10B981);
      case 'pago':
      case 'transferencia_salida':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

  String _getTransactionTitle(String tipo) {
    switch (tipo) {
      case 'recarga':
        return 'Recarga de saldo';
      case 'pago':
        return 'Pago en tienda';
      case 'transferencia_salida':
        return 'Transferencia enviada';
      case 'transferencia_entrada':
        return 'Transferencia recibida';
      default:
        return 'Transacción';
    }
  }
}

