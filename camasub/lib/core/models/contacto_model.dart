class ContactoModel {
  final int? id;
  final String idUsuarioApp;
  final String nombres;
  final String apellidos;
  final String email;
  final String? avatarUrl;
  final DateTime fechaAgregado;

  ContactoModel({
    this.id,
    required this.idUsuarioApp,
    required this.nombres,
    required this.apellidos,
    required this.email,
    this.avatarUrl,
    required this.fechaAgregado,
  });

  factory ContactoModel.fromJson(Map<String, dynamic> json) {
    return ContactoModel(
      id: json['id'],
      idUsuarioApp: json['id_usuario_app'].toString(),
      nombres: json['nombres'] ?? '',
      apellidos: json['apellidos'] ?? '',
      email: json['email'] ?? '',
      avatarUrl: json['avatar_url'],
      fechaAgregado: DateTime.parse(json['fecha_agregado']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_usuario_app': idUsuarioApp,
      'nombres': nombres,
      'apellidos': apellidos,
      'email': email,
      'avatar_url': avatarUrl,
      'fecha_agregado': fechaAgregado.toIso8601String(),
    };
  }

  String get nombreCompleto => '$nombres $apellidos'.trim();

  ContactoModel copyWith({
    int? id,
    String? idUsuarioApp,
    String? nombres,
    String? apellidos,
    String? email,
    String? avatarUrl,
    DateTime? fechaAgregado,
  }) {
    return ContactoModel(
      id: id ?? this.id,
      idUsuarioApp: idUsuarioApp ?? this.idUsuarioApp,
      nombres: nombres ?? this.nombres,
      apellidos: apellidos ?? this.apellidos,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      fechaAgregado: fechaAgregado ?? this.fechaAgregado,
    );
  }

  @override
  String toString() {
    return 'ContactoModel(id: $id, nombre: $nombreCompleto, email: $email)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ContactoModel && other.email == email;
  }

  @override
  int get hashCode => email.hashCode;
}
