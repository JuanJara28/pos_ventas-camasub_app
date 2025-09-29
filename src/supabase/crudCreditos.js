import { supabase } from './supabase.config';

// Obtener todas las solicitudes de crédito con información del usuario
export const obtenerSolicitudesCredito = async () => {
  try {
    const { data, error } = await supabase
      .from('creditos')
      .select(`
        *,
        usuarios_app!inner(
          id,
          nombres,
          apellidos,
          email,
          telefono,
          nro_doc,
          estado,
          foto_facial_url,
          id_auth_supabase
        )
      `)
      .order('fecha_solicitud', { ascending: false });

    if (error) {
      throw error;
    }

    // Obtener datos de billeteras para cada usuario
    const idsAuthUsuarios = data.map(solicitud => solicitud.usuarios_app.id_auth_supabase);
    
    const { data: billeteras, error: errorBilleteras } = await supabase
      .from('billeteras')
      .select('id_usuario_app, deuda, saldo')
      .in('id_usuario_app', idsAuthUsuarios);

    if (errorBilleteras) {
      console.error('Error obteniendo billeteras:', errorBilleteras);
    }

    // Crear un mapa de billeteras por id_usuario_app
    const billeterasMap = {};
    if (billeteras) {
      billeteras.forEach(billetera => {
        billeterasMap[billetera.id_usuario_app] = billetera;
      });
    }

    // Transformar los datos para incluir información del usuario y billetera
    const solicitudesTransformadas = data.map(solicitud => {
      const billetera = billeterasMap[solicitud.usuarios_app.id_auth_supabase];
      
      return {
        ...solicitud,
        nombre_completo: `${solicitud.usuarios_app.nombres || ''} ${solicitud.usuarios_app.apellidos || ''}`.trim() || 'Sin nombre',
        email_usuario: solicitud.usuarios_app.email,
        telefono_usuario: solicitud.usuarios_app.telefono,
        nro_doc_usuario: solicitud.usuarios_app.nro_doc,
        estado_usuario: solicitud.usuarios_app.estado,
        foto_facial_url: solicitud.usuarios_app.foto_facial_url,
        deuda: billetera ? parseFloat(billetera.deuda || 0) : 0,
        saldo: billetera ? parseFloat(billetera.saldo || 0) : 0
      };
    });

    return solicitudesTransformadas;
  } catch (error) {
    console.error('Error obteniendo solicitudes de crédito:', error);
    throw error;
  }
};

// Obtener una solicitud específica por ID
export const obtenerSolicitudCredito = async (id) => {
  try {
    const { data, error } = await supabase
      .from('creditos')
      .select(`
        *,
        usuarios_app!inner(
          id,
          nombres,
          apellidos,
          email,
          telefono,
          nro_doc,
          estado,
          foto_facial_url
        )
      `)
      .eq('id', id)
      .single();

    if (error) {
      throw error;
    }

    return {
      ...data,
      nombre_completo: `${data.usuarios_app.nombres || ''} ${data.usuarios_app.apellidos || ''}`.trim() || 'Sin nombre',
      email_usuario: data.usuarios_app.email,
      telefono_usuario: data.usuarios_app.telefono,
      nro_doc_usuario: data.usuarios_app.nro_doc,
      estado_usuario: data.usuarios_app.estado,
      foto_facial_url: data.usuarios_app.foto_facial_url
    };
  } catch (error) {
    console.error('Error obteniendo solicitud de crédito:', error);
    throw error;
  }
};

