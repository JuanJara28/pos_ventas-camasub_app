import 'package:flutter/material.dart';
import '../models/billetera_model.dart';
import '../services/billetera_service.dart';

class BilleteraProvider with ChangeNotifier {
  final BilleteraService _billeteraService = BilleteraService();

  BilleteraModel? _billetera;
  List<TransaccionModel> _transacciones = [];
  QrPagoModel? _qrActivo;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  BilleteraModel? get billetera => _billetera;
  List<TransaccionModel> get transacciones => _transacciones;
  QrPagoModel? get qrActivo => _qrActivo;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  double get saldo => _billetera?.saldo ?? 0.0;
  double get deuda => _billetera?.deuda ?? 0.0;

  // Inicializar datos de la billetera
  Future<void> inicializarBilletera() async {
    try {
      _setLoading(true);
      _clearError();

      _billetera = await _billeteraService.obtenerBilletera();
      print('💰 Billetera obtenida: ${_billetera?.toJson()}');
      print('💳 Deuda actual: ${_billetera?.deuda}');
      await cargarHistorial();

      // Escuchar cambios en tiempo real del saldo de forma asíncrona
      _billeteraService.saldoStream().listen(
        (nuevoSaldo) {
          if (_billetera != null) {
            print(
              '🔄 Stream de saldo - Saldo anterior: ${_billetera!.saldo}, Nuevo: $nuevoSaldo',
            );
            print('🔄 Stream de saldo - Deuda antes: ${_billetera!.deuda}');
            _billetera = BilleteraModel(
              id: _billetera!.id,
              idUsuarioApp: _billetera!.idUsuarioApp,
              saldo: nuevoSaldo,
              deuda: _billetera!.deuda, // Incluir la deuda
              estado: _billetera!.estado,
              fechaCreacion: _billetera!.fechaCreacion,
            );
            print('🔄 Stream de saldo - Deuda después: ${_billetera!.deuda}');
            notifyListeners();
          }
        },
        onError: (error) {
          print('Error en stream de saldo: $error');
        },
      );
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Recargar dinero
  Future<bool> recargarDinero({
    required double monto,
    required String metodoPago,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      if (monto <= 0) {
        throw Exception('El monto debe ser mayor a cero');
      }

      await _billeteraService.recargarDinero(
        monto: monto,
        descripcion: 'Recarga con $metodoPago',
      );

      // Actualizar billetera y historial
      await inicializarBilletera();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Generar QR para pago
  Future<bool> generarQrPago({required double monto}) async {
    try {
      _setLoading(true);
      _clearError();

      if (monto <= 0) {
        throw Exception('El monto debe ser mayor a cero');
      }

      if (saldo < monto) {
        throw Exception('Saldo insuficiente');
      }

      _qrActivo = await _billeteraService.generarQrPago(monto: monto);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Transferir dinero
  Future<bool> transferirDinero({
    required String emailDestino,
    required double monto,
    required String descripcion,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      if (monto <= 0) {
        throw Exception('El monto debe ser mayor a cero');
      }

      if (saldo < monto) {
        throw Exception('Saldo insuficiente');
      }

      await _billeteraService.transferirDinero(
        emailDestino: emailDestino,
        monto: monto,
        descripcion: descripcion,
      );

      // Actualizar billetera y historial
      await inicializarBilletera();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Cargar historial de transacciones
  Future<void> cargarHistorial({bool refrescar = false}) async {
    try {
      if (!refrescar) _setLoading(true);

      _transacciones = await _billeteraService.obtenerHistorial();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      if (!refrescar) _setLoading(false);
    }
  }

  // Limpiar QR activo
  void limpiarQrActivo() {
    _qrActivo = null;
    notifyListeners();
  }

  // Funciones auxiliares
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _clearError();
  }

  // Verificar si el QR está expirado
  bool get qrExpirado {
    if (_qrActivo == null) return true;
    return DateTime.now().isAfter(_qrActivo!.fechaExpiracion);
  }

  // Obtener tiempo restante del QR
  Duration get tiempoRestanteQr {
    if (_qrActivo == null) return Duration.zero;
    final diferencia = _qrActivo!.fechaExpiracion.difference(DateTime.now());
    return diferencia.isNegative ? Duration.zero : diferencia;
  }

  // Buscar usuario por número de teléfono
  Future<Map<String, dynamic>?> buscarUsuarioPorTelefono(
    String telefono,
  ) async {
    try {
      _clearError();
      return await _billeteraService.buscarUsuarioPorTelefono(telefono);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Obtener historial de transferencias enviadas
  Future<List<Map<String, dynamic>>> obtenerHistorialTransferencias({
    int limite = 50,
    int offset = 0,
  }) async {
    try {
      _clearError();
      return await _billeteraService.obtenerHistorialTransferencias(
        limite: limite,
        offset: offset,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Obtener historial de transferencias recibidas
  Future<List<Map<String, dynamic>>> obtenerHistorialTransferenciasRecibidas({
    int limite = 50,
    int offset = 0,
  }) async {
    try {
      _clearError();
      return await _billeteraService.obtenerHistorialTransferenciasRecibidas(
        limite: limite,
        offset: offset,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Actualizar deuda cuando se realiza una compra a crédito
  Future<void> actualizarDeuda(double nuevaDeuda) async {
    try {
      if (_billetera != null) {
        _billetera = BilleteraModel(
          id: _billetera!.id,
          idUsuarioApp: _billetera!.idUsuarioApp,
          saldo: _billetera!.saldo,
          deuda: nuevaDeuda,
          estado: _billetera!.estado,
          fechaCreacion: _billetera!.fechaCreacion,
        );
        notifyListeners();
      }
    } catch (e) {
      print('Error actualizando deuda: $e');
    }
  }

  // Configurar PIN de la billetera
  Future<bool> configurarPin(String pin) async {
    try {
      _setLoading(true);
      _clearError();

      await _billeteraService.configurarPin(pin);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Validar PIN de la billetera
  Future<bool> validarPin(String pin) async {
    try {
      _clearError();
      return await _billeteraService.validarPin(pin);
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Cambiar PIN de la billetera
  Future<bool> cambiarPin({
    required String pinActual,
    required String nuevoPin,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      await _billeteraService.cambiarPin(
        pinActual: pinActual,
        nuevoPin: nuevoPin,
      );
      return true;
    } catch (e) {
      String mensaje = e.toString();
      // Eliminar prefijo 'Exception: '
      if (mensaje.startsWith('Exception:')) {
        mensaje = mensaje.replaceFirst('Exception:', '').trim();
      }
      // Mensaje amigable para PIN incorrecto
      final lower = mensaje.toLowerCase();
      if (lower.contains('pin actual es incorrecto') ||
          lower.contains('incorrecto')) {
        mensaje = 'Código incorrecto';
      }
      _setError(mensaje);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Verificar si el usuario tiene PIN configurado
  Future<bool> tienePinConfigurado() async {
    try {
      _clearError();
      return await _billeteraService.tienePinConfigurado();
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Formatear transacciones por fecha
  Map<String, List<TransaccionModel>> get transaccionesPorFecha {
    final Map<String, List<TransaccionModel>> grouped = {};

    for (final transaccion in _transacciones) {
      final fecha =
          '${transaccion.fecha.day}/${transaccion.fecha.month}/${transaccion.fecha.year}';
      if (!grouped.containsKey(fecha)) {
        grouped[fecha] = [];
      }
      grouped[fecha]!.add(transaccion);
    }

    return grouped;
  }
}
