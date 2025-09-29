import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class UsuarioService {
  final SupabaseClient _supabase = SupabaseConfig.supabase;

  /// Actualizar información del usuario en la tabla usuarios_app
  Future<void> actualizarPerfil({
    String? nombres,
    String? apellidos,
    String? telefono,
    String? documentoIdentidad,
    String? direccion,
    String? ciudad,
  }) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final updates = <String, dynamic>{};

      if (nombres != null && nombres.isNotEmpty) updates['nombres'] = nombres;
      if (apellidos != null && apellidos.isNotEmpty)
        updates['apellidos'] = apellidos;
      if (telefono != null && telefono.isNotEmpty)
        updates['telefono'] = telefono;
      if (documentoIdentidad != null && documentoIdentidad.isNotEmpty) {
        updates['documento_identidad'] = documentoIdentidad;
      }
      if (direccion != null && direccion.isNotEmpty)
        updates['direccion'] = direccion;
      if (ciudad != null && ciudad.isNotEmpty) updates['ciudad'] = ciudad;

      // Agregar fecha de actualización
      updates['fecha_actualizacion'] = DateTime.now().toIso8601String();

      if (updates.isNotEmpty) {
        final response = await _supabase
            .from('usuarios_app')
            .update(updates)
            .eq('id_auth_supabase', user.id)
            .select();

        if (response.isEmpty) {
          throw Exception('No se pudo actualizar el perfil');
        }

        print('✅ Perfil actualizado exitosamente');
      }
    } catch (e) {
      print('❌ Error actualizando perfil: $e');
      rethrow;
    }
  }

  /// Obtener información completa del usuario
  Future<Map<String, dynamic>?> obtenerPerfilCompleto() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final response = await _supabase
          .from('usuarios_app')
          .select('*')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      return response;
    } catch (e) {
      print('❌ Error obteniendo perfil: $e');
      return null;
    }
  }

  /// Verificar si el usuario tiene PIN configurado
  Future<bool> tienePinConfigurado() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      final response = await _supabase
          .from('billeteras')
          .select('pin')
          .eq('id_usuario_app', user.id)
          .maybeSingle();

      return response != null &&
          response['pin'] != null &&
          response['pin'].toString().isNotEmpty;
    } catch (e) {
      print('❌ Error verificando PIN: $e');
      return false;
    }
  }
}
