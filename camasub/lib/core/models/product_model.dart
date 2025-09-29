class ProductModel {
  final int id;
  final String nombre;
  final double precioVenta;
  final String? codigoBarras;
  final String? codigoInterno;

  ProductModel({
    required this.id,
    required this.nombre,
    required this.precioVenta,
    this.codigoBarras,
    this.codigoInterno,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      nombre: json['nombre'] ?? '-',
      precioVenta: (json['precio_venta'] as num?)?.toDouble() ?? 0.0,
      codigoBarras: json['codigo_barras']?.toString(),
      codigoInterno: json['codigo_interno']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'precio_venta': precioVenta,
      'codigo_barras': codigoBarras,
      'codigo_interno': codigoInterno,
    };
  }
}
