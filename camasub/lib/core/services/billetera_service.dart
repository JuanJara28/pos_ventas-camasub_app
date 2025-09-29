import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../config/supabase_config.dart';
import '../models/billetera_model.dart';
import 'notification_service.dart';

class BilleteraService {
  final SupabaseClient _supabase = SupabaseConfig.supabase;
  final Uuid _uuid = const Uuid();
  final NotificationService _notificationService = NotificationService();

  // Obtener billetera del usuario actual
  Future<BilleteraModel?> obtenerBilletera() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      // Buscar billetera directamente usando el id_auth_supabase
      final response = await _supabase
          .from('billeteras')
          .select()
          .eq(
            'id_usuario_app',
            user.id.toString(),
          ) // Convertir a String explícitamente
          .maybeSingle();

      if (response != null) {
        print('🔍 Respuesta completa de billetera: $response');
        print('🔍 Campo deuda en respuesta: ${response['deuda']}');
        final billetera = BilleteraModel.fromJson(response);
        print('🔍 Billetera creada - deuda: ${billetera.deuda}');
        return billetera;
      }
      return null;
    } catch (e) {
      print('❌ Error obteniendo billetera: $e');
      rethrow;
    }
  }

  // Obtener saldo actual
  Future<double> obtenerSaldo() async {
    try {
      final billetera = await obtenerBilletera();
      return billetera?.saldo ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  // Obtener deuda actual
  Future<double> obtenerDeuda() async {
    try {
      final billetera = await obtenerBilletera();
      return billetera?.deuda ?? 0.0;
    } catch (e) {
      return 0.0;
    }
  }

  // Obtener información completa de la billetera (saldo y deuda)
  Future<Map<String, double>> obtenerInfoCompleta() async {
    try {
      final billetera = await obtenerBilletera();
      return {
        'saldo': billetera?.saldo ?? 0.0,
        'deuda': billetera?.deuda ?? 0.0,
      };
    } catch (e) {
      return {'saldo': 0.0, 'deuda': 0.0};
    }
  }

  // Recargar dinero
  Future<void> recargarDinero({
    required double monto,
    required String descripcion,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      // Crear transacción
      await _supabase.from('transacciones_billetera').insert({
        'id_billetera': billetera.id,
        'tipo': 'recarga',
        'monto': monto,
        'descripcion': descripcion,
      });

      // Actualizar saldo
      await _supabase
          .from('billeteras')
          .update({'saldo': billetera.saldo + monto})
          .eq('id', billetera.id);

      // Crear notificación de recarga
      await _notificationService.notificarRecarga(
        monto: monto,
        metodoPago: descripcion,
      );
    } catch (e) {
      rethrow;
    }
  }

  // Generar QR para pago
  Future<QrPagoModel> generarQrPago({required double monto}) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      if (billetera.saldo < monto) {
        throw Exception('Saldo insuficiente');
      }

      final codigoQr = _uuid.v4();
      final fechaExpiracion = DateTime.now().add(const Duration(minutes: 15));

      final response = await _supabase
          .from('qr_pagos')
          .insert({
            'codigo_qr': codigoQr,
            'id_billetera': billetera.id,
            'monto': monto,
            'estado': 'pendiente',
            'fecha_expiracion': fechaExpiracion.toIso8601String(),
          })
          .select()
          .single();

      return QrPagoModel.fromJson(response);
    } catch (e) {
      rethrow;
    }
  }

  // Procesar pago con QR (desde el POS)
  Future<void> procesarPagoQr({
    required String codigoQr,
    required int idVenta,
  }) async {
    try {
      // Obtener QR válido
      final qrResponse = await _supabase
          .from('qr_pagos')
          .select('*, billeteras(*)')
          .eq('codigo_qr', codigoQr)
          .eq('estado', 'pendiente')
          .gt('fecha_expiracion', DateTime.now().toIso8601String())
          .maybeSingle();

      if (qrResponse == null) {
        throw Exception('Código QR inválido o expirado');
      }

      final qr = QrPagoModel.fromJson(qrResponse);
      final billetera = BilleteraModel.fromJson(qrResponse['billeteras']);

      if (billetera.saldo < qr.monto) {
        throw Exception('Saldo insuficiente');
      }

      // Crear transacción de pago
      await _supabase.from('transacciones_billetera').insert({
        'id_billetera': billetera.id,
        'tipo': 'pago',
        'monto': -qr.monto,
        'descripcion': 'Pago en tienda',
        'id_venta': idVenta,
      });

      // Actualizar saldo
      await _supabase
          .from('billeteras')
          .update({'saldo': billetera.saldo - qr.monto})
          .eq('id', billetera.id);

      // Marcar QR como usado
      await _supabase
          .from('qr_pagos')
          .update({'estado': 'usado'})
          .eq('id', qr.id);
    } catch (e) {
      rethrow;
    }
  }

  // Transferir dinero a otro usuario usando función de base de datos
  Future<void> transferirDinero({
    required String emailDestino,
    required double monto,
    required String descripcion,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final billeteraOrigen = await obtenerBilletera();
      if (billeteraOrigen == null) throw Exception('Billetera no encontrada');

      // Validaciones de monto
      if (monto <= 0) {
        throw Exception('El monto debe ser mayor a cero');
      }

      if (monto > billeteraOrigen.limiteTransaccion) {
        throw Exception(
          'El monto excede el límite por transacción (${_formatearPesos(billeteraOrigen.limiteTransaccion)})',
        );
      }

      if (billeteraOrigen.saldo < monto) {
        throw Exception(
          'Saldo insuficiente. Disponible: ${_formatearPesos(billeteraOrigen.saldo)}',
        );
      }

      // Validar límite diario
      await _validarLimiteDiario(billeteraOrigen, monto);

      print('💰 Ejecutando transferencia usando función de base de datos');
      print('📧 Email destino: $emailDestino');
      print('💵 Monto: ${_formatearPesos(monto)}');
      print('📝 Descripción: $descripcion');

      // Usar función de base de datos para transferencia atómica
      final response = await _supabase.rpc(
        'transferir_dinero_billetera',
        params: {
          'p_email_destino': emailDestino,
          'p_monto': monto,
          'p_descripcion': descripcion,
          'p_id_usuario_origen': user.id,
        },
      );

      print('📊 Respuesta de la función: $response');

      if (response['success'] == false) {
        throw Exception(
          response['error'] ?? 'Error desconocido en la transferencia',
        );
      }

      print('✅ Transferencia completada exitosamente');
      print('🆔 Billetera origen: ${response['billetera_origen_id']}');
      print('🆔 Billetera destino: ${response['billetera_destino_id']}');

      // Crear notificación de transferencia enviada
      await _notificationService.notificarTransaccionEnviada(
        monto: monto,
        destinatario: emailDestino,
      );
    } catch (e) {
      print('❌ Error en transferencia: $e');
      rethrow;
    }
  }

  // Obtener historial de transacciones
  Future<List<TransaccionModel>> obtenerHistorial({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) return [];

      // Primero obtener las transacciones básicas
      final response = await _supabase
          .from('transacciones_billetera')
          .select()
          .eq('id_billetera', billetera.id)
          .order('fecha', ascending: false)
          .range(offset, offset + limit - 1);

      // Convertir a modelos y obtener productos para las que tienen id_venta
      final transacciones = <TransaccionModel>[];

      for (final json in response) {
        final transaccion = TransaccionModel.fromJson(json);

        // Si tiene id_venta, obtener los productos comprados
        if (transaccion.idVenta != null) {
          final productos = await _obtenerProductosDeVenta(
            transaccion.idVenta!,
          );
          transacciones.add(
            TransaccionModel(
              id: transaccion.id,
              idBilletera: transaccion.idBilletera,
              tipo: transaccion.tipo,
              monto: transaccion.monto,
              descripcion: transaccion.descripcion,
              idVenta: transaccion.idVenta,
              fecha: transaccion.fecha,
              productosComprados: productos,
            ),
          );
        } else {
          transacciones.add(transaccion);
        }
      }

      return transacciones;
    } catch (e) {
      print('❌ Error obteniendo historial: $e');
      return [];
    }
  }

  // Obtener productos de una venta específica
  Future<List<ProductoComprado>?> _obtenerProductosDeVenta(int idVenta) async {
    try {
      final response = await _supabase
          .from('detalle_venta')
          .select('''
            id,
            cantidad,
            precio_venta,
            total,
            productos(
              id,
              nombre
            )
          ''')
          .eq('id_venta', idVenta);

      if (response.isEmpty) return null;

      return response.map((detalle) {
        final producto = detalle['productos'];
        return ProductoComprado(
          id: producto['id'],
          nombre: producto['nombre'] ?? '-',
          cantidad: (detalle['cantidad'] as num).toDouble(),
          precioVenta: (detalle['precio_venta'] as num).toDouble(),
          total: (detalle['total'] as num).toDouble(),
        );
      }).toList();
    } catch (e) {
      print('❌ Error obteniendo productos de venta $idVenta: $e');
      return null;
    }
  }

  // Validar límite diario de transferencias
  Future<void> _validarLimiteDiario(
    BilleteraModel billetera,
    double monto,
  ) async {
    try {
      final hoy = DateTime.now();
      final inicioDia = DateTime(hoy.year, hoy.month, hoy.day);
      final finDia = DateTime(hoy.year, hoy.month, hoy.day, 23, 59, 59);

      final transaccionesHoy = await _supabase
          .from('transacciones_billetera')
          .select('monto')
          .eq('id_billetera', billetera.id)
          .eq('tipo', 'transferencia_salida')
          .gte('fecha', inicioDia.toIso8601String())
          .lte('fecha', finDia.toIso8601String());

      final gastadoHoy = transaccionesHoy.fold<double>(
        0.0,
        (sum, transaccion) =>
            sum + (transaccion['monto'] as num).abs().toDouble(),
      );

      if (gastadoHoy + monto > billetera.limiteDiario) {
        final disponible = billetera.limiteDiario - gastadoHoy;
        throw Exception(
          'Límite diario excedido. Disponible hoy: ${_formatearPesos(disponible)}',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  // Formatear montos en pesos colombianos
  String _formatearPesos(double monto) {
    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formatter.format(monto);
  }

  // Stream del saldo en tiempo real
  Stream<double> saldoStream() {
    return _supabase
        .from('billeteras')
        .stream(primaryKey: ['id'])
        .eq('id_usuario_app', _supabase.auth.currentUser?.id ?? '')
        .map(
          (data) =>
              data.isNotEmpty ? (data.first['saldo'] as num).toDouble() : 0.0,
        );
  }

  // Buscar usuario por número de teléfono
  Future<Map<String, dynamic>?> buscarUsuarioPorTelefono(
    String telefono,
  ) async {
    try {
      final response = await _supabase
          .from('usuarios_app')
          .select('id, nombres, apellidos, email, avatar_url, telefono')
          .eq('telefono', telefono)
          .eq('estado', 'activo')
          .maybeSingle();

      if (response != null) {
        return {
          'id': response['id'],
          'nombres': response['nombres'],
          'apellidos': response['apellidos'],
          'email': response['email'],
          'avatar_url': response['avatar_url'],
          'telefono': response['telefono'],
        };
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Obtener historial de transferencias enviadas
  Future<List<Map<String, dynamic>>> obtenerHistorialTransferencias({
    int limite = 50,
    int offset = 0,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      final response = await _supabase
          .from('transacciones_billetera')
          .select('*')
          .eq('id_billetera', billetera.id)
          .eq('tipo', 'transferencia_salida')
          .order('fecha', ascending: false)
          .range(offset, offset + limite - 1);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  // Obtener historial de transferencias recibidas
  Future<List<Map<String, dynamic>>> obtenerHistorialTransferenciasRecibidas({
    int limite = 50,
    int offset = 0,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      final response = await _supabase
          .from('transacciones_billetera')
          .select('*')
          .eq('id_billetera', billetera.id)
          .eq('tipo', 'transferencia_entrada')
          .order('fecha', ascending: false)
          .range(offset, offset + limite - 1);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      rethrow;
    }
  }

  // Configurar PIN de la billetera
  Future<void> configurarPin(String pin) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      // Validar formato del PIN
      if (pin.length != 4 || !RegExp(r'^\d{4}$').hasMatch(pin)) {
        throw Exception('El PIN debe tener exactamente 4 dígitos');
      }

      // Actualizar PIN en la base de datos
      await _supabase
          .from('billeteras')
          .update({'pin': pin})
          .eq('id', billetera.id);
    } catch (e) {
      rethrow;
    }
  }

  // Validar PIN de la billetera
  Future<bool> validarPin(String pin) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      // Obtener PIN actual de la base de datos
      final response = await _supabase
          .from('billeteras')
          .select('pin')
          .eq('id', billetera.id)
          .single();

      return response['pin'] == pin;
    } catch (e) {
      return false;
    }
  }

  // Cambiar PIN de la billetera validando el PIN actual
  Future<void> cambiarPin({
    required String pinActual,
    required String nuevoPin,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      // Validar formato de ambos PIN
      final regex = RegExp(r'^\d{4}$');
      if (!regex.hasMatch(pinActual) || !regex.hasMatch(nuevoPin)) {
        throw Exception('El PIN debe tener exactamente 4 dígitos');
      }

      // Obtener PIN actual de la base de datos
      final response = await _supabase
          .from('billeteras')
          .select('pin')
          .eq('id', billetera.id)
          .single();

      if (response['pin'] != pinActual) {
        throw Exception('El PIN actual es incorrecto');
      }

      // Evitar usar el mismo PIN
      if (pinActual == nuevoPin) {
        throw Exception('El nuevo PIN no puede ser igual al actual');
      }

      // Actualizar PIN
      await _supabase
          .from('billeteras')
          .update({'pin': nuevoPin})
          .eq('id', billetera.id);
    } catch (e) {
      rethrow;
    }
  }

  // Verificar si el usuario tiene PIN configurado
  Future<bool> tienePinConfigurado() async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) return false;

      final response = await _supabase
          .from('billeteras')
          .select('pin')
          .eq('id', billetera.id)
          .single();

      return response['pin'] != null && response['pin'].toString().isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  // Crear billetera para un usuario nuevo
  Future<void> crearBilletera({
    required String idUsuarioApp,
    double saldoInicial = 0.0,
    double limiteDiario = 500000.0,
    double limiteTransaccion = 100000.0,
  }) async {
    try {
      // Verificar si ya existe una billetera para este usuario
      final billeteraExistente = await _supabase
          .from('billeteras')
          .select('id')
          .eq(
            'id_usuario_app',
            idUsuarioApp.toString(),
          ) // Convertir a String explícitamente
          .maybeSingle();

      if (billeteraExistente != null) {
        print('💰 Billetera ya existe para usuario: $idUsuarioApp');
        return;
      }

      // Crear nueva billetera
      await _supabase.from('billeteras').insert({
        'id_usuario_app': idUsuarioApp
            .toString(), // Convertir a String explícitamente
        'saldo': saldoInicial,
        'limite_diario': limiteDiario,
        'limite_transaccion': limiteTransaccion,
        'estado': 'activo',
        'fecha_creacion': DateTime.now().toIso8601String(),
        'fecha_actualizacion': DateTime.now().toIso8601String(),
        'ultima_actividad': DateTime.now().toIso8601String(),
        'moneda': 'COP',
      });

      print('💰 Billetera creada exitosamente para usuario: $idUsuarioApp');
    } catch (e) {
      print('❌ Error creando billetera: $e');
      rethrow;
    }
  }

  // Actualizar deuda de la billetera
  Future<void> actualizarDeuda({
    required double nuevaDeuda,
    required String descripcion,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      // Crear transacción de deuda
      await _supabase.from('transacciones_billetera').insert({
        'id_billetera': billetera.id,
        'tipo': 'deuda',
        'monto': nuevaDeuda - (billetera.deuda ?? 0.0),
        'descripcion': descripcion,
      });

      // Actualizar deuda
      await _supabase
          .from('billeteras')
          .update({
            'deuda': nuevaDeuda,
            'fecha_actualizacion': DateTime.now().toIso8601String(),
          })
          .eq('id', billetera.id);

      print('💰 Deuda actualizada: ${billetera.deuda ?? 0.0} -> $nuevaDeuda');
    } catch (e) {
      print('❌ Error actualizando deuda: $e');
      rethrow;
    }
  }

  // Agregar deuda a la billetera
  Future<void> agregarDeuda({
    required double cantidad,
    required String descripcion,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      final nuevaDeuda = (billetera.deuda ?? 0.0) + cantidad;
      await actualizarDeuda(nuevaDeuda: nuevaDeuda, descripcion: descripcion);
    } catch (e) {
      rethrow;
    }
  }

  // Reducir deuda de la billetera
  Future<void> reducirDeuda({
    required double cantidad,
    required String descripcion,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      final deudaActual = billetera.deuda ?? 0.0;
      final nuevaDeuda = (deudaActual - cantidad).clamp(0.0, double.infinity);

      await actualizarDeuda(nuevaDeuda: nuevaDeuda, descripcion: descripcion);
    } catch (e) {
      rethrow;
    }
  }

  // Verificar si el usuario puede realizar una compra a crédito
  Future<Map<String, dynamic>> verificarCreditoDisponible({
    required double montoCompra,
  }) async {
    try {
      final billetera = await obtenerBilletera();
      if (billetera == null) {
        return {
          'puedeComprar': false,
          'razon': 'billetera_no_encontrada',
          'mensaje': 'Billetera no encontrada',
        };
      }

      // Verificar si la billetera está activa
      if (billetera.estado != 'activo') {
        return {
          'puedeComprar': false,
          'razon': 'billetera_inactiva',
          'mensaje': 'La billetera no está activa',
        };
      }

      // Verificar límite de transacción - deshabilitado para crédito ilimitado
      // if (montoCompra > billetera.limiteTransaccion) {
      //   return {
      //     'puedeComprar': false,
      //     'razon': 'limite_transaccion_excedido',
      //     'mensaje': 'El monto excede el límite de transacción',
      //   };
      // }

      // Verificar si hay crédito aprobado (esto requeriría verificar la tabla créditos)
      // Por ahora, asumimos que si la billetera está activa, puede usar crédito

      return {
        'puedeComprar': true,
        'mensaje': 'Crédito disponible',
        'datos': {
          'deudaActual': billetera.deuda ?? 0.0,
          'saldoActual': billetera.saldo,
          'limiteDiario': billetera.limiteDiario,
          'limiteTransaccion': billetera.limiteTransaccion,
        },
      };
    } catch (e) {
      return {
        'puedeComprar': false,
        'razon': 'error_verificacion',
        'mensaje': 'Error al verificar el crédito: $e',
      };
    }
  }

  // Realizar compra a crédito
  Future<void> realizarCompraCredito({
    required double monto,
    required String descripcion,
    int? idVenta,
  }) async {
    try {
      // Verificar crédito disponible
      final verificacion = await verificarCreditoDisponible(montoCompra: monto);
      if (!verificacion['puedeComprar']) {
        throw Exception(verificacion['mensaje']);
      }

      final billetera = await obtenerBilletera();
      if (billetera == null) throw Exception('Billetera no encontrada');

      // Crear transacción de compra a crédito
      await _supabase.from('transacciones_billetera').insert({
        'id_billetera': billetera.id,
        'tipo': 'compra_credito',
        'monto': -monto,
        'descripcion': descripcion,
        'id_venta': idVenta,
      });

      // Agregar a la deuda
      await agregarDeuda(
        cantidad: monto,
        descripcion: 'Compra a crédito: $descripcion',
      );

      // Crear notificación de compra a crédito
      await _notificationService.notificarCompraCredito(
        monto: monto,
        descripcion: descripcion,
      );

      print('💰 Compra a crédito realizada: \$${monto.toStringAsFixed(2)}');
    } catch (e) {
      print('❌ Error realizando compra a crédito: $e');
      rethrow;
    }
  }
}
