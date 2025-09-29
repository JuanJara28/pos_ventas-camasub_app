import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../../core/services/image_service.dart';
import '../widgets/pin_verification_dialog.dart';

class AvatarChangeWidget extends StatefulWidget {
  final String? currentAvatarUrl;
  final VoidCallback? onAvatarChanged;

  const AvatarChangeWidget({
    super.key,
    this.currentAvatarUrl,
    this.onAvatarChanged,
  });

  @override
  State<AvatarChangeWidget> createState() => _AvatarChangeWidgetState();
}

class _AvatarChangeWidgetState extends State<AvatarChangeWidget> {
  final ImageService _imageService = ImageService();
  bool _isLoading = false;
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _isLoading ? null : _showChangeAvatarDialog,
      child: Stack(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: const Color(0xFF1E3A8A),
            backgroundImage:
                (widget.currentAvatarUrl != null &&
                    widget.currentAvatarUrl!.isNotEmpty)
                ? NetworkImage(widget.currentAvatarUrl!)
                : null,
            child:
                (widget.currentAvatarUrl == null ||
                    widget.currentAvatarUrl!.isEmpty)
                ? const Icon(
                    Icons.account_circle,
                    size: 80,
                    color: Colors.white,
                  )
                : null,
          ),
          if (_isLoading)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ),
            )
          else
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E3A8A),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showChangeAvatarDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(
          'Cambiar Foto de Perfil',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A8A),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.account_circle,
              size: 64,
              color: Color(0xFF1E3A8A),
            ),
            const SizedBox(height: 16),
            const Text(
              'Selecciona una nueva foto para tu perfil',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOptionButton(
                  icon: Icons.camera_alt,
                  label: 'Cámara',
                  onTap: () {
                    Navigator.pop(context);
                    _changeAvatar(ImageSource.camera);
                  },
                ),
                _buildOptionButton(
                  icon: Icons.photo_library,
                  label: 'Galería',
                  onTap: () {
                    Navigator.pop(context);
                    _changeAvatar(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A8A).withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(icon, size: 30, color: const Color(0xFF1E3A8A)),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _changeAvatar(ImageSource source) async {
    print('🔄 Iniciando cambio de avatar con fuente: $source');

    // Verificar si el usuario tiene PIN configurado
    final billeteraProvider = Provider.of<BilleteraProvider>(
      context,
      listen: false,
    );

    print('🔄 Verificando si el usuario tiene PIN configurado...');
    final tienePin = await billeteraProvider.tienePinConfigurado();
    print('🔄 Usuario tiene PIN: $tienePin');

    if (!tienePin) {
      print('❌ Usuario no tiene PIN configurado');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Debes configurar un PIN antes de cambiar tu foto'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    print('✅ Usuario tiene PIN, mostrando diálogo de verificación...');
    // Mostrar diálogo de verificación de PIN
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PinVerificationDialog(
        onPinVerified: () {
          print('✅ PIN verificado correctamente');
          Navigator.pop(context);
          _processImageSelection(source);
        },
        onCancel: () {
          print('❌ Verificación de PIN cancelada');
          // No hacer nada, solo cerrar el diálogo
        },
      ),
    );
  }

  void _processImageSelection(ImageSource source) async {
    print('🔄 _processImageSelection iniciado con fuente: $source');
    print('🔄 Widget montado: $mounted, Desechado: $_isDisposed');

    if (_isDisposed || !mounted) {
      print('❌ Widget no está disponible, cancelando proceso');
      return;
    }

    // Capturar el contexto y provider antes de las operaciones asíncronas
    final currentContext = context;
    final authProvider = Provider.of<AuthProvider>(
      currentContext,
      listen: false,
    );

    print('🔄 Iniciando proceso de carga...');
    setState(() {
      _isLoading = true;
    });

    if (!_isDisposed && mounted) {
      ScaffoldMessenger.of(currentContext).showSnackBar(
        const SnackBar(
          content: Text('🔄 Procesando imagen...'),
          backgroundColor: Colors.blue,
          duration: Duration(seconds: 2),
        ),
      );
    }

    try {
      // Seleccionar imagen
      final imageFile = await _imageService.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (imageFile == null) {
        if (!_isDisposed && mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(currentContext).showSnackBar(
            const SnackBar(
              content: Text('❌ No se seleccionó ninguna imagen'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      if (!_isDisposed && mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          const SnackBar(
            content: Text('✅ Imagen seleccionada, validando...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Validar imagen
      if (!_imageService.validateImage(imageFile)) {
        if (!_isDisposed && mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(currentContext).showSnackBar(
            SnackBar(
              content: Text(
                '❌ ${_imageService.getValidationErrorMessage(imageFile)}',
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }

      if (!_isDisposed && mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          const SnackBar(
            content: Text('✅ Imagen válida, subiendo...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Procesar imagen
      final processedImage = await _imageService.processImageForAvatar(
        imageFile,
      );
      if (processedImage == null) {
        if (!_isDisposed && mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(currentContext).showSnackBar(
            const SnackBar(
              content: Text('❌ Error procesando la imagen'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      // Obtener usuario actual
      final user = authProvider.user;
      if (user == null) {
        if (!_isDisposed && mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(currentContext).showSnackBar(
            const SnackBar(
              content: Text('❌ Usuario no autenticado'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      print('🔄 Usuario actual: ${user.idAuthSupabase}');
      print('🔄 Email del usuario: ${user.email}');

      if (!_isDisposed && mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          const SnackBar(
            content: Text('🔄 Subiendo imagen a Supabase...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Eliminar avatar anterior si existe
      if (widget.currentAvatarUrl != null &&
          widget.currentAvatarUrl!.isNotEmpty) {
        await _imageService.deleteOldAvatar(widget.currentAvatarUrl!);
      }

      // Subir nuevo avatar
      final avatarUrl = await _imageService.uploadAvatar(
        imageFile: processedImage,
        userId: user.idAuthSupabase,
      );

      if (avatarUrl == null) {
        if (!_isDisposed && mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(currentContext).showSnackBar(
            const SnackBar(
              content: Text('❌ Error subiendo la imagen a Supabase'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
        return;
      }

      if (!_isDisposed && mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          const SnackBar(
            content: Text('✅ Imagen subida, actualizando perfil...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }

      // Actualizar avatar en la base de datos
      print('🔄 Iniciando actualización en BD...');
      final success = await _imageService.updateUserAvatar(
        userId: user.idAuthSupabase,
        avatarUrl: avatarUrl,
      );

      print('🔄 Resultado de actualización: $success');

      if (success) {
        // Actualizar el usuario en el AuthProvider
        print('🔄 Recargando perfil del usuario...');
        await authProvider.reloadUserProfile();

        // Notificar que el avatar cambió
        if (widget.onAvatarChanged != null) {
          widget.onAvatarChanged!();
        }

        if (!_isDisposed && mounted) {
          ScaffoldMessenger.of(currentContext).showSnackBar(
            const SnackBar(
              content: Text('🎉 ¡Foto de perfil actualizada con éxito!'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        if (!_isDisposed && mounted) {
          ScaffoldMessenger.of(currentContext).showSnackBar(
            const SnackBar(
              content: Text('❌ Error actualizando la foto en la base de datos'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      print('❌ Error general: $e');
      if (!_isDisposed && mounted) {
        ScaffoldMessenger.of(currentContext).showSnackBar(
          SnackBar(
            content: Text('❌ Error inesperado: $e'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (!_isDisposed && mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
