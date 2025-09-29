import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/models/notification_model.dart';
import '../../../core/widgets/status_bar_wrapper.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Cargar notificaciones al inicializar
    Future.microtask(() {
      context.read<NotificationProvider>().cargarNotificaciones();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LightStatusBarWrapper(
      child: Scaffold(
        backgroundColor: Colors.grey.shade50,
        appBar: AppBar(
          title: const Text('Notificaciones'),
          backgroundColor: const Color(0xFF1E3A8A),
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            Consumer<NotificationProvider>(
              builder: (context, provider, child) {
                if (provider.notificacionesNoLeidas.isNotEmpty) {
                  return TextButton(
                    onPressed: () => _mostrarDialogoMarcarTodas(),
                    child: const Text(
                      'Marcar todas',
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(text: 'Todas'),
              Tab(text: 'No leídas'),
            ],
          ),
        ),
        body: Consumer<NotificationProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading && provider.notificaciones.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            return TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Todas las notificaciones
                RefreshIndicator(
                  onRefresh: provider.refrescar,
                  child: provider.notificaciones.isEmpty
                      ? _buildEmptyState('No tienes notificaciones')
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: provider.notificaciones.length,
                          itemBuilder: (context, index) {
                            final notificacion = provider.notificaciones[index];
                            return _buildNotificationTile(
                              notificacion,
                              provider,
                            );
                          },
                        ),
                ),

                // Tab 2: Solo no leídas
                RefreshIndicator(
                  onRefresh: provider.refrescar,
                  child: provider.notificacionesNoLeidas.isEmpty
                      ? _buildEmptyState('No tienes notificaciones nuevas')
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: provider.notificacionesNoLeidas.length,
                          itemBuilder: (context, index) {
                            final notificacion =
                                provider.notificacionesNoLeidas[index];
                            return _buildNotificationTile(
                              notificacion,
                              provider,
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildNotificationTile(
    NotificationModel notificacion,
    NotificationProvider provider,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: notificacion.leida
              ? Colors.grey.shade200
              : const Color(0xFF1E3A8A),
          width: notificacion.leida ? 1 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          decoration: BoxDecoration(
            color: _getColorPorTipo(notificacion.tipo).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.all(8),
          child: Icon(
            _getIconoPorTipo(notificacion.tipo),
            color: _getColorPorTipo(notificacion.tipo),
            size: 24,
          ),
        ),
        title: Text(
          notificacion.titulo,
          style: TextStyle(
            fontWeight: notificacion.leida ? FontWeight.w500 : FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              notificacion.mensaje,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              _formatearFecha(notificacion.fechaCreacion),
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) =>
              _handleMenuAction(value, notificacion, provider),
          itemBuilder: (context) => [
            if (!notificacion.leida)
              const PopupMenuItem(
                value: 'marcar_leida',
                child: Row(
                  children: [
                    Icon(Icons.check, size: 20),
                    SizedBox(width: 8),
                    Text('Marcar como leída'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'eliminar',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
        onTap: () {
          if (!notificacion.leida) {
            provider.marcarComoLeida(notificacion.id);
          }
        },
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    );
  }

  Widget _buildEmptyState(String mensaje) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.notifications_none,
                size: 64,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                mensaje,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _handleMenuAction(
    String action,
    NotificationModel notificacion,
    NotificationProvider provider,
  ) {
    switch (action) {
      case 'marcar_leida':
        provider.marcarComoLeida(notificacion.id);
        break;
      case 'eliminar':
        _mostrarDialogoEliminar(notificacion, provider);
        break;
    }
  }

  void _mostrarDialogoEliminar(
    NotificationModel notificacion,
    NotificationProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar notificación'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar esta notificación?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              provider.eliminarNotificacion(notificacion.id);
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoMarcarTodas() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Marcar todas como leídas'),
        content: const Text(
          '¿Quieres marcar todas las notificaciones como leídas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<NotificationProvider>().marcarTodasComoLeidas();
              Navigator.pop(context);
            },
            child: const Text('Marcar todas'),
          ),
        ],
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    final now = DateTime.now();
    final difference = now.difference(fecha);

    if (difference.inDays > 0) {
      return DateFormat('dd/MM/yyyy HH:mm').format(fecha);
    } else if (difference.inHours > 0) {
      return 'Hace ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'Hace ${difference.inMinutes}m';
    } else {
      return 'Ahora';
    }
  }

  IconData _getIconoPorTipo(String tipo) {
    switch (tipo) {
      case 'transferencia_entrada':
        return Icons.call_received;
      case 'transferencia_salida':
        return Icons.send;
      case 'recarga':
        return Icons.add_circle;
      case 'pago':
        return Icons.shopping_cart;
      case 'sistema':
        return Icons.info;
      default:
        return Icons.notifications;
    }
  }

  Color _getColorPorTipo(String tipo) {
    switch (tipo) {
      case 'transferencia_entrada':
        return Colors.green;
      case 'transferencia_salida':
        return Colors.orange;
      case 'recarga':
        return Colors.blue;
      case 'pago':
        return Colors.purple;
      case 'sistema':
        return Colors.grey;
      default:
        return const Color(0xFF1E3A8A);
    }
  }
}
