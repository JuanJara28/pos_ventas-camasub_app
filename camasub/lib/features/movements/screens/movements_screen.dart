import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../../core/models/billetera_model.dart';

class MovementsScreen extends StatefulWidget {
  const MovementsScreen({super.key});

  @override
  State<MovementsScreen> createState() => _MovementsScreenState();
}

class _MovementsScreenState extends State<MovementsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Asegurar datos cargados al abrir la pantalla
    Future.microtask(() async {
      if (!mounted) return;
      final provider = context.read<BilleteraProvider>();
      if (provider.transacciones.isEmpty && !provider.isLoading) {
        await provider.cargarHistorial();
      }
      if (mounted) {
        setState(() {
          _initialized = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Movimientos'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(icon: Icon(Icons.swap_horiz, size: 20), text: 'Movimientos'),
            Tab(icon: Icon(Icons.shopping_bag, size: 20), text: 'Compras'),
          ],
        ),
      ),
      body: Consumer<BilleteraProvider>(
        builder: (context, provider, _) {
          final isLoading = provider.isLoading && !_initialized;
          final transacciones = provider.transacciones;
          final compras = transacciones
              .where((t) => t.tipo.toLowerCase() == 'pago' || t.idVenta != null)
              .toList();

          if (isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            controller: _tabController,
            children: [
              // Tab 1: Movimientos (todas las transacciones)
              RefreshIndicator(
                onRefresh: () => provider.cargarHistorial(refrescar: true),
                child: transacciones.isEmpty
                    ? _EmptyState(
                        icon: Icons.receipt_long,
                        title: 'Sin movimientos',
                        subtitle:
                            'Cuando tengas actividad aquí podrás ver tus movimientos.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: transacciones.length,
                        itemBuilder: (context, index) {
                          final t = transacciones[index];
                          return _CustomMovementTile(
                            icon: _iconoPorTipo(t.tipo),
                            iconColor: _colorPorTipo(t.tipo),
                            title: _tituloPorTipo(t.tipo),
                            subtitle:
                                '${_formatearFecha(t.fecha)} - ${t.descripcion}',
                            amount: _formatearMonto(
                              t.monto,
                              esIngreso: t.monto >= 0,
                            ),
                            amountColor: t.monto >= 0
                                ? Colors.green
                                : Colors.red,
                          );
                        },
                      ),
              ),

              // Tab 2: Compras (pagos o transacciones con id_venta)
              RefreshIndicator(
                onRefresh: () => provider.cargarHistorial(refrescar: true),
                child: compras.isEmpty
                    ? _EmptyState(
                        icon: Icons.shopping_bag,
                        title: 'Sin compras',
                        subtitle:
                            'Aquí verás tus compras realizadas con la billetera.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: compras.length,
                        itemBuilder: (context, index) {
                          final t = compras[index];
                          return _CompraTile(
                            transaccion: t,
                            onTap: () => _mostrarDetallesCompra(context, t),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CustomMovementTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;

  const _CustomMovementTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
        ),
        trailing: Text(
          amount,
          style: TextStyle(
            color: amountColor,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: Colors.white,
        minLeadingWidth: 0,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Helpers de formato y mapping de tipos
String _formatearMonto(double monto, {required bool esIngreso}) {
  final formatter = NumberFormat.currency(
    locale: 'es_CO',
    symbol: '\$',
    decimalDigits: 0,
  );
  final valor = formatter.format(monto.abs());
  return esIngreso ? '+$valor' : '-$valor';
}

String _formatearFecha(DateTime fecha) {
  final formatter = DateFormat('dd/MM/yyyy HH:mm');
  return formatter.format(fecha);
}

String _tituloPorTipo(String tipo) {
  switch (tipo.toLowerCase()) {
    case 'recarga':
      return 'Recarga';
    case 'transferencia_salida':
      return 'Transferencia enviada';
    case 'transferencia_entrada':
      return 'Transferencia recibida';
    case 'pago':
      return 'Pago';
    default:
      return 'Movimiento';
  }
}

IconData _iconoPorTipo(String tipo) {
  switch (tipo.toLowerCase()) {
    case 'recarga':
      return Icons.arrow_downward;
    case 'transferencia_salida':
      return Icons.send;
    case 'transferencia_entrada':
      return Icons.call_received;
    case 'pago':
      return Icons.shopping_bag;
    default:
      return Icons.swap_horiz;
  }
}

Color _colorPorTipo(String tipo) {
  switch (tipo.toLowerCase()) {
    case 'recarga':
      return Colors.blue;
    case 'transferencia_salida':
      return Colors.orange;
    case 'transferencia_entrada':
      return Colors.green;
    case 'pago':
      return const Color(0xFF10B981);
    default:
      return const Color(0xFF1E3A8A);
  }
}

void _mostrarDetallesCompra(
  BuildContext context,
  TransaccionModel transaccion,
) {
  if (transaccion.productosComprados == null ||
      transaccion.productosComprados!.isEmpty) {
    return;
  }

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => _DetallesCompraModal(transaccion: transaccion),
  );
}

class _CompraTile extends StatelessWidget {
  final TransaccionModel transaccion;
  final VoidCallback onTap;

  const _CompraTile({required this.transaccion, required this.onTap, Key? key})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final tieneProductos =
        transaccion.productosComprados != null &&
        transaccion.productosComprados!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF10B981).withOpacity(0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: const Icon(
            Icons.shopping_bag,
            color: Color(0xFF10B981),
            size: 24,
          ),
        ),
        title: const Text(
          'Compra',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_formatearFecha(transaccion.fecha)}${transaccion.idVenta != null ? ' · Ref: ${transaccion.idVenta}' : ''}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            if (tieneProductos) ...[
              const SizedBox(height: 4),
              Text(
                '${transaccion.productosComprados!.length} producto${transaccion.productosComprados!.length > 1 ? 's' : ''}',
                style: TextStyle(
                  color: const Color(0xFF10B981),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              _formatearMonto(transaccion.monto, esIngreso: false),
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            if (tieneProductos)
              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: Colors.white,
        minLeadingWidth: 0,
        onTap: tieneProductos ? onTap : null,
      ),
    );
  }
}

class _DetallesCompraModal extends StatelessWidget {
  final TransaccionModel transaccion;

  const _DetallesCompraModal({required this.transaccion, Key? key})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final productos = transaccion.productosComprados!;

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_bag,
                  color: Color(0xFF10B981),
                  size: 24,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Detalles de la compra',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Información de la compra
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Fecha:',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(_formatearFecha(transaccion.fecha)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Referencia:',
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Text(transaccion.idVenta?.toString() ?? 'N/A'),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      _formatearMonto(transaccion.monto, esIngreso: false),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Lista de productos
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final producto = productos[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.inventory_2,
                          color: Color(0xFF10B981),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              producto.nombre,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Cantidad: ${producto.cantidad.toInt()}',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _formatearMonto(
                              producto.precioVenta,
                              esIngreso: false,
                            ),
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatearMonto(producto.total, esIngreso: false),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
