import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/user_model.dart';
import 'auth_service.dart';

class FaceVerificationService {
  final SupabaseClient _supabase = SupabaseConfig.supabase;
  final AuthService _authService = AuthService();

  /// Sube la imagen facial directamente a Supabase Storage
  Future<String> uploadFaceImage({
    required File imageFile,
    required UserModel user,
  }) async {
    try {
      // Generar nombre único para el archivo usando el ID de Supabase
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'face_${user.idAuthSupabase}_$timestamp.jpg';
      final filePath = 'face-verification/$fileName';

      // Leer el archivo como bytes
      final bytes = await imageFile.readAsBytes();

      // Subir a Supabase Storage
      await _supabase.storage
          .from('face-images') // Bucket para imágenes faciales
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      // Obtener URL pública
      final publicUrl = _supabase.storage
          .from('face-images')
          .getPublicUrl(filePath);

      // Crear el usuario en la base de datos DESPUÉS de subir la imagen
      await _createUserAfterFaceVerification(user, publicUrl);

      // Log para auditoría
      print('Imagen facial subida exitosamente: $fileName');
      print('URL pública: $publicUrl');

      return publicUrl;
    } catch (e) {
      throw Exception('Error subiendo imagen facial: $e');
    }
  }

  /// Crea el usuario en la base de datos después de completar la verificación facial
  Future<void> _createUserAfterFaceVerification(
    UserModel user,
    String imageUrl,
  ) async {
    try {
      final supabaseUser = _authService.currentUser;
      if (supabaseUser == null) {
        throw Exception('Usuario no autenticado');
      }

      // Crear el perfil completo en la base de datos
      await _authService.crearPerfilCompletoDespuesDeVerificacion(supabaseUser);

      // Obtener el ID del usuario recién creado
      final userResponse = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', supabaseUser.id)
          .single();

      final userId = userResponse['id'];

      // Actualizar con la información de verificación facial
      await _supabase
          .from('usuarios_app')
          .update({
            'foto_facial_url': imageUrl,
            'verificacion_facial_completa': true,
            'fecha_verificacion': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      print(
        '✅ Usuario creado y verificación facial completada para ID: $userId',
      );
    } catch (e) {
      throw Exception(
        'Error creando usuario después de verificación facial: $e',
      );
    }
  }

  /// Verifica si el usuario ya completó la verificación facial
  Future<bool> hasCompletedFaceVerification(String supabaseUserId) async {
    try {
      final response = await _supabase
          .from('usuarios_app')
          .select('verificacion_facial_completa')
          .eq('id_auth_supabase', supabaseUserId)
          .maybeSingle();

      return response?['verificacion_facial_completa'] ?? false;
    } catch (e) {
      print('Error verificando estado facial: $e');
      return false;
    }
  }

  /// Obtiene la información de verificación facial del usuario
  Future<Map<String, dynamic>?> getFaceVerificationInfo(
    String supabaseUserId,
  ) async {
    try {
      final response = await _supabase
          .from('usuarios_app')
          .select(
            'foto_facial_url, verificacion_facial_completa, fecha_verificacion',
          )
          .eq('id_auth_supabase', supabaseUserId)
          .maybeSingle();

      return response;
    } catch (e) {
      print('Error obteniendo info de verificación: $e');
      return null;
    }
  }

  /// Obtiene la URL de la imagen facial del usuario
  Future<String?> getFaceImageUrl(String supabaseUserId) async {
    try {
      final info = await getFaceVerificationInfo(supabaseUserId);
      return info?['foto_facial_url'];
    } catch (e) {
      print('Error obteniendo URL de imagen: $e');
      return null;
    }
  }

  /// Elimina la imagen facial del usuario (para resubir una nueva)
  Future<bool> deleteFaceImage(String supabaseUserId) async {
    try {
      // Obtener la URL actual
      final currentUrl = await getFaceImageUrl(supabaseUserId);
      if (currentUrl == null) return true;

      // Extraer el path del archivo de la URL
      final uri = Uri.parse(currentUrl);
      final pathSegments = uri.pathSegments;

      if (pathSegments.length >= 3) {
        final filePath = pathSegments
            .sublist(2)
            .join('/'); // Omitir /storage/v1/object/public/bucket-name

        // Eliminar de Storage
        await _supabase.storage.from('face-images').remove([filePath]);

        // Actualizar la base de datos
        await _supabase
            .from('usuarios_app')
            .update({
              'foto_facial_url': null,
              'verificacion_facial_completa': false,
            })
            .eq('id_auth_supabase', supabaseUserId);

        print('Imagen facial eliminada exitosamente');
        return true;
      }

      return false;
    } catch (e) {
      print('Error eliminando imagen facial: $e');
      return false;
    }
  }
}
