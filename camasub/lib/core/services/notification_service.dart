import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/notification_model.dart';

class NotificationService {
  final SupabaseClient _supabase = SupabaseConfig.supabase;

  // Obtener notificaciones del usuario actual
  Future<List<NotificationModel>> obtenerNotificaciones({
    int limit = 50,
    int offset = 0,
    bool soloNoLeidas = false,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      var query = _supabase
          .from('notificaciones')
          .select()
          .eq('id_usuario_app', user.id);

      if (soloNoLeidas) {
        query = query.eq('leida', false);
      }

      final response = await query
          .order('fecha_creacion', ascending: false)
          .range(offset, offset + limit - 1);
      return response
          .map<NotificationModel>((json) => NotificationModel.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Error obteniendo notificaciones: $e');
      // Si la tabla no existe, retornar lista vacía en lugar de fallar
      if (e.toString().contains('Could not find the table') ||
          e.toString().contains('PGRST205')) {
        print(
          '⚠️ Tabla de notificaciones no existe. Crear la tabla en Supabase.',
        );
        return [];
      }
      return [];
    }
  }

  // Crear nueva notificación
  Future<void> crearNotificacion({
    required String titulo,
    required String mensaje,
    required String tipo,
    Map<String, dynamic>? datosExtra,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      await _supabase.from('notificaciones').insert({
        'id_usuario_app': user.id,
        'titulo': titulo,
        'mensaje': mensaje,
        'tipo': tipo,
        'leida': false,
        'fecha_creacion': DateTime.now().toIso8601String(),
        'datos_extra': datosExtra,
      });

      // Disparar push via Supabase Edge Function (no bloqueante)
      try {
        await _supabase.functions.invoke(
          'supabase_send_push_notification',
          body: {
            'userId': user.id,
            'title': titulo,
            'body': mensaje,
            'data': {'tipo': tipo, ...?datosExtra},
          },
        );
      } catch (e) {
        // Loguear pero no fallar la creación de notificación local
        // para no romper la UI si el push falla
        // ignore: avoid_print
        print('⚠️ Falló el envío de push: $e');
      }

      print('✅ Notificación creada: $titulo');
    } catch (e) {
      print('❌ Error creando notificación: $e');
      rethrow;
    }
  }

  // Marcar notificación como leída
  Future<void> marcarComoLeida(int idNotificacion) async {
    try {
      await _supabase
          .from('notificaciones')
          .update({'leida': true})
          .eq('id', idNotificacion);

      print('✅ Notificación marcada como leída: $idNotificacion');
    } catch (e) {
      print('❌ Error marcando notificación como leída: $e');
      rethrow;
    }
  }

  // Marcar todas las notificaciones como leídas
  Future<void> marcarTodasComoLeidas() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      await _supabase
          .from('notificaciones')
          .update({'leida': true})
          .eq('id_usuario_app', user.id)
          .eq('leida', false);

      print('✅ Todas las notificaciones marcadas como leídas');
    } catch (e) {
      print('❌ Error marcando todas las notificaciones como leídas: $e');
      rethrow;
    }
  }

  // Contar notificaciones no leídas
  Future<int> contarNoLeidas() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return 0;

      final response = await _supabase
          .from('notificaciones')
          .select('id')
          .eq('id_usuario_app', user.id)
          .eq('leida', false);

      return response.length;
    } catch (e) {
      print('❌ Error contando notificaciones no leídas: $e');
      // Si la tabla no existe, retornar 0 en lugar de fallar
      if (e.toString().contains('Could not find the table') ||
          e.toString().contains('PGRST205')) {
        print(
          '⚠️ Tabla de notificaciones no existe. Crear la tabla en Supabase.',
        );
        return 0;
      }
      return 0;
    }
  }

  // Eliminar notificación
  Future<void> eliminarNotificacion(int idNotificacion) async {
    try {
      await _supabase.from('notificaciones').delete().eq('id', idNotificacion);

      print('✅ Notificación eliminada: $idNotificacion');
    } catch (e) {
      print('❌ Error eliminando notificación: $e');
      rethrow;
    }
  }

  // Stream de notificaciones en tiempo real
  Stream<List<NotificationModel>> notificacionesStream() {
    final user = _supabase.auth.currentUser;
    if (user == null) return Stream.value([]);

    try {
      return _supabase
          .from('notificaciones')
          .stream(primaryKey: ['id'])
          .eq('id_usuario_app', user.id)
          .order('fecha_creacion', ascending: false)
          .map(
            (data) => data
                .map<NotificationModel>(
                  (json) => NotificationModel.fromJson(json),
                )
                .toList(),
          );
    } catch (e) {
      print('❌ Error en stream de notificaciones: $e');
      // Si la tabla no existe, retornar stream vacío
      if (e.toString().contains('Could not find the table') ||
          e.toString().contains('PGRST205')) {
        print(
          '⚠️ Tabla de notificaciones no existe. Crear la tabla en Supabase.',
        );
        return Stream.value([]);
      }
      return Stream.value([]);
    }
  }

  // Métodos específicos para tipos de notificaciones

  // Notificación de transacción recibida
  Future<void> notificarTransaccionRecibida({
    required double monto,
    required String remitente,
  }) async {
    await crearNotificacion(
      titulo: '💰 Dinero recibido',
      mensaje: 'Has recibido \$${_formatearMonto(monto)} de $remitente',
      tipo: 'transferencia_entrada',
      datosExtra: {'monto': monto, 'remitente': remitente},
    );
  }

  // Notificación de transacción enviada
  Future<void> notificarTransaccionEnviada({
    required double monto,
    required String destinatario,
  }) async {
    await crearNotificacion(
      titulo: '📤 Dinero enviado',
      mensaje: 'Has enviado \$${_formatearMonto(monto)} a $destinatario',
      tipo: 'transferencia_salida',
      datosExtra: {'monto': monto, 'destinatario': destinatario},
    );
  }

  // Notificación de recarga
  Future<void> notificarRecarga({
    required double monto,
    required String metodoPago,
  }) async {
    await crearNotificacion(
      titulo: '💳 Recarga exitosa',
      mensaje:
          'Tu billetera ha sido recargada con \$${_formatearMonto(monto)} via $metodoPago',
      tipo: 'recarga',
      datosExtra: {'monto': monto, 'metodo_pago': metodoPago},
    );
  }

  // Notificación de pago realizado
  Future<void> notificarPago({
    required double monto,
    required String comercio,
  }) async {
    await crearNotificacion(
      titulo: '🛒 Pago realizado',
      mensaje: 'Has pagado \$${_formatearMonto(monto)} en $comercio',
      tipo: 'pago',
      datosExtra: {'monto': monto, 'comercio': comercio},
    );
  }

  // Notificación del sistema
  Future<void> notificarSistema({
    required String titulo,
    required String mensaje,
  }) async {
    await crearNotificacion(titulo: titulo, mensaje: mensaje, tipo: 'sistema');
  }

  // Notificación de compra a crédito
  Future<void> notificarCompraCredito({
    required double monto,
    required String descripcion,
  }) async {
    await crearNotificacion(
      titulo: '💳 Compra a crédito',
      mensaje:
          'Has realizado una compra a crédito por \$${_formatearMonto(monto)}: $descripcion',
      tipo: 'compra_credito',
      datosExtra: {'monto': monto, 'descripcion': descripcion},
    );
  }

  // Obtener notificaciones de crédito específicamente
  Future<List<NotificationModel>> obtenerNotificacionesCredito({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final response = await _supabase
          .from('notificaciones')
          .select()
          .eq('id_usuario_app', user.id)
          .inFilter('tipo', ['credito_aprobado', 'credito_rechazado'])
          .order('fecha_creacion', ascending: false)
          .range(offset, offset + limit - 1);

      return response
          .map<NotificationModel>((json) => NotificationModel.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Error obteniendo notificaciones de crédito: $e');
      return [];
    }
  }

  // Contar notificaciones de crédito no leídas
  Future<int> contarNotificacionesCreditoNoLeidas() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final response = await _supabase
          .from('notificaciones')
          .select('id')
          .eq('id_usuario_app', user.id)
          .inFilter('tipo', ['credito_aprobado', 'credito_rechazado'])
          .eq('leida', false);

      return response.length;
    } catch (e) {
      print('❌ Error contando notificaciones de crédito no leídas: $e');
      return 0;
    }
  }

  // Notificación de crédito aprobado
  Future<void> notificarCreditoAprobado({
    required double montoAprobado,
    String? observaciones,
  }) async {
    await crearNotificacion(
      titulo: '✅ Crédito Aprobado',
      mensaje: observaciones != null && observaciones.isNotEmpty
          ? 'Tu solicitud de crédito ha sido aprobada. Ahora puedes realizar compras sin límite de monto.\n\nObservaciones: $observaciones'
          : 'Tu solicitud de crédito ha sido aprobada. Ahora puedes realizar compras sin límite de monto.',
      tipo: 'credito_aprobado',
      datosExtra: {
        'monto_aprobado': montoAprobado,
        'observaciones': observaciones,
        'fecha_aprobacion': DateTime.now().toIso8601String(),
      },
    );
  }

  // Notificación de crédito rechazado
  Future<void> notificarCreditoRechazado({String? observaciones}) async {
    await crearNotificacion(
      titulo: '❌ Crédito Rechazado',
      mensaje: observaciones != null && observaciones.isNotEmpty
          ? 'Tu solicitud de crédito ha sido rechazada.\n\nMotivo: $observaciones\n\nPuedes contactar al administrador para más información.'
          : 'Tu solicitud de crédito ha sido rechazada.\n\nPuedes contactar al administrador para más información.',
      tipo: 'credito_rechazado',
      datosExtra: {
        'observaciones': observaciones,
        'fecha_rechazo': DateTime.now().toIso8601String(),
      },
    );
  }

  // Formatear monto en pesos colombianos
  String _formatearMonto(double monto) {
    return monto
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r"\B(?=(\d{3})+(?!\d))"), (match) => ',');
  }
}