// Aprobar una solicitud de crédito
export const aprobarSolicitudCredito = async (id, montoAprobado, observaciones = '') => {
  try {
    console.log('🔍 Iniciando aprobación de solicitud ID:', id);
    
    // Obtener el usuario actual (admin que aprueba)
    const { data: { user } } = await supabase.auth.getUser();
    
    if (!user) {
      throw new Error('Usuario no autenticado');
    }

    console.log('👤 Usuario autenticado:', user.id);

    // Obtener el ID del usuario admin desde la tabla usuarios
    const { data: usuarioAdmin, error: errorAdmin } = await supabase
      .from('usuarios')
      .select('id')
      .eq('id_auth', user.id)
      .single();

    if (errorAdmin || !usuarioAdmin) {
      console.warn('⚠️ No se encontró usuario admin, usando ID por defecto');
      // Usar ID por defecto si no se encuentra el usuario admin
      var adminId = 1;
    } else {
      var adminId = usuarioAdmin.id;
    }

    console.log('👨‍💼 ID del administrador:', adminId);

    // Verificar que la solicitud existe antes de actualizar
    const { data: solicitudExistente, error: errorExistente } = await supabase
      .from('creditos')
      .select('id, id_usuario_app, estado')
      .eq('id', id)
      .single();

    if (errorExistente || !solicitudExistente) {
      throw new Error(`No se encontró la solicitud con ID ${id}`);
    }

    console.log('✅ Solicitud encontrada:', solicitudExistente);

    // Actualizar la solicitud de crédito
    const { data, error } = await supabase
      .from('creditos')
      .update({
        estado: 'aprobado',
        monto_aprobado: montoAprobado,
        observaciones: observaciones,
        fecha_aprobacion: new Date().toISOString(),
        id_usuario_aprobador: adminId
      })
      .eq('id', id)
      .select()
      .single();

    if (error) {
      console.error('❌ Error actualizando solicitud:', error);
      throw error;
    }

    console.log('✅ Solicitud actualizada exitosamente:', data);

    // Obtener información del usuario para notificación
    let solicitudCompleta;
    try {
      solicitudCompleta = await obtenerSolicitudCredito(id);
    } catch (error) {
      console.warn('⚠️ No se pudo obtener la solicitud completa para notificación:', error);
      // Crear un objeto básico con la información disponible
      solicitudCompleta = {
        id: id,
        id_usuario_app: solicitudExistente.id_usuario_app,
        monto_aprobado: montoAprobado,
        fecha_aprobacion: new Date().toISOString()
      };
    }

    // Enviar notificación de aprobación
    try {
      const { NotificacionesCreditoService } = await import('./crudNotificacionesCredito.js');
      await NotificacionesCreditoService.enviarNotificacionAprobacion(solicitudCompleta, observaciones);
    } catch (error) {
      console.warn('⚠️ Error enviando notificación de aprobación:', error);
      // No fallar la operación principal si falla la notificación
    }

    return data;
  } catch (error) {
    console.error('Error aprobando solicitud de crédito:', error);
    throw error;
  }
};

