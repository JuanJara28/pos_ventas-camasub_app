import { supabase } from "./supabase.config";

/**
 * Crea un nuevo módulo en la tabla modulos
 * @param {Object} datosModulo - Datos del módulo a crear
 * @returns {Promise<Object>} Módulo creado
 */
export const crearModulo = async (datosModulo) => {
  try {
    const { data, error } = await supabase
      .from('modulos')
      .insert(datosModulo)
      .select()
      .single();

    if (error) {
      console.error('❌ Error al crear módulo:', error);
      throw error;
    }

    console.log('✅ Módulo creado:', data);
    return data;
  } catch (error) {
    console.error('❌ Error en crearModulo:', error);
    throw error;
  }
};

/**
 * Obtiene todos los módulos
 * @returns {Promise<Array>} Lista de módulos
 */
export const obtenerModulos = async () => {
  try {
    const { data, error } = await supabase
      .from('modulos')
      .select('*')
      .order('id', { ascending: true });

    if (error) {
      console.error('❌ Error al obtener módulos:', error);
      throw error;
    }

    return data || [];
  } catch (error) {
    console.error('❌ Error en obtenerModulos:', error);
    throw error;
  }
};

/**
 * Limpia módulos duplicados de Clientes App
 * @returns {Promise<boolean>} True si se limpiaron duplicados
 */
export const limpiarModulosDuplicados = async () => {
  try {
    // Buscar todos los módulos con nombre "Clientes App"
    const { data: modulosDuplicados, error: errorConsulta } = await supabase
      .from('modulos')
      .select('*')
      .eq('nombre', 'Clientes App');

    if (errorConsulta) {
      console.error('❌ Error al buscar módulos duplicados:', errorConsulta);
      throw errorConsulta;
    }

    if (modulosDuplicados && modulosDuplicados.length > 1) {
      console.log(`🔍 Encontrados ${modulosDuplicados.length} módulos duplicados`);
      
      // Mantener solo el primero, eliminar los demás
      const modulosAEliminar = modulosDuplicados.slice(1);
      
      for (const modulo of modulosAEliminar) {
        // Eliminar permisos asociados primero
        await supabase
          .from('permisos')
          .delete()
          .eq('idmodulo', modulo.id);
        
        // Eliminar el módulo
        await supabase
          .from('modulos')
          .delete()
          .eq('id', modulo.id);
        
        console.log(`✅ Módulo duplicado eliminado: ID ${modulo.id}`);
      }
      
      return true;
    }

    return false;
  } catch (error) {
    console.error('❌ Error en limpiarModulosDuplicados:', error);
    throw error;
  }
};

/**
 * Limpia permisos duplicados para un módulo específico
 * @param {number} moduloId - ID del módulo
 * @param {number} userId - ID del usuario
 * @returns {Promise<boolean>} True si se limpiaron duplicados
 */
export const limpiarPermisosDuplicados = async (moduloId, userId) => {
  try {
    // Buscar todos los permisos duplicados para este módulo y usuario
    const { data: permisosDuplicados, error: errorConsulta } = await supabase
      .from('permisos')
      .select('*')
      .eq('idmodulo', moduloId)
      .eq('id_usuario', userId);

    if (errorConsulta) {
      console.error('❌ Error al buscar permisos duplicados:', errorConsulta);
      throw errorConsulta;
    }

    if (permisosDuplicados && permisosDuplicados.length > 1) {
      console.log(`🔍 Encontrados ${permisosDuplicados.length} permisos duplicados`);
      
      // Mantener solo el primero, eliminar los demás
      const permisosAEliminar = permisosDuplicados.slice(1);
      
      for (const permiso of permisosAEliminar) {
        await supabase
          .from('permisos')
          .delete()
          .eq('id', permiso.id);
        
        console.log(`✅ Permiso duplicado eliminado: ID ${permiso.id}`);
      }
      
      return true;
    }

    return false;
  } catch (error) {
    console.error('❌ Error en limpiarPermisosDuplicados:', error);
    throw error;
  }
};

/**
 * Crea el módulo de Clientes App si no existe y asigna permisos
 * @param {number} userId - ID del usuario al que asignar el permiso
 * @returns {Promise<Object>} Módulo creado o existente
 */
