import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/models/billetera_model.dart';

class TransactionHistoryWidget extends StatelessWidget {
  final List<TransaccionModel> transacciones;
  final bool isLoading;
  final VoidCallback? onRefresh;

  const TransactionHistoryWidget({
    super.key,
    required this.transacciones,
    this.isLoading = false,
    this.onRefresh,
  });

  String _formatearPesos(double monto) {
    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formatter.format(monto.abs());
  }

  String _formatearFecha(DateTime fecha) {
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    return formatter.format(fecha);
  }

  Color _getColorPorTipo(String tipo) {
    switch (tipo) {
      case 'transferencia_entrada':
      case 'recarga':
        return Colors.green;
      case 'transferencia_salida':
      case 'pago':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconoPorTipo(String tipo) {
    switch (tipo) {
      case 'transferencia_entrada':
        return Icons.arrow_downward;
      case 'transferencia_salida':
        return Icons.arrow_upward;
      case 'recarga':
        return Icons.add_circle;
      case 'pago':
        return Icons.payment;
      default:
        return Icons.receipt;
    }
  }

  String _getTituloPorTipo(String tipo) {
    switch (tipo) {
      case 'transferencia_entrada':
        return 'Transferencia recibida';
      case 'transferencia_salida':
        return 'Transferencia enviada';
      case 'recarga':
        return 'Recarga de saldo';
      case 'pago':
        return 'Pago en tienda';
      default:
        return 'Transacción';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
      );
    }

    if (transacciones.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No hay transacciones',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tus transacciones aparecerán aquí',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
            if (onRefresh != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh),
                label: const Text('Actualizar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A8A),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        onRefresh?.call();
      },
      color: const Color(0xFF1E3A8A),
      child: ListView.builder(
        itemCount: transacciones.length,
        itemBuilder: (context, index) {
          final transaccion = transacciones[index];
          final esEntrada = transaccion.monto > 0;
          final color = _getColorPorTipo(transaccion.tipo);

          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  _getIconoPorTipo(transaccion.tipo),
                  color: color,
                  size: 24,
                ),
              ),
              title: Text(
                _getTituloPorTipo(transaccion.tipo),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E3A8A),
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    transaccion.descripcion,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatearFecha(transaccion.fecha),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                  ),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${esEntrada ? '+' : '-'}${_formatearPesos(transaccion.monto)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      esEntrada ? 'Ingreso' : 'Egreso',
                      style: TextStyle(
                        fontSize: 10,
                        color: color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
