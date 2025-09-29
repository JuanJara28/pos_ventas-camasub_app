import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/product_model.dart';

class ProductService {
  final SupabaseClient _supabase = SupabaseConfig.supabase;

  Future<List<ProductModel>> obtenerProductos({
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await _supabase
        .from('productos')
        .select('id, nombre, precio_venta, codigo_barras, codigo_interno')
        .order('nombre', ascending: true)
        .range(offset, offset + limit - 1);
    return response.map<ProductModel>((j) => ProductModel.fromJson(j)).toList();
  }

  Future<List<ProductModel>> buscarProductos(
    String term, {
    int limit = 50,
  }) async {
    if (term.trim().isEmpty) return [];
    final query = term.trim();
    final response = await _supabase
        .from('productos')
        .select('id, nombre, precio_venta, codigo_barras, codigo_interno')
        .or(
          'nombre.ilike.%$query%,codigo_barras.ilike.%$query%,codigo_interno.ilike.%$query%',
        )
        .order('nombre')
        .limit(limit);
    return response.map<ProductModel>((j) => ProductModel.fromJson(j)).toList();
  }

  Future<List<ProductModel>> obtenerMasComprados({int limit = 20}) async {
    final response = await _supabase
        .from('detalle_venta')
        .select('id_producto, cantidad, productos(id, nombre, precio_venta)')
        .order('cantidad', ascending: false)
        .limit(limit);

    final List<ProductModel> items = [];
    for (final row in response) {
      final p = row['productos'];
      if (p != null) {
        items.add(
          ProductModel(
            id: p['id'],
            nombre: p['nombre'] ?? '-',
            precioVenta: (p['precio_venta'] as num?)?.toDouble() ?? 0.0,
            codigoBarras: null,
            codigoInterno: null,
          ),
        );
      }
    }
    return items;
  }
}
