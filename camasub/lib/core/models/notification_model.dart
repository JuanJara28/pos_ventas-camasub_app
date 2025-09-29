class NotificationModel {
  final int id;
  final String titulo;
  final String mensaje;
  final String
  tipo; // 'transaccion', 'recarga', 'transferencia', 'pago', 'sistema'
  final bool leida;
  final DateTime fechaCreacion;
  final Map<String, dynamic>?
  datosExtra; // Datos adicionales como monto, id_transaccion, etc.

  NotificationModel({
    required this.id,
    required this.titulo,
    required this.mensaje,
    required this.tipo,
    this.leida = false,
    required this.fechaCreacion,
    this.datosExtra,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      titulo: json['titulo'] ?? 'Notificación',
      mensaje: json['mensaje'] ?? '',
      tipo: json['tipo'] ?? 'sistema',
      leida: json['leida'] ?? false,
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      datosExtra: json['datos_extra'] != null
          ? Map<String, dynamic>.from(json['datos_extra'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'mensaje': mensaje,
      'tipo': tipo,
      'leida': leida,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'datos_extra': datosExtra,
    };
  }

  NotificationModel copyWith({
    int? id,
    String? titulo,
    String? mensaje,
    String? tipo,
    bool? leida,
    DateTime? fechaCreacion,
    Map<String, dynamic>? datosExtra,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      mensaje: mensaje ?? this.mensaje,
      tipo: tipo ?? this.tipo,
      leida: leida ?? this.leida,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      datosExtra: datosExtra ?? this.datosExtra,
    );
  }
}
