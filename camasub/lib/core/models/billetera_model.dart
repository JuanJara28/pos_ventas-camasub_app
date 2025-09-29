class BilleteraModel {
  final int id;
  final String idUsuarioApp; // Cambiar de int a String para UUIDs
  final double saldo;
  final double? deuda; // Nuevo campo para la deuda
  final double limiteDiario;
  final double limiteTransaccion;
  final String estado;
  final DateTime fechaCreacion;
  final DateTime? ultimaActividad;

  BilleteraModel({
    required this.id,
    required this.idUsuarioApp,
    required this.saldo,
    this.deuda,
    this.limiteDiario = 500000.0,
    this.limiteTransaccion = 100000.0,
    required this.estado,
    required this.fechaCreacion,
    this.ultimaActividad,
  });

  factory BilleteraModel.fromJson(Map<String, dynamic> json) {
    return BilleteraModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      idUsuarioApp: json['id_usuario_app']
          .toString(), // Mantener como String para UUIDs
      saldo: (json['saldo'] as num).toDouble(),
      deuda: (json['deuda'] as num?)?.toDouble(),
      limiteDiario: (json['limite_diario'] as num?)?.toDouble() ?? 500000.0,
      limiteTransaccion:
          (json['limite_transaccion'] as num?)?.toDouble() ?? 100000.0,
      estado: json['estado'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      ultimaActividad: json['ultima_actividad'] != null
          ? DateTime.parse(json['ultima_actividad'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_usuario_app': idUsuarioApp.toString(),
      'saldo': saldo,
      'deuda': deuda,
      'limite_diario': limiteDiario,
      'limite_transaccion': limiteTransaccion,
      'estado': estado,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'ultima_actividad': ultimaActividad?.toIso8601String(),
    };
  }
}

class TransaccionModel {
  final int id;
  final int idBilletera;
  final String tipo;
  final double monto;
  final String descripcion;
  final int? idVenta;
  final DateTime fecha;
  final List<ProductoComprado>? productosComprados;

  TransaccionModel({
    required this.id,
    required this.idBilletera,
    required this.tipo,
    required this.monto,
    required this.descripcion,
    this.idVenta,
    required this.fecha,
    this.productosComprados,
  });

  factory TransaccionModel.fromJson(Map<String, dynamic> json) {
    List<ProductoComprado>? productosComprados;

    // Si hay productos comprados en el JSON, parsearlos
    if (json['productos_comprados'] != null) {
      productosComprados = (json['productos_comprados'] as List)
          .map((p) => ProductoComprado.fromJson(p))
          .toList();
    }

    return TransaccionModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      idBilletera: json['id_billetera'] is int
          ? json['id_billetera']
          : int.parse(json['id_billetera'].toString()),
      tipo: json['tipo'],
      monto: (json['monto'] as num).toDouble(),
      descripcion: json['descripcion'],
      idVenta: json['id_venta'] != null
          ? (json['id_venta'] is int
                ? json['id_venta']
                : int.parse(json['id_venta'].toString()))
          : null,
      fecha: DateTime.parse(json['fecha']),
      productosComprados: productosComprados,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_billetera': idBilletera,
      'tipo': tipo,
      'monto': monto,
      'descripcion': descripcion,
      'id_venta': idVenta,
      'fecha': fecha.toIso8601String(),
      'productos_comprados': productosComprados
          ?.map((p) => p.toJson())
          .toList(),
    };
  }
}

class QrPagoModel {
  final int id;
  final String codigoQr;
  final int idBilletera;
  final double monto;
  final String estado;
  final DateTime fechaExpiracion;
  final DateTime fechaCreacion;

  QrPagoModel({
    required this.id,
    required this.codigoQr,
    required this.idBilletera,
    required this.monto,
    required this.estado,
    required this.fechaExpiracion,
    required this.fechaCreacion,
  });

  factory QrPagoModel.fromJson(Map<String, dynamic> json) {
    return QrPagoModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      codigoQr: json['codigo_qr'],
      idBilletera: json['id_billetera'] is int
          ? json['id_billetera']
          : int.parse(json['id_billetera'].toString()),
      monto: (json['monto'] as num).toDouble(),
      estado: json['estado'],
      fechaExpiracion: DateTime.parse(json['fecha_expiracion']),
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codigo_qr': codigoQr,
      'id_billetera': idBilletera,
      'monto': monto,
      'estado': estado,
      'fecha_expiracion': fechaExpiracion.toIso8601String(),
      'fecha_creacion': fechaCreacion.toIso8601String(),
    };
  }
}

class ProductoComprado {
  final int id;
  final String nombre;
  final double cantidad;
  final double precioVenta;
  final double total;

  ProductoComprado({
    required this.id,
    required this.nombre,
    required this.cantidad,
    required this.precioVenta,
    required this.total,
  });

  factory ProductoComprado.fromJson(Map<String, dynamic> json) {
    return ProductoComprado(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nombre: json['nombre'] ?? '-',
      cantidad: (json['cantidad'] as num).toDouble(),
      precioVenta: (json['precio_venta'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'cantidad': cantidad,
      'precio_venta': precioVenta,
      'total': total,
    };
  }
}
