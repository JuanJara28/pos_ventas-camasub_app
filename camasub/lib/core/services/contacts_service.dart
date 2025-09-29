import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/contacto_model.dart';

class ContactsService {
  final SupabaseClient _supabase = SupabaseConfig.supabase;

  // Método temporal para probar búsqueda con emails específicos
  Future<void> probarBusquedaConEmailsReales() async {
    try {
      print('🔍 Probando búsqueda con emails reales...');

      final emailsPrueba = [
        'endersonlizarazo3@gmail.com',
        'enderson.lizarazo@solidaridadnetw',
        'joel',
        'enderson',
        'gmail.com',
        'solidaridadnetw',
      ];

      for (var email in emailsPrueba) {
        print('\n🔍 Probando búsqueda con: "$email"');
        final resultados = await buscarUsuariosPorEmail(email);
        print('📋 Resultados encontrados: ${resultados.length}');
        for (var usuario in resultados) {
          print(
            '   - ${usuario['nombres']} ${usuario['apellidos']} (${usuario['email']})',
          );
        }
      }
    } catch (e) {
      print('❌ Error probando búsqueda: $e');
    }
  }

  // Método temporal para agregar usuarios de prueba
  Future<bool> agregarUsuariosDePrueba() async {
    try {
      print('🔧 Agregando usuarios de prueba...');

      final usuariosPrueba = [
        {
          'id_auth_supabase': 'test-user-1',
          'nombres': 'María',
          'apellidos': 'González',
          'email': 'maria.gonzalez@test.com',
          'telefono': '3001234567',
          'documento_identidad': '12345678',
          'fecha_nacimiento': '1990-01-15',
          'avatar_url': null,
          'estado': 'activo',
          'verificado': false,
          'foto_facial_url': null,
          'verificacion_facial_completa': false,
          'fecha_verificacion': null,
        },
        {
          'id_auth_supabase': 'test-user-2',
          'nombres': 'Carlos',
          'apellidos': 'Rodríguez',
          'email': 'carlos.rodriguez@test.com',
          'telefono': '3007654321',
          'documento_identidad': '87654321',
          'fecha_nacimiento': '1985-05-20',
          'avatar_url': null,
          'estado': 'activo',
          'verificado': false,
          'foto_facial_url': null,
          'verificacion_facial_completa': false,
          'fecha_verificacion': null,
        },
        {
          'id_auth_supabase': 'test-user-3',
          'nombres': 'Ana',
          'apellidos': 'Martínez',
          'email': 'ana.martinez@test.com',
          'telefono': '3009876543',
          'documento_identidad': '11223344',
          'fecha_nacimiento': '1992-12-10',
          'avatar_url': null,
          'estado': 'activo',
          'verificado': false,
          'foto_facial_url': null,
          'verificacion_facial_completa': false,
          'fecha_verificacion': null,
        },
        {
          'id_auth_supabase': 'test-user-4',
          'nombres': 'Luis',
          'apellidos': 'Pérez',
          'email': 'luis.perez@test.com',
          'telefono': '3005555555',
          'documento_identidad': '55667788',
          'fecha_nacimiento': '1988-08-25',
          'avatar_url': null,
          'estado': 'activo',
          'verificado': false,
          'foto_facial_url': null,
          'verificacion_facial_completa': false,
          'fecha_verificacion': null,
        },
      ];

      for (var usuario in usuariosPrueba) {
        try {
          // Verificar si el usuario ya existe
          final existe = await _supabase
              .from('usuarios_app')
              .select('id')
              .eq('email', usuario['email'] as String)
              .maybeSingle();

          if (existe == null) {
            await _supabase.from('usuarios_app').insert(usuario);
            print(
              '✅ Usuario agregado: ${usuario['nombres']} (${usuario['email']})',
            );
          } else {
            print(
              '⚠️ Usuario ya existe: ${usuario['nombres']} (${usuario['email']})',
            );
          }
        } catch (e) {
          print('❌ Error agregando usuario ${usuario['nombres']}: $e');
        }
      }

      return true;
    } catch (e, stackTrace) {
      print('❌ Error agregando usuarios de prueba: $e');
      print('📋 Stack trace: $stackTrace');
      return false;
    }
  }

