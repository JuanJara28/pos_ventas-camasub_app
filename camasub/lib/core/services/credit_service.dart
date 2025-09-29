import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class CreditService {
  final String _baseUrl = SupabaseConfig.supabaseUrl;
  final String _apiKey = SupabaseConfig.supabaseAnonKey;
  final SupabaseClient _supabase = SupabaseConfig.supabase;

  /// Envía una solicitud de crédito
  Future<Map<String, dynamic>> solicitarCredito(
    Map<String, dynamic> solicitud,
  ) async {
    try {
      // Obtener el token de autenticación del usuario actual
      final session = _supabase.auth.currentSession;
      if (session == null) {
        return {'success': false, 'message': 'Usuario no autenticado'};
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/rest/v1/creditos'),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _apiKey,
          'Authorization': 'Bearer ${session.accessToken}',
          'Prefer': 'return=minimal',
        },
        body: json.encode(solicitud),
      );

      if (response.statusCode == 201) {
        return {'success': true, 'message': 'Solicitud enviada exitosamente'};
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Error al enviar la solicitud',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Obtiene el estado de la solicitud de crédito del usuario
  Future<Map<String, dynamic>> obtenerEstadoCredito(String userId) async {
    try {
      final session = _supabase.auth.currentSession;
      if (session == null) {
        return {'success': false, 'message': 'Usuario no autenticado'};
      }

      final response = await http.get(
        Uri.parse(
          '$_baseUrl/rest/v1/creditos?id_usuario_app=eq.$userId&order=fecha_solicitud.desc&limit=1',
        ),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _apiKey,
          'Authorization': 'Bearer ${session.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          return {'success': true, 'solicitud': data[0]};
        } else {
          return {'success': true, 'solicitud': null};
        }
      } else {
        return {
          'success': false,
          'message': 'Error al obtener el estado del crédito',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Obtiene el historial de solicitudes de crédito del usuario
  Future<Map<String, dynamic>> obtenerHistorialCreditos(String userId) async {
    try {
      final session = _supabase.auth.currentSession;
      if (session == null) {
        return {'success': false, 'message': 'Usuario no autenticado'};
      }

      final response = await http.get(
        Uri.parse(
          '$_baseUrl/rest/v1/creditos?id_usuario_app=eq.$userId&order=fecha_solicitud.desc',
        ),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _apiKey,
          'Authorization': 'Bearer ${session.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {'success': true, 'solicitudes': data};
      } else {
        return {
          'success': false,
          'message': 'Error al obtener el historial de créditos',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Verifica si el usuario tiene crédito aprobado
  Future<Map<String, dynamic>> verificarCreditoAprobado(
    String idUsuarioApp,
  ) async {
    try {
      final session = _supabase.auth.currentSession;
      if (session == null) {
        return {'success': false, 'message': 'Usuario no autenticado'};
      }

      final url =
          '$_baseUrl/rest/v1/creditos?id_usuario_app=eq.$idUsuarioApp&estado=eq.aprobado&order=fecha_aprobacion.desc&limit=1';
      print('🌐 URL consulta créditos: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _apiKey,
          'Authorization': 'Bearer ${session.accessToken}',
        },
      );

      print('📡 Respuesta HTTP: ${response.statusCode}');
      print('📄 Body respuesta: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          return {'success': true, 'tieneCredito': true, 'credito': data[0]};
        } else {
          return {'success': true, 'tieneCredito': false};
        }
      } else {
        return {'success': false, 'message': 'Error al verificar el crédito'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Obtiene la deuda actual del usuario desde la billetera
  Future<Map<String, dynamic>> obtenerDeudaActual(String userId) async {
    try {
      final session = _supabase.auth.currentSession;
      if (session == null) {
        return {'success': false, 'message': 'Usuario no autenticado'};
      }

      final response = await http.get(
        Uri.parse(
          '$_baseUrl/rest/v1/billeteras?id_usuario_app=eq.$userId&select=deuda,saldo',
        ),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _apiKey,
          'Authorization': 'Bearer ${session.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          return {
            'success': true,
            'deuda': data[0]['deuda'] ?? 0,
            'saldo': data[0]['saldo'] ?? 0,
          };
        } else {
          return {'success': true, 'deuda': 0, 'saldo': 0};
        }
      } else {
        return {
          'success': false,
          'message': 'Error al obtener la deuda actual',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  /// Verifica si el usuario ya tiene una solicitud de crédito (pendiente o aprobada)
  Future<Map<String, dynamic>> verificarSolicitudExistente(
    String userId,
  ) async {
    try {
      final session = _supabase.auth.currentSession;
      if (session == null) {
        return {'success': false, 'message': 'Usuario no autenticado'};
      }

      final response = await http.get(
        Uri.parse(
          '$_baseUrl/rest/v1/creditos?id_usuario_app=eq.$userId&estado=in.(pendiente,aprobado)&order=fecha_solicitud.desc&limit=1',
        ),
        headers: {
          'Content-Type': 'application/json',
          'apikey': _apiKey,
          'Authorization': 'Bearer ${session.accessToken}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List && data.isNotEmpty) {
          return {
            'success': true,
            'tieneSolicitud': true,
            'solicitud': data[0],
            'estado': data[0]['estado'],
          };
        } else {
          return {'success': true, 'tieneSolicitud': false, 'solicitud': null};
        }
      } else {
        return {
          'success': false,
          'message': 'Error al verificar la solicitud existente',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }
}
