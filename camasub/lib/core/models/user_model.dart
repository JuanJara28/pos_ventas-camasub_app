class UserModel {
  final int id;
  final String idAuthSupabase;
  final String nombres;
  final String apellidos;
  final String email;
  final String telefono;
  final String documentoIdentidad;
  final DateTime? fechaNacimiento;
  final String? avatarUrl;
  final String estado;
  final bool verificado;
  final String? fotoFacialUrl;
  final bool verificacionFacialCompleta;
  final DateTime? fechaVerificacion;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;

  UserModel({
    required this.id,
    required this.idAuthSupabase,
    required this.nombres,
    required this.apellidos,
    required this.email,
    required this.telefono,
    required this.documentoIdentidad,
    this.fechaNacimiento,
    this.avatarUrl,
    required this.estado,
    required this.verificado,
    this.fotoFacialUrl,
    required this.verificacionFacialCompleta,
    this.fechaVerificacion,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      idAuthSupabase: json['id_auth_supabase'] ?? '',
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      email: json['email'] ?? '',
      telefono: json['telefono'] ?? '',
      documentoIdentidad: json['documento_identidad'] ?? '',
      fechaNacimiento: json['fecha_nacimiento'] != null
          ? DateTime.parse(json['fecha_nacimiento'])
          : null,
      avatarUrl: json['avatar_url'],
      estado: json['estado'] ?? 'activo',
      verificado: json['verificado'] ?? false,
      fotoFacialUrl: json['foto_facial_url'],
      verificacionFacialCompleta: json['verificacion_facial_completa'] ?? false,
      fechaVerificacion: json['fecha_verificacion'] != null
          ? DateTime.parse(json['fecha_verificacion'])
          : null,
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.parse(json['fecha_creacion'])
          : DateTime.now(),
      fechaActualizacion: json['fecha_actualizacion'] != null
          ? DateTime.parse(json['fecha_actualizacion'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_auth_supabase': idAuthSupabase,
      'nombres': nombres,
      'apellidos': apellidos,
      'email': email,
      'telefono': telefono,
      'documento_identidad': documentoIdentidad,
      'fecha_nacimiento': fechaNacimiento?.toIso8601String(),
      'avatar_url': avatarUrl,
      'estado': estado,
      'verificado': verificado,
      'foto_facial_url': fotoFacialUrl,
      'verificacion_facial_completa': verificacionFacialCompleta,
      'fecha_verificacion': fechaVerificacion?.toIso8601String(),
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'fecha_actualizacion': fechaActualizacion.toIso8601String(),
    };
  }

  UserModel copyWith({
    int? id,
    String? idAuthSupabase,
    String? nombres,
    String? apellidos,
    String? email,
    String? telefono,
    String? documentoIdentidad,
    DateTime? fechaNacimiento,
    String? avatarUrl,
    String? estado,
    bool? verificado,
    String? fotoFacialUrl,
    bool? verificacionFacialCompleta,
    DateTime? fechaVerificacion,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return UserModel(
      id: id ?? this.id,
      idAuthSupabase: idAuthSupabase ?? this.idAuthSupabase,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      email: email ?? this.email,
      telefono: telefono ?? this.telefono,
      documentoIdentidad: documentoIdentidad ?? this.documentoIdentidad,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      estado: estado ?? this.estado,
      verificado: verificado ?? this.verificado,
      fotoFacialUrl: fotoFacialUrl ?? this.fotoFacialUrl,
      verificacionFacialCompleta:
          verificacionFacialCompleta ?? this.verificacionFacialCompleta,
      fechaVerificacion: fechaVerificacion ?? this.fechaVerificacion,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, nombres: $nombres, apellidos: $apellidos, email: $email, estado: $estado)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