  // Método de diagnóstico para verificar la conexión y datos
  Future<Map<String, dynamic>> diagnosticarConexion() async {
    try {
      print('🔧 Iniciando diagnóstico de conexión...');

      // Verificar autenticación
      final user = _supabase.auth.currentUser;
      print('🔐 Usuario autenticado: ${user?.id}');
      print('📧 Email del usuario: ${user?.email}');

      // Verificar conexión a la tabla usuarios_app
      final totalUsers = await _supabase
          .from('usuarios_app')
          .select('id, nombres, apellidos, email, id_auth_supabase')
          .limit(10);

      print('📊 Total usuarios en usuarios_app: ${totalUsers.length}');

      // Verificar si el usuario actual está en la tabla
      if (user != null) {
        final userApp = await _supabase
            .from('usuarios_app')
            .select('id, nombres, apellidos, email')
            .eq('id_auth_supabase', user.id)
            .maybeSingle();

        print(
          '👤 Usuario actual en usuarios_app: ${userApp != null ? 'SÍ' : 'NO'}',
        );
        if (userApp != null) {
          print('   - ID: ${userApp['id']}');
          print('   - Nombres: ${userApp['nombres']}');
          print('   - Email: ${userApp['email']}');
        }
      }

      return {
        'autenticado': user != null,
        'totalUsuarios': totalUsers.length,
        'usuarioEnTabla': user != null
            ? await _supabase
                      .from('usuarios_app')
                      .select('id')
                      .eq('id_auth_supabase', user.id)
                      .maybeSingle() !=
                  null
            : false,
        'usuarios': totalUsers,
      };
    } catch (e, stackTrace) {
      print('❌ Error en diagnóstico: $e');
      print('📋 Stack trace: $stackTrace');
      return {'error': e.toString(), 'stackTrace': stackTrace.toString()};
    }
  }

  // Buscar usuarios por email
  Future<List<Map<String, dynamic>>> buscarUsuariosPorEmail(
    String email,
  ) async {
    try {
      if (email.isEmpty) {
        print('⚠️ Email vacío, retornando lista vacía');
        return [];
      }

      print('🔍 Buscando usuarios con email: "$email"');

      // Obtener ID del usuario actual para excluirlo de la búsqueda
      final user = _supabase.auth.currentUser;
      if (user == null) {
        print('❌ Usuario no autenticado');
        return [];
      }

      print('🔐 Usuario autenticado: ${user.id}');
      print('📧 Email del usuario autenticado: ${user.email}');

      // Buscar el usuario en la tabla usuarios_app
      final userApp = await _supabase
          .from('usuarios_app')
          .select('id, nombres, apellidos, email')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (userApp == null) {
        print('❌ Usuario app no encontrado en la tabla usuarios_app');
        print('🔍 Verificando si existe en auth.users...');

        // Verificar si el usuario existe en auth.users
        final authUser = await _supabase.auth.getUser();
        print('👤 Usuario en auth: ${authUser.user?.email}');
        return [];
      }

      print('👤 Usuario app encontrado:');
      print('   - ID: ${userApp['id']}');
      print('   - Nombres: ${userApp['nombres']}');
      print('   - Email: ${userApp['email']}');

      // Primero, veamos cuántos usuarios hay en total
      final totalUsers = await _supabase
          .from('usuarios_app')
          .select('id, nombres, email');

      print('📊 Total usuarios en la base de datos: ${totalUsers.length}');
      if (totalUsers.isNotEmpty) {
        print('📋 Primeros usuarios en la BD:');
        for (
          int i = 0;
          i < (totalUsers.length > 3 ? 3 : totalUsers.length);
          i++
        ) {
          final u = totalUsers[i];
          print('   - ${u['nombres']} (${u['email']})');
        }
      }

      // Buscar usuarios con el filtro de email
      print('🔍 Ejecutando búsqueda con filtro: ilike email "%$email%"');

      final response = await _supabase
          .from('usuarios_app')
          .select('id, nombres, apellidos, email, avatar_url')
          .ilike('email', '%$email%')
          .neq('id', userApp['id']) // Excluir el usuario actual
          .limit(10);

      print('📋 Usuarios encontrados con filtro: ${response.length}');

      if (response.isEmpty) {
        print(
          '🔍 No se encontraron usuarios. Probando búsqueda sin filtro de exclusión...',
        );

        // Probar sin excluir al usuario actual para ver si hay usuarios
        final testResponse = await _supabase
            .from('usuarios_app')
            .select('id, nombres, apellidos, email, avatar_url')
            .ilike('email', '%$email%')
            .limit(10);

        print('📋 Usuarios encontrados sin exclusión: ${testResponse.length}');
        for (var usuario in testResponse) {
          print('👤 - ${usuario['nombres']} (${usuario['email']})');
        }
      } else {
        for (var usuario in response) {
          print('👤 - ${usuario['nombres']} (${usuario['email']})');
        }
      }

      return List<Map<String, dynamic>>.from(response);
    } catch (e, stackTrace) {
      print('❌ Error buscando usuarios: $e');
      print('📋 Stack trace: $stackTrace');
      return [];
    }
  }

