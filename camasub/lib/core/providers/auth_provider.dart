import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/face_verification_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FaceVerificationService _faceService = FaceVerificationService();

  UserModel? _user;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _errorMessage;
  bool get isAuthenticated => _user != null;
  bool get requiresFaceVerification =>
      _user != null && !_user!.verificacionFacialCompleta;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    // Escuchar cambios en el estado de autenticación
    _authService.authStateChanges.listen((AuthState data) async {
      if (data.session?.user != null) {
        // Solo cargar perfil si ya existe, NO crear automáticamente
        await _loadUserProfile();
      } else {
        _user = null;
        notifyListeners();
      }
    });

    // Cargar usuario actual si ya está autenticado
    if (_authService.currentUser != null) {
      _loadUserProfile();
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      final userProfile = await _authService.getUserProfile();
      if (userProfile != null) {
        _user = userProfile;
      } else {
        // Usuario no existe en la base de datos, crear usuario temporal
        final supabaseUser = _authService.currentUser;
        if (supabaseUser != null) {
          _user = UserModel(
            id: 0, // Temporal hasta crear el perfil real
            idAuthSupabase: supabaseUser.id,
            email: supabaseUser.email ?? '',
            nombres:
                supabaseUser.userMetadata?['full_name']?.split(' ').first ??
                'Usuario',
            apellidos:
                supabaseUser.userMetadata?['full_name']
                    ?.split(' ')
                    .skip(1)
                    .join(' ') ??
                '',
            telefono: supabaseUser.userMetadata?['phone'] ?? '',
            documentoIdentidad: '',
            fechaNacimiento: null,
            avatarUrl:
                supabaseUser.userMetadata?['avatar_url'] ??
                supabaseUser.userMetadata?['picture'],
            estado: 'activo',
            fechaCreacion: DateTime.now(),
            fechaActualizacion: DateTime.now(),
            fechaVerificacion: null,
            verificado: false,
            fotoFacialUrl: null,
            verificacionFacialCompleta: false,
          );
        }
      }
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      _clearError();

      final response = await _authService.signInWithGoogle();

      if (response.user != null) {
        // Solo verificar si el usuario ya existe, NO crear perfil aún
        final existingUser = await _authService.checkUserExists(
          response.user!.id,
        );

        if (existingUser) {
          // Usuario existente, cargar perfil directamente
          await _loadUserProfile();
        } else {
          // Usuario nuevo, NO crear perfil aún - ir directo a verificación facial
          // El perfil se creará después de completar la verificación facial
          _user = UserModel(
            id: 0, // Temporal hasta crear el perfil real
            idAuthSupabase: response.user!.id,
            email: response.user!.email ?? '',
            nombres:
                response.user!.userMetadata?['full_name']?.split(' ').first ??
                'Usuario',
            apellidos:
                response.user!.userMetadata?['full_name']
                    ?.split(' ')
                    .skip(1)
                    .join(' ') ??
                '',
            telefono: response.user!.userMetadata?['phone'] ?? '',
            documentoIdentidad: '',
            fechaNacimiento: null,
            avatarUrl:
                response.user!.userMetadata?['avatar_url'] ??
                response.user!.userMetadata?['picture'],
            estado: 'activo',
            fechaCreacion: DateTime.now(),
            fechaActualizacion: DateTime.now(),
            fechaVerificacion: null,
            verificado: false,
            fotoFacialUrl: null,
            verificacionFacialCompleta: false,
          );
        }
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(_getErrorMessage(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _user = null;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<bool> updateProfile({
    String? nombres,
    String? telefono,
    String? documentoIdentidad,
  }) async {
    try {
      _setLoading(true);
      _clearError();

      await _authService.updateProfile(
        nombres: nombres,
        telefono: telefono,
        documentoIdentidad: documentoIdentidad,
      );

      await _loadUserProfile();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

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

  String _getErrorMessage(String error) {
    print('Error completo: $error'); // Para debug

    if (error.contains('sign_in_failed')) {
      return 'Error al iniciar sesión con Google. Inténtalo nuevamente.';
    } else if (error.contains('cancelled')) {
      return 'Inicio de sesión cancelado.';
    } else if (error.contains('network')) {
      return 'Error de red. Verifica tu conexión a Internet.';
    } else if (error.contains('ApiException')) {
      return 'Error de configuración. Contacta al administrador.';
    } else if (error.contains('PostgrestException')) {
      return 'Error de base de datos. Contacta al administrador.';
    }
    return 'Error inesperado. Inténtalo nuevamente.';
  }

  void clearError() {
    _clearError();
  }

  /// Recarga el perfil del usuario (útil después de completar verificación facial)
  Future<void> reloadUserProfile() async {
    await _loadUserProfile();
  }

  /// Verifica si el usuario necesita completar verificación facial
  Future<bool> checkFaceVerificationRequired() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return false;

      final hasCompleted = await _faceService.hasCompletedFaceVerification(
        user.id,
      );
      return !hasCompleted;
    } catch (e) {
      return false;
    }
  }

  /// Crea el usuario en la base de datos después de completar la verificación facial
  Future<void> createUserAfterFaceVerification() async {
    try {
      final user = _authService.currentUser;
      if (user == null) return;

      await _authService.crearPerfilCompletoDespuesDeVerificacion(user);
      await _loadUserProfile();
    } catch (e) {
      _setError('Error creando usuario: $e');
    }
  }
}
