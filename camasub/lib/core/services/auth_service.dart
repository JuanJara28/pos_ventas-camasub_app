import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../config/supabase_config.dart';
import '../models/user_model.dart';
import 'billetera_service.dart';

class AuthService {
  final SupabaseClient _supabase = SupabaseConfig.supabase;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '903649950637-iabftg6gmli5ki1nshks14m4jl1iv0a8.apps.googleusercontent.com',
  );

  // Obtener usuario actual
  User? get currentUser => _supabase.auth.currentUser;

  // Stream del estado de autenticación
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Iniciar sesión con Google
  Future<AuthResponse> signInWithGoogle() async {
    try {
      // Iniciar sesión con Google
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Inicio de sesión cancelado');
      }

      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;

      if (accessToken == null || idToken == null) {
        throw Exception('Error obteniendo tokens de Google');
      }

      // Autenticar con Supabase usando tokens de Google
      final response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
      await _googleSignIn.signOut(); // También cerrar sesión de Google
    } catch (e) {
      rethrow;
    }
  }

  // Crear perfil completo después de autenticación exitosa
  Future<void> crearPerfilCompleto(User user) async {
    try {
      // Verificar si el usuario ya existe en usuarios_app
      final existingUser = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (existingUser != null) {
        print('✅ Usuario ya existe en usuarios_app: ${existingUser['id']}');
        return;
      }

      print('🆕 Creando nuevo perfil para usuario: ${user.email}');

      // Extraer nombres y apellidos del full_name
      String nombres = 'Usuario';
      String apellidos = '';

      final fullName =
          user.userMetadata?['full_name'] ?? user.userMetadata?['name'] ?? '';
      if (fullName.isNotEmpty) {
        final nameParts = fullName.split(' ');
        if (nameParts.length >= 2) {
          nombres = nameParts[0];
          apellidos = nameParts.sublist(1).join(' ');
        } else {
          nombres = fullName;
        }
      } else {
        nombres = user.email?.split('@').first ?? 'Usuario';
      }

      // Crear perfil completo en usuarios_app
      final userProfile = {
        'id_auth_supabase': user.id,
        'nombres': nombres,
        'apellidos': apellidos,
        'email': user.email,
        'telefono': user.userMetadata?['phone'] ?? '',
        'documento_identidad': '',
        'fecha_nacimiento': null,
        'avatar_url':
            user.userMetadata?['avatar_url'] ?? user.userMetadata?['picture'],
        'estado': 'activo',
        'verificado': false,
        'foto_facial_url': null,
        'verificacion_facial_completa': false,
        'fecha_verificacion': null,
      };

      final response = await _supabase
          .from('usuarios_app')
          .insert(userProfile)
          .select('id')
          .single();

      print('✅ Usuario app creado exitosamente: ${response['id']}');

      // Crear billetera usando el servicio de billetera
      final billeteraService = BilleteraService();
      await billeteraService.crearBilletera(
        idUsuarioApp: user.id, // Usar el ID del usuario autenticado
        saldoInicial: 0.0,
        limiteDiario: 500000.0,
        limiteTransaccion: 100000.0,
      );

      print('💰 Billetera creada para usuario: ${response['id']}');
    } catch (e) {
      print('❌ Error creando perfil: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      // Lanzar el error para que se pueda manejar en el AuthProvider
      rethrow;
    }
  }

  // Obtener perfil del usuario consultando directamente la tabla usuarios_app
  Future<UserModel?> getUserProfile() async {
    try {
      final user = currentUser;
      if (user == null) return null;

      print('🔄 Obteniendo perfil para usuario: ${user.id}');

      // Consultar directamente la tabla usuarios_app
      final response = await _supabase
          .from('usuarios_app')
          .select('*')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (response == null) {
        print('❌ No se encontró perfil del usuario en usuarios_app');
        return null;
      }

      print(
        '✅ Perfil encontrado: ${response['nombres']} ${response['apellidos']}',
      );
      print('✅ Avatar URL: ${response['avatar_url']}');

      return UserModel.fromJson(response);
    } catch (e) {
      print('❌ Error obteniendo perfil: $e');
      return null;
    }
  }

  // Actualizar perfil
  Future<void> updateProfile({
    String? nombres,
    String? telefono,
    String? documentoIdentidad,
  }) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      final updates = <String, dynamic>{};
      if (nombres != null) updates['nombres'] = nombres;
      if (telefono != null) updates['telefono'] = telefono;
      if (documentoIdentidad != null)
        updates['documento_identidad'] = documentoIdentidad;

      if (updates.isNotEmpty) {
        await _supabase
            .from('usuarios_app')
            .update(updates)
            .eq('id_auth_supabase', user.id);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Verificar si un usuario ya existe en la base de datos
  Future<bool> checkUserExists(String userId) async {
    try {
      final existingUser = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', userId)
          .maybeSingle();

      return existingUser != null;
    } catch (e) {
      print('Error verificando usuario existente: $e');
      return false;
    }
  }

  // Crear perfil completo después de completar verificación facial
  Future<void> crearPerfilCompletoDespuesDeVerificacion(User user) async {
    try {
      // Verificar si el usuario ya existe en usuarios_app
      final existingUser = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (existingUser != null) {
        print('✅ Usuario ya existe en usuarios_app: ${existingUser['id']}');
        return;
      }

      print('🆕 Creando nuevo perfil para usuario: ${user.email}');

      // Extraer nombres y apellidos del full_name
      String nombres = 'Usuario';
      String apellidos = '';

      final fullName =
          user.userMetadata?['full_name'] ?? user.userMetadata?['name'] ?? '';
      if (fullName.isNotEmpty) {
        final nameParts = fullName.split(' ');
        if (nameParts.length >= 2) {
          nombres = nameParts[0];
          apellidos = nameParts.sublist(1).join(' ');
        } else {
          nombres = fullName;
        }
      } else {
        nombres = user.email?.split('@').first ?? 'Usuario';
      }

      // Crear perfil completo en usuarios_app
      final userProfile = {
        'id_auth_supabase': user.id,
        'nombres': nombres,
        'apellidos': apellidos,
        'email': user.email,
        'telefono': user.userMetadata?['phone'] ?? '',
        'documento_identidad': '',
        'fecha_nacimiento': null,
        'avatar_url':
            user.userMetadata?['avatar_url'] ?? user.userMetadata?['picture'],
        'estado': 'activo',
        'verificado': false,
        'foto_facial_url': null,
        'verificacion_facial_completa': false,
        'fecha_verificacion': null,
      };

      final response = await _supabase
          .from('usuarios_app')
          .insert(userProfile)
          .select('id')
          .single();

      print('✅ Usuario app creado exitosamente: ${response['id']}');

      // Crear billetera usando el servicio de billetera
      final billeteraService = BilleteraService();
      await billeteraService.crearBilletera(
        idUsuarioApp: user.id, // Usar el ID del usuario autenticado
        saldoInicial: 0.0,
        limiteDiario: 1000000.0,
        limiteTransaccion: 500000.0,
      );

      print('💰 Billetera creada para usuario: ${response['id']}');
    } catch (e) {
      print('❌ Error creando perfil: $e');
      print('❌ Stack trace: ${StackTrace.current}');
      rethrow; // Lanzar el error para que se pueda manejar en el AuthProvider
    }
  }
}
