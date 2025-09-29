import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _service = ProductService();

  List<ProductModel> _productos = [];
  List<ProductModel> _masComprados = [];
  List<ProductModel> _resultadosBusqueda = [];
  bool _isLoading = false;
  String? _error;

  List<ProductModel> get productos => _productos;
  List<ProductModel> get masComprados => _masComprados;
  List<ProductModel> get resultadosBusqueda => _resultadosBusqueda;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> cargarInicial() async {
    try {
      _setLoading(true);
      _error = null;
      _productos = await _service.obtenerProductos(limit: 30);
      _masComprados = await _service.obtenerMasComprados(limit: 10);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refrescar() async {
    await cargarInicial();
  }

  Future<void> buscar(String term) async {
    try {
      _error = null;
      _setLoading(true);
      _resultadosBusqueda = await _service.buscarProductos(term, limit: 50);
    } catch (e) {
      _error = e.toString();
      _resultadosBusqueda = [];
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }
}
