import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../services/credit_service.dart';

class CreditProvider with ChangeNotifier {
  final CreditService _creditService = CreditService();
  final SupabaseClient _supabase = SupabaseConfig.supabase;

  bool _tieneCreditoAprobado = false;
  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic>? _creditoInfo;

  // Getters
  bool get tieneCreditoAprobado => _tieneCreditoAprobado;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get creditoInfo => _creditoInfo;

  // Verificar si el usuario tiene crédito aprobado
  Future<void> verificarCreditoAprobado() async {
    try {
      _setLoading(true);
      _clearError();

      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      // Primero obtener el id numérico del usuario desde usuarios_app
      final usuarioAppResponse = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (usuarioAppResponse == null) {
        throw Exception('Usuario no encontrado en la base de datos');
      }

      final idUsuarioApp = usuarioAppResponse['id'];
      print(
        '🔍 Verificando crédito para usuario app ID: $idUsuarioApp (UUID: ${user.id})',
      );

      final resultado = await _creditService.verificarCreditoAprobado(
        idUsuarioApp.toString(),
      );

      print('📊 Resultado verificación crédito: $resultado');

      if (resultado['success']) {
        _tieneCreditoAprobado = resultado['tieneCredito'] ?? false;
        _creditoInfo = resultado['credito'];
        print('✅ Crédito aprobado: $_tieneCreditoAprobado');
        print('📋 Info crédito: $_creditoInfo');
      } else {
        print('❌ Error en verificación: ${resultado['message']}');
        throw Exception(resultado['message'] ?? 'Error al verificar crédito');
      }
    } catch (e) {
      print('💥 Error en verificarCreditoAprobado: $e');
      _setError(e.toString());
      _tieneCreditoAprobado = false;
      _creditoInfo = null;
    } finally {
      _setLoading(false);
    }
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
}