// Rechazar una solicitud de crédito
export const rechazarSolicitudCredito = async (id, observaciones = '') => {
  try {
    console.log('🔍 Iniciando rechazo de solicitud ID:', id);
    
    // Obtener el usuario actual (admin que rechaza)
    const { data: { user } } = await supabase.auth.getUser();
    
    if (!user) {
      throw new Error('Usuario no autenticado');
    }

    console.log('👤 Usuario autenticado:', user.id);

    // Obtener el ID del usuario admin desde la tabla usuarios
    const { data: usuarioAdmin, error: errorAdmin } = await supabase
      .from('usuarios')
      .select('id')
      .eq('id_auth', user.id)
      .single();

    if (errorAdmin || !usuarioAdmin) {
      console.warn('⚠️ No se encontró usuario admin, usando ID por defecto');
      // Usar ID por defecto si no se encuentra el usuario admin
      var adminId = 1;
    } else {
      var adminId = usuarioAdmin.id;
    }

    console.log('👨‍💼 ID del administrador:', adminId);

    // Verificar que la solicitud existe antes de actualizar
    const { data: solicitudExistente, error: errorExistente } = await supabase
      .from('creditos')
      .select('id, id_usuario_app, estado')
      .eq('id', id)
      .single();

    if (errorExistente || !solicitudExistente) {
      throw new Error(`No se encontró la solicitud con ID ${id}`);
    }

    console.log('✅ Solicitud encontrada:', solicitudExistente);

    // Actualizar la solicitud de crédito
    const { data, error } = await supabase
      .from('creditos')
      .update({
        estado: 'rechazado',
        observaciones: observaciones,
        fecha_aprobacion: new Date().toISOString(),
        id_usuario_aprobador: adminId
      })
      .eq('id', id)
      .select()
      .single();

    if (error) {
      console.error('❌ Error actualizando solicitud:', error);
      throw error;
    }

    console.log('✅ Solicitud actualizada exitosamente:', data);

    // Obtener información del usuario para notificación
    let solicitudCompleta;
    try {
      solicitudCompleta = await obtenerSolicitudCredito(id);
    } catch (error) {
      console.warn('⚠️ No se pudo obtener la solicitud completa para notificación:', error);
      // Crear un objeto básico con la información disponible
      solicitudCompleta = {
        id: id,
        id_usuario_app: solicitudExistente.id_usuario_app,
        fecha_rechazo: new Date().toISOString()
      };
    }

    // Enviar notificación de rechazo
    try {
      const { NotificacionesCreditoService } = await import('./crudNotificacionesCredito.js');
      await NotificacionesCreditoService.enviarNotificacionRechazo(solicitudCompleta, observaciones);
    } catch (error) {
      console.warn('⚠️ Error enviando notificación de rechazo:', error);
      // No fallar la operación principal si falla la notificación
    }

    return data;
  } catch (error) {
    console.error('Error rechazando solicitud de crédito:', error);
    throw error;
  }
};

// Obtener estadísticas de solicitudes de crédito
export const obtenerEstadisticasCreditos = async () => {
  try {
    const { data, error } = await supabase
      .from('creditos')
      .select('estado, monto_aprobado');

    if (error) {
      throw error;
    }

    const estadisticas = {
      total: data.length,
      pendientes: data.filter(s => s.estado === 'pendiente').length,
      aprobadas: data.filter(s => s.estado === 'aprobado').length,
      rechazadas: data.filter(s => s.estado === 'rechazado').length,
      montoTotalAprobado: data
        .filter(s => s.estado === 'aprobado')
        .reduce((total, s) => total + (parseFloat(s.monto_aprobado) || 0), 0)
    };

    return estadisticas;
  } catch (error) {
    console.error('Error obteniendo estadísticas de créditos:', error);
    throw error;
  }
};

// Obtener total gastado por usuarios con crédito aprobado
export const obtenerTotalGastadoUsuariosAprobados = async () => {
  try {
    // Obtener usuarios con crédito aprobado
    const { data: usuariosAprobados, error: errorUsuarios } = await supabase
      .from('creditos')
      .select(`
        id_usuario_app,
        usuarios_app!inner(
          id_auth_supabase
        )
      `)
      .eq('estado', 'aprobado');

    if (errorUsuarios) {
      throw errorUsuarios;
    }

    if (!usuariosAprobados || usuariosAprobados.length === 0) {
      return 0;
    }

    // Obtener las deudas de las billeteras de estos usuarios usando id_auth_supabase
    const idsAuthUsuarios = usuariosAprobados.map(u => u.usuarios_app.id_auth_supabase);
    
    const { data: billeteras, error: errorBilleteras } = await supabase
      .from('billeteras')
      .select('deuda')
      .in('id_usuario_app', idsAuthUsuarios);

    if (errorBilleteras) {
      throw errorBilleteras;
    }

    // Calcular el total gastado (suma de todas las deudas)
    const totalGastado = billeteras.reduce((total, billetera) => {
      return total + (parseFloat(billetera.deuda) || 0);
    }, 0);

    console.log('✅ Total gastado calculado:', totalGastado);
    return totalGastado;
  } catch (error) {
    console.error('❌ Error obteniendo total gastado por usuarios aprobados:', error);
    return 0;
  }
};

