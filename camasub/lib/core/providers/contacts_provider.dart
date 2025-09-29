import 'package:flutter/material.dart';
import '../services/contacts_service.dart';
import '../models/contacto_model.dart';

class ContactsProvider with ChangeNotifier {
  final ContactsService _contactsService = ContactsService();

  List<Map<String, dynamic>> _usuariosEncontrados = [];
  List<ContactoModel> _contactosGuardados = [];
  bool _isLoading = false;
  bool _isLoadingContactos = false;
  String? _errorMessage;
  String _queryBusqueda = '';

  // Getters
  List<Map<String, dynamic>> get usuariosEncontrados => _usuariosEncontrados;
  List<ContactoModel> get contactosGuardados => _contactosGuardados;
  bool get isLoading => _isLoading;
  bool get isLoadingContactos => _isLoadingContactos;
  String? get errorMessage => _errorMessage;
  String get queryBusqueda => _queryBusqueda;

  // Obtener todos los usuarios disponibles
  Future<void> cargarTodosLosUsuarios() async {
    try {
      _setLoading(true);
      _clearError();

      _usuariosEncontrados = await _contactsService.obtenerTodosLosUsuarios();
      notifyListeners();
    } catch (e) {
      _setError('Error cargando usuarios: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Buscar usuarios por email
  Future<void> buscarUsuarios(String email) async {
    try {
      _setLoading(true);
      _clearError();
      _queryBusqueda = email;

      if (email.isEmpty) {
        _usuariosEncontrados = [];
        notifyListeners();
        return;
      }

      _usuariosEncontrados = await _contactsService.buscarUsuariosPorEmail(
        email,
      );
      notifyListeners();
    } catch (e) {
      _setError('Error buscando usuarios: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Cargar contactos guardados
  Future<void> cargarContactosGuardados() async {
    try {
      _setLoadingContactos(true);
      _clearError();

      print('🔍 Cargando contactos guardados...');
      _contactosGuardados = await _contactsService.obtenerContactosGuardados();
      print('📋 Contactos cargados: ${_contactosGuardados.length}');

      for (var contacto in _contactosGuardados) {
        print('👤 Contacto: ${contacto.nombreCompleto} - ${contacto.email}');
      }

      notifyListeners();
    } catch (e) {
      print('❌ Error cargando contactos: $e');
      _setError('Error cargando contactos: $e');
    } finally {
      _setLoadingContactos(false);
    }
  }

  // Agregar contacto a la lista
  Future<bool> agregarContacto(Map<String, dynamic> usuario) async {
    try {
      _setLoading(true);
      _clearError();

      print(
        '➕ Agregando contacto: ${usuario['nombres']} - ${usuario['email']}',
      );
      await _contactsService.agregarContacto(usuario);
      print('✅ Contacto agregado exitosamente');

      // Recargar contactos guardados
      print('🔄 Recargando lista de contactos...');
      await cargarContactosGuardados();

      return true;
    } catch (e) {
      print('❌ Error agregando contacto: $e');
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Eliminar contacto de la lista
  Future<bool> eliminarContacto(int idContacto) async {
    try {
      _setLoading(true);
      _clearError();

      final success = await _contactsService.eliminarContacto(idContacto);

      if (success) {
        // Recargar contactos guardados
        await cargarContactosGuardados();
      }

      return success;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Verificar si un usuario ya está en los contactos
  Future<bool> esContactoGuardado(int idUsuarioContacto) async {
    try {
      return await _contactsService.esContactoGuardado(idUsuarioContacto);
    } catch (e) {
      return false;
    }
  }

  // Limpiar búsqueda
  void limpiarBusqueda() {
    _usuariosEncontrados = [];
    _queryBusqueda = '';
    _clearError();
    notifyListeners();
  }

  // Método de diagnóstico
  Future<Map<String, dynamic>> diagnosticarConexion() async {
    try {
      return await _contactsService.diagnosticarConexion();
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  // Método temporal para agregar usuarios de prueba
  Future<bool> agregarUsuariosDePrueba() async {
    try {
      return await _contactsService.agregarUsuariosDePrueba();
    } catch (e) {
      print('Error agregando usuarios de prueba: $e');
      return false;
    }
  }

  // Método temporal para probar búsqueda con emails específicos
  Future<void> probarBusquedaConEmailsReales() async {
    try {
      await _contactsService.probarBusquedaConEmailsReales();
    } catch (e) {
      print('Error probando búsqueda: $e');
    }
  }

  // Funciones auxiliares
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setLoadingContactos(bool loading) {
    _isLoadingContactos = loading;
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
}