  // Obtener usuario por email exacto
  Future<Map<String, dynamic>?> obtenerUsuarioPorEmail(String email) async {
    try {
      // Obtener ID del usuario actual para excluirlo
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final userApp = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (userApp == null) return null;

      final response = await _supabase
          .from('usuarios_app')
          .select('id, nombres, apellidos, email, avatar_url')
          .eq('email', email)
          .neq('id', userApp['id']) // Excluir el usuario actual
          .maybeSingle();

      return response;
    } catch (e) {
      print('Error obteniendo usuario: $e');
      return null;
    }
  }

  // Obtener todos los usuarios disponibles (excluyendo al usuario actual)
  Future<List<Map<String, dynamic>>> obtenerTodosLosUsuarios() async {
    try {
      print('🔍 Obteniendo todos los usuarios disponibles...');

      // Obtener ID del usuario actual para excluirlo
      final user = _supabase.auth.currentUser;
      if (user == null) {
        print('❌ Usuario no autenticado');
        return [];
      }

      print('🔐 Usuario autenticado: ${user.id}');
      print('📧 Email del usuario autenticado: ${user.email}');

      final userApp = await _supabase
          .from('usuarios_app')
          .select('id, nombres, apellidos, email')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (userApp == null) {
        print('❌ Usuario app no encontrado en la tabla usuarios_app');
        print('🔍 Verificando si existe en auth.users...');

        // Verificar si el usuario existe en auth.users
        final authUser = await _supabase.auth.getUser();
        print('👤 Usuario en auth: ${authUser.user?.email}');
        return [];
      }

      print('👤 Usuario app encontrado:');
      print('   - ID: ${userApp['id']}');
      print('   - Nombres: ${userApp['nombres']}');
      print('   - Email: ${userApp['email']}');

      // Primero, veamos cuántos usuarios hay en total
      final totalUsers = await _supabase
          .from('usuarios_app')
          .select('id, nombres, email');

      print('📊 Total usuarios en la base de datos: ${totalUsers.length}');
      if (totalUsers.isNotEmpty) {
        print('📋 Primeros usuarios en la BD:');
        for (
          int i = 0;
          i < (totalUsers.length > 5 ? 5 : totalUsers.length);
          i++
        ) {
          final u = totalUsers[i];
          print('   - ${u['nombres']} (${u['email']})');
        }
      }

      final response = await _supabase
          .from('usuarios_app')
          .select('id, nombres, apellidos, email, avatar_url')
          .neq('id', userApp['id']) // Excluir el usuario actual
          .order('nombres', ascending: true);

      print('📋 Usuarios disponibles (excluyendo actual): ${response.length}');
      if (response.isNotEmpty) {
        print('📋 Lista de usuarios disponibles:');
        for (var usuario in response) {
          print(
            '👤 - ${usuario['nombres']} ${usuario['apellidos']} (${usuario['email']})',
          );
        }
      } else {
        print('⚠️ No se encontraron usuarios disponibles');

        // Probar sin filtro de exclusión para debug
        final testResponse = await _supabase
            .from('usuarios_app')
            .select('id, nombres, apellidos, email, avatar_url')
            .order('nombres', ascending: true);

        print('📋 Usuarios sin filtro de exclusión: ${testResponse.length}');
        for (var usuario in testResponse) {
          print(
            '👤 - ${usuario['nombres']} ${usuario['apellidos']} (${usuario['email']})',
          );
        }
      }

      return List<Map<String, dynamic>>.from(response);
    } catch (e, stackTrace) {
      print('❌ Error obteniendo todos los usuarios: $e');
      print('📋 Stack trace: $stackTrace');
      return [];
    }
  }