// Obtener solicitudes por estado
export const obtenerSolicitudesPorEstado = async (estado) => {
  try {
    const { data, error } = await supabase
      .from('creditos')
      .select(`
        *,
        usuarios_app!inner(
          id,
          nombres,
          apellidos,
          email,
          telefono,
          nro_doc,
          estado,
          foto_facial_url
        )
      `)
      .eq('estado', estado)
      .order('fecha_solicitud', { ascending: false });

    if (error) {
      throw error;
    }

    // Transformar los datos para incluir información del usuario
    const solicitudesTransformadas = data.map(solicitud => ({
      ...solicitud,
      nombre_completo: `${solicitud.usuarios_app.nombres || ''} ${solicitud.usuarios_app.apellidos || ''}`.trim() || 'Sin nombre',
      email_usuario: solicitud.usuarios_app.email,
      telefono_usuario: solicitud.usuarios_app.telefono,
      nro_doc_usuario: solicitud.usuarios_app.nro_doc,
      estado_usuario: solicitud.usuarios_app.estado,
      foto_facial_url: solicitud.usuarios_app.foto_facial_url
    }));

    return solicitudesTransformadas;
  } catch (error) {
    console.error('Error obteniendo solicitudes por estado:', error);
    throw error;
  }
};

// Buscar solicitudes por texto
export const buscarSolicitudesCredito = async (termino) => {
  try {
    const { data, error } = await supabase
      .from('creditos')
      .select(`
        *,
        usuarios_app!inner(
          id,
          nombres,
          apellidos,
          email,
          telefono,
          nro_doc,
          estado,
          foto_facial_url
        )
      `)
      .or(`nombre_completo.ilike.%${termino}%,cedula.ilike.%${termino}%,dependencia.ilike.%${termino}%`)
      .order('fecha_solicitud', { ascending: false });

    if (error) {
      throw error;
    }

    // Transformar los datos para incluir información del usuario
    const solicitudesTransformadas = data.map(solicitud => ({
      ...solicitud,
      nombre_completo: `${solicitud.usuarios_app.nombres || ''} ${solicitud.usuarios_app.apellidos || ''}`.trim() || 'Sin nombre',
      email_usuario: solicitud.usuarios_app.email,
      telefono_usuario: solicitud.usuarios_app.telefono,
      nro_doc_usuario: solicitud.usuarios_app.nro_doc,
      estado_usuario: solicitud.usuarios_app.estado,
      foto_facial_url: solicitud.usuarios_app.foto_facial_url
    }));

    return solicitudesTransformadas;
  } catch (error) {
    console.error('Error buscando solicitudes de crédito:', error);
    throw error;
  }
};

// Obtener usuarios con deuda para exportar a Excel
export const obtenerUsuariosConDeuda = async () => {
  try {
    // Obtener usuarios con crédito aprobado que tienen deuda
    const { data: creditosConDeuda, error: errorCreditos } = await supabase
      .from('creditos')
      .select(`
        nombre_completo,
        cedula,
        dependencia,
        usuarios_app!inner(
          id_auth_supabase,
          billeteras!inner(
            deuda
          )
        )
      `)
      .eq('estado', 'aprobado')
      .gt('usuarios_app.billeteras.deuda', 0);

    if (errorCreditos) {
      throw errorCreditos;
    }

    // Transformar los datos para incluir información completa
    const usuariosConDeuda = creditosConDeuda.map(credito => ({
      nombre: credito.nombre_completo || 'Sin nombre',
      dependencia: credito.dependencia || 'No especificada',
      cedula: credito.cedula || 'No especificada',
      valorDeuda: parseFloat(credito.usuarios_app.billeteras[0]?.deuda || 0)
    }));

    // Ordenar por valor de deuda descendente
    usuariosConDeuda.sort((a, b) => b.valorDeuda - a.valorDeuda);

    console.log('✅ Usuarios con deuda obtenidos:', usuariosConDeuda.length);
    return usuariosConDeuda;
  } catch (error) {
    console.error('❌ Error obteniendo usuarios con deuda:', error);
    throw error;
  }
};

// Las funciones de notificación ahora están implementadas en NotificacionesCreditoService