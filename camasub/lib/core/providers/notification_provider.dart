import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';
import '../services/notification_settings_service.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _service = NotificationService();
  final NotificationSettingsService _settingsService =
      NotificationSettingsService();

  List<NotificationModel> _notificaciones = [];
  int _contadorNoLeidas = 0;
  bool _isLoading = false;
  String? _error;
  bool _pushNotificationsEnabled = true;

  // Getters
  List<NotificationModel> get notificaciones => _notificaciones;
  int get contadorNoLeidas => _contadorNoLeidas;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get pushNotificationsEnabled => _pushNotificationsEnabled;

  // Cargar configuración inicial
  Future<void> cargarConfiguracion() async {
    try {
      _pushNotificationsEnabled = await _settingsService
          .getPushNotificationsEnabled();
      notifyListeners();
    } catch (e) {
      print('Error cargando configuración de notificaciones: $e');
    }
  }

  // Actualizar configuración de notificaciones push
  Future<void> actualizarConfiguracionPush(bool enabled) async {
    try {
      await _settingsService.setPushNotificationsEnabled(enabled);
      _pushNotificationsEnabled = enabled;
      notifyListeners();
    } catch (e) {
      _setError('Error actualizando configuración: $e');
    }
  }

  // Cargar notificaciones iniciales
  Future<void> cargarNotificaciones() async {
    try {
      _setLoading(true);
      _error = null;

      // Solo cargar notificaciones si están habilitadas
      if (_pushNotificationsEnabled) {
        _notificaciones = await _service.obtenerNotificaciones();
        _contadorNoLeidas = await _service.contarNoLeidas();
      } else {
        _notificaciones = [];
        _contadorNoLeidas = 0;
      }

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Refrescar notificaciones
  Future<void> refrescar() async {
    await cargarNotificaciones();
  }

  // Marcar notificación como leída
  Future<void> marcarComoLeida(int idNotificacion) async {
    try {
      await _service.marcarComoLeida(idNotificacion);

      // Actualizar estado local
      final index = _notificaciones.indexWhere((n) => n.id == idNotificacion);
      if (index != -1) {
        _notificaciones[index] = _notificaciones[index].copyWith(leida: true);
        _contadorNoLeidas = (_contadorNoLeidas - 1)
            .clamp(0, double.infinity)
            .toInt();
        notifyListeners();
      }
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Marcar todas como leídas
  Future<void> marcarTodasComoLeidas() async {
    try {
      await _service.marcarTodasComoLeidas();

      // Actualizar estado local
      _notificaciones = _notificaciones
          .map((n) => n.copyWith(leida: true))
          .toList();
      _contadorNoLeidas = 0;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Eliminar notificación
  Future<void> eliminarNotificacion(int idNotificacion) async {
    try {
      await _service.eliminarNotificacion(idNotificacion);

      // Actualizar estado local
      _notificaciones.removeWhere((n) => n.id == idNotificacion);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Crear notificación (para uso interno)
  Future<void> crearNotificacion({
    required String titulo,
    required String mensaje,
    required String tipo,
    Map<String, dynamic>? datosExtra,
  }) async {
    // Solo crear notificaciones si están habilitadas
    if (!_pushNotificationsEnabled) {
      print('Notificaciones push deshabilitadas, no se creará la notificación');
      return;
    }

    try {
      await _service.crearNotificacion(
        titulo: titulo,
        mensaje: mensaje,
        tipo: tipo,
        datosExtra: datosExtra,
      );

      // Recargar notificaciones para mostrar la nueva
      await cargarNotificaciones();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Métodos específicos para tipos de notificaciones
  Future<void> notificarTransaccionRecibida({
    required double monto,
    required String remitente,
  }) async {
    await _service.notificarTransaccionRecibida(
      monto: monto,
      remitente: remitente,
    );
    await cargarNotificaciones();
  }

  Future<void> notificarTransaccionEnviada({
    required double monto,
    required String destinatario,
  }) async {
    await _service.notificarTransaccionEnviada(
      monto: monto,
      destinatario: destinatario,
    );
    await cargarNotificaciones();
  }

  Future<void> notificarRecarga({
    required double monto,
    required String metodoPago,
  }) async {
    await _service.notificarRecarga(monto: monto, metodoPago: metodoPago);
    await cargarNotificaciones();
  }

  Future<void> notificarPago({
    required double monto,
    required String comercio,
  }) async {
    await _service.notificarPago(monto: monto, comercio: comercio);
    await cargarNotificaciones();
  }

  Future<void> notificarSistema({
    required String titulo,
    required String mensaje,
  }) async {
    await _service.notificarSistema(titulo: titulo, mensaje: mensaje);
    await cargarNotificaciones();
  }

  // Inicializar stream de notificaciones en tiempo real
  void inicializarStream() {
    _service.notificacionesStream().listen(
      (nuevasNotificaciones) {
        _notificaciones = nuevasNotificaciones;
        _contadorNoLeidas = nuevasNotificaciones.where((n) => !n.leida).length;
        notifyListeners();
      },
      onError: (error) {
        print('Error en stream de notificaciones: $error');
        // Si hay error, no actualizar el estado para evitar problemas
        if (error.toString().contains('Could not find the table') ||
            error.toString().contains('PGRST205')) {
          print(
            '⚠️ Tabla de notificaciones no existe. Crear la tabla en Supabase.',
          );
        }
      },
    );
  }

  // Limpiar error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Métodos auxiliares
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  // Filtrar notificaciones por tipo
  List<NotificationModel> getNotificacionesPorTipo(String tipo) {
    return _notificaciones.where((n) => n.tipo == tipo).toList();
  }

  // Obtener notificaciones no leídas
  List<NotificationModel> get notificacionesNoLeidas {
    return _notificaciones.where((n) => !n.leida).toList();
  }
}