  // Verificar si un usuario existe
  Future<bool> verificarUsuarioExiste(String email) async {
    try {
      final usuario = await obtenerUsuarioPorEmail(email);
      return usuario != null;
    } catch (e) {
      return false;
    }
  }

  // Obtener contactos guardados del usuario actual
  Future<List<ContactoModel>> obtenerContactosGuardados() async {
    try {
      // Obtener ID del usuario actual
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      print('🔐 Usuario autenticado: ${user.id}');

      final userApp = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (userApp == null) throw Exception('Usuario app no encontrado');

      print('👤 Usuario app ID: ${userApp['id']}');

      // Consultar contactos guardados directamente
      final response = await _supabase
          .from('contactos_guardados')
          .select(
            'id, id_usuario_contacto, nombres, apellidos, email, avatar_url, fecha_agregado',
          )
          .eq('id_usuario_agregador', userApp['id'])
          .eq('estado', 'activo')
          .order('fecha_agregado', ascending: false);

      print(
        '📊 Respuesta de Supabase: ${response.length} contactos encontrados',
      );

      final contactos = response
          .map((json) => ContactoModel.fromJson(json))
          .toList();
      print('📋 Contactos procesados: ${contactos.length}');

      return contactos;
    } catch (e) {
      print('❌ Error obteniendo contactos guardados: $e');
      return [];
    }
  }

  // Agregar contacto a la lista de contactos guardados
  Future<bool> agregarContacto(Map<String, dynamic> usuario) async {
    try {
      print('🔍 Iniciando proceso de agregar contacto...');
      print('👤 Datos del usuario: ${usuario.toString()}');

      // Obtener ID del usuario actual
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Usuario no autenticado');

      print('🔐 Usuario autenticado: ${user.id}');

      final userApp = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (userApp == null) throw Exception('Usuario app no encontrado');

      print('👤 Usuario app ID: ${userApp['id']}');

      // Verificar si el contacto ya existe
      print('🔍 Verificando si el contacto ya existe...');
      final contactoExistente = await _supabase
          .from('contactos_guardados')
          .select('id')
          .eq('id_usuario_agregador', userApp['id'])
          .eq('id_usuario_contacto', usuario['id'])
          .maybeSingle();

      if (contactoExistente != null) {
        print('⚠️ Contacto ya existe');
        throw Exception('Este contacto ya está en tu lista');
      }

      // Agregar el contacto
      print('➕ Insertando contacto en la base de datos...');
      final insertData = {
        'id_usuario_agregador': userApp['id'],
        'id_usuario_contacto': usuario['id'],
        'nombres': usuario['nombres'] ?? '',
        'apellidos': usuario['apellidos'] ?? '',
        'email': usuario['email'] ?? '',
        'avatar_url': usuario['avatar_url'],
        'estado': 'activo',
      };

      print('📝 Datos a insertar: $insertData');

      await _supabase.from('contactos_guardados').insert(insertData);

      print('✅ Contacto agregado exitosamente a la base de datos');
      return true;
    } catch (e) {
      print('❌ Error agregando contacto: $e');
      rethrow;
    }
  }

  // Eliminar contacto de la lista
  Future<bool> eliminarContacto(int idContacto) async {
    try {
      await _supabase
          .from('contactos_guardados')
          .update({'estado': 'eliminado'})
          .eq('id', idContacto);

      return true;
    } catch (e) {
      print('Error eliminando contacto: $e');
      return false;
    }
  }

  // Verificar si un usuario ya está en los contactos
  Future<bool> esContactoGuardado(int idUsuarioContacto) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return false;

      final userApp = await _supabase
          .from('usuarios_app')
          .select('id')
          .eq('id_auth_supabase', user.id)
          .maybeSingle();

      if (userApp == null) return false;

      final contacto = await _supabase
          .from('contactos_guardados')
          .select('id')
          .eq('id_usuario_agregador', userApp['id'])
          .eq('id_usuario_contacto', idUsuarioContacto)
          .eq('estado', 'activo')
          .maybeSingle();

      return contacto != null;
    } catch (e) {
      print('Error verificando contacto: $e');
      return false;
    }
  }
}