export const crearModuloClientesApp = async (userId = 1) => {
  try {
    // Primero limpiar duplicados si existen
    await limpiarModulosDuplicados();

    // Verificar si el módulo ya existe
    const { data: modulosExistentes, error: errorConsulta } = await supabase
      .from('modulos')
      .select('*')
      .eq('nombre', 'Clientes App')
      .maybeSingle();

    if (errorConsulta) {
      console.error('❌ Error al verificar módulo existente:', errorConsulta);
      throw errorConsulta;
    }

    let modulo = modulosExistentes;

    if (!modulosExistentes) {
      // Crear el módulo si no existe
      const datosModulo = {
        nombre: 'Clientes App',
        descripcion: 'Gestión de usuarios registrados en la aplicación móvil',
        icono: '/usuariosapp.png',
        link: '/configuracion/clientes-app',
        etiquetas: '#configuracion #usuarios #app-movil',
        check: true
      };

      modulo = await crearModulo(datosModulo);
      console.log('✅ Módulo Clientes App creado exitosamente');
    } else {
      console.log('✅ Módulo Clientes App ya existe:', modulosExistentes);
      
      // Actualizar el icono si es necesario
      if (modulosExistentes.icono !== '/usuariosapp.png') {
        const { error: errorActualizar } = await supabase
          .from('modulos')
          .update({ icono: '/usuariosapp.png' })
          .eq('id', modulosExistentes.id);
        
        if (errorActualizar) {
          console.error('❌ Error al actualizar icono:', errorActualizar);
        } else {
          console.log('✅ Icono actualizado a usuariosapp.png');
          modulo.icono = '/usuariosapp.png';
        }
      }
    }

    // Limpiar permisos duplicados para este módulo y usuario
    await limpiarPermisosDuplicados(modulo.id, userId);

    // Verificar si el permiso ya existe para este usuario
    const { data: permisoExistente, error: errorPermiso } = await supabase
      .from('permisos')
      .select('*')
      .eq('id_usuario', userId)
      .eq('idmodulo', modulo.id)
      .maybeSingle();

    if (errorPermiso) {
      console.error('❌ Error al verificar permiso existente:', errorPermiso);
      throw errorPermiso;
    }

    if (!permisoExistente) {
      // Crear el permiso para el usuario
      const { error: errorCrearPermiso } = await supabase
        .from('permisos')
        .insert({
          id_usuario: userId,
          idmodulo: modulo.id
        });

      if (errorCrearPermiso) {
        console.error('❌ Error al crear permiso:', errorCrearPermiso);
        throw errorCrearPermiso;
      }

      console.log('✅ Permiso de Clientes App asignado al usuario:', userId);
    } else {
      console.log('✅ Permiso de Clientes App ya existe para el usuario:', userId);
    }

    return modulo;

  } catch (error) {
    console.error('❌ Error en crearModuloClientesApp:', error);
    throw error;
  }
};

/**
 * Actualiza un módulo existente
 * @param {number} id - ID del módulo
 * @param {Object} datosActualizacion - Datos a actualizar
 * @returns {Promise<Object>} Módulo actualizado
 */
export const actualizarModulo = async (id, datosActualizacion) => {
  try {
    const { data, error } = await supabase
      .from('modulos')
      .update(datosActualizacion)
      .eq('id', id)
      .select()
      .single();

    if (error) {
      console.error('❌ Error al actualizar módulo:', error);
      throw error;
    }

    console.log('✅ Módulo actualizado:', data);
    return data;
  } catch (error) {
    console.error('❌ Error en actualizarModulo:', error);
    throw error;
  }
};

/**
 * Elimina un módulo
 * @param {number} id - ID del módulo
 * @returns {Promise<boolean>} True si se eliminó correctamente
 */
export const eliminarModulo = async (id) => {
  try {
    const { error } = await supabase
      .from('modulos')
      .delete()
      .eq('id', id);

    if (error) {
      console.error('❌ Error al eliminar módulo:', error);
      throw error;
    }

    console.log('✅ Módulo eliminado correctamente');
    return true;
  } catch (error) {
    console.error('❌ Error en eliminarModulo:', error);
    throw error;
  }
};

/**
 * Función de limpieza completa para solucionar duplicados
 * @returns {Promise<Object>} Resultado de la limpieza
 */
export const limpiarDuplicadosCompleto = async () => {
  try {
    console.log('🔍 Iniciando limpieza completa de duplicados...');
    
    const resultado = {
      modulosLimpiados: false,
      permisosLimpiados: false,
      mensaje: 'Limpieza completada'
    };

    // Limpiar módulos duplicados
    resultado.modulosLimpiados = await limpiarModulosDuplicados();
    
    // Obtener el módulo de Clientes App para limpiar permisos
    const { data: modulo, error: errorModulo } = await supabase
      .from('modulos')
      .select('*')
      .eq('nombre', 'Clientes App')
      .maybeSingle();

    if (modulo && !errorModulo) {
      // Limpiar permisos duplicados para todos los usuarios
      const { data: permisos, error: errorPermisos } = await supabase
        .from('permisos')
        .select('id_usuario')
        .eq('idmodulo', modulo.id);

      if (permisos && !errorPermisos) {
        const usuariosUnicos = [...new Set(permisos.map(p => p.id_usuario))];
        
        for (const userId of usuariosUnicos) {
          await limpiarPermisosDuplicados(modulo.id, userId);
        }
        
        resultado.permisosLimpiados = true;
      }
    }

    console.log('✅ Limpieza completa finalizada:', resultado);
    return resultado;
  } catch (error) {
    console.error('❌ Error en limpiarDuplicadosCompleto:', error);
    throw error;
  }
};
