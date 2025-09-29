import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

class ImageService {
  final SupabaseClient _supabase = SupabaseConfig.supabase;
  final ImagePicker _picker = ImagePicker();

  /// Seleccionar imagen desde galería o cámara
  Future<File?> pickImage({
    ImageSource source = ImageSource.gallery,
    int? maxWidth,
    int? maxHeight,
    int? imageQuality,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: maxWidth?.toDouble(),
        maxHeight: maxHeight?.toDouble(),
        imageQuality: imageQuality ?? 85,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('❌ Error seleccionando imagen: $e');
      return null;
    }
  }

  /// Subir imagen a Supabase Storage
  Future<String?> uploadImage({
    required File imageFile,
    required String bucketName,
    required String fileName,
  }) async {
    try {
      // Leer el archivo como bytes
      final bytes = await imageFile.readAsBytes();

      // Subir a Supabase Storage
      final response = await _supabase.storage
          .from(bucketName)
          .uploadBinary(fileName, bytes);

      if (response.isNotEmpty) {
        // Obtener URL pública de la imagen
        final publicUrl = _supabase.storage
            .from(bucketName)
            .getPublicUrl(fileName);

        print('✅ Imagen subida exitosamente: $publicUrl');
        return publicUrl;
      }
      return null;
    } catch (e) {
      print('❌ Error subiendo imagen: $e');
      return null;
    }
  }

  /// Subir avatar del usuario
  Future<String?> uploadAvatar({
    required File imageFile,
    required String userId,
  }) async {
    try {
      // Generar nombre único para el archivo
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final extension = path.extension(imageFile.path);
      final fileName = 'avatar_${userId}_$timestamp$extension';

      // Subir imagen al bucket de imágenes faciales (mismo que verificación facial)
      final imageUrl = await uploadImage(
        imageFile: imageFile,
        bucketName: 'face-images',
        fileName: fileName,
      );

      return imageUrl;
    } catch (e) {
      print('❌ Error subiendo avatar: $e');
      return null;
    }
  }

  /// Actualizar avatar del usuario en la base de datos
  Future<bool> updateUserAvatar({
    required String userId,
    required String avatarUrl,
  }) async {
    try {
      print('🔄 Actualizando avatar para usuario: $userId');
      print('🔄 Nueva URL del avatar: $avatarUrl');

      final response = await _supabase
          .from('usuarios_app')
          .update({
            'avatar_url': avatarUrl,
            'fecha_actualizacion': DateTime.now().toIso8601String(),
          })
          .eq('id_auth_supabase', userId)
          .select();

      print('🔄 Respuesta de Supabase: $response');

      if (response.isNotEmpty) {
        print('✅ Avatar actualizado en la base de datos');
        print('✅ Datos actualizados: ${response.first}');

        // Verificar que el avatar_url se actualizó correctamente
        final updatedAvatarUrl = response.first['avatar_url'];
        if (updatedAvatarUrl == avatarUrl) {
          print('✅ Verificación exitosa: avatar_url coincide');
          return true;
        } else {
          print(
            '❌ Error: avatar_url no coincide. Esperado: $avatarUrl, Obtenido: $updatedAvatarUrl',
          );
          return false;
        }
      } else {
        print('❌ No se encontró el usuario con id_auth_supabase: $userId');
        return false;
      }
    } catch (e) {
      print('❌ Error actualizando avatar en BD: $e');
      return false;
    }
  }

  /// Eliminar avatar anterior del storage
  Future<void> deleteOldAvatar(String avatarUrl) async {
    try {
      // Extraer el nombre del archivo de la URL
      final uri = Uri.parse(avatarUrl);
      final fileName = path.basename(uri.path);

      await _supabase.storage.from('face-images').remove([fileName]);

      print('✅ Avatar anterior eliminado');
    } catch (e) {
      print('❌ Error eliminando avatar anterior: $e');
    }
  }

  /// Procesar imagen para avatar (redimensionar si es necesario)
  Future<File?> processImageForAvatar(File imageFile) async {
    try {
      // Para simplificar, retornamos el archivo original
      // En una implementación más avanzada, aquí se podría redimensionar la imagen
      return imageFile;
    } catch (e) {
      print('❌ Error procesando imagen: $e');
      return null;
    }
  }

  /// Mostrar diálogo de selección de fuente de imagen
  Future<ImageSource?> showImageSourceDialog(BuildContext context) async {
    return await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Seleccionar Imagen',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildSourceOption(
                  context,
                  icon: Icons.camera_alt,
                  label: 'Cámara',
                  source: ImageSource.camera,
                ),
                _buildSourceOption(
                  context,
                  icon: Icons.photo_library,
                  label: 'Galería',
                  source: ImageSource.gallery,
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required ImageSource source,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pop(context, source),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A8A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(40),
            ),
            child: Icon(icon, size: 40, color: const Color(0xFF1E3A8A)),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  /// Validar tamaño y formato de imagen
  bool validateImage(File imageFile) {
    try {
      // Verificar que el archivo existe
      if (!imageFile.existsSync()) {
        return false;
      }

      // Verificar tamaño del archivo (máximo 5MB)
      final fileSizeInBytes = imageFile.lengthSync();
      const maxSizeInBytes = 5 * 1024 * 1024; // 5MB

      if (fileSizeInBytes > maxSizeInBytes) {
        return false;
      }

      // Verificar extensión del archivo
      final extension = path.extension(imageFile.path).toLowerCase();
      const allowedExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

      if (!allowedExtensions.contains(extension)) {
        return false;
      }

      return true;
    } catch (e) {
      print('❌ Error validando imagen: $e');
      return false;
    }
  }

  /// Obtener mensaje de error de validación
  String getValidationErrorMessage(File imageFile) {
    if (!imageFile.existsSync()) {
      return 'El archivo no existe';
    }

    final fileSizeInBytes = imageFile.lengthSync();
    const maxSizeInBytes = 5 * 1024 * 1024; // 5MB

    if (fileSizeInBytes > maxSizeInBytes) {
      return 'La imagen es demasiado grande. Máximo 5MB';
    }

    final extension = path.extension(imageFile.path).toLowerCase();
    const allowedExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

    if (!allowedExtensions.contains(extension)) {
      return 'Formato no válido. Use JPG, PNG o WebP';
    }

    return 'Error desconocido';
  }
}
