import { supabase } from "./supabase.config";

/**
 * Obtiene todos los usuarios de la app con información de sus billeteras
 * @returns {Promise<Array>} Lista de usuarios con datos de billeteras
 */
export const obtenerUsuariosAppConBilleteras = async () => {
  try {
    const { data, error } = await supabase
      .from('usuarios_app')
      .select(`
        *,
        billeteras (
          id,
          saldo,
          estado,
          fecha_creacion,
          limite_diario,
          limite_transaccion,
          fecha_actualizacion,
          ultima_actividad,
          moneda,
          deuda
        )
      `)
      .order('fecha_creacion', { ascending: false });

    if (error) {
      console.error('❌ Error al obtener usuarios app:', error);
      throw error;
    }

    console.log('✅ Usuarios app obtenidos:', data?.length || 0);
    return data || [];
  } catch (error) {
    console.error('❌ Error en obtenerUsuariosAppConBilleteras:', error);
    throw error;
  }
};

/**
 * Obtiene un usuario específico por ID con información de billetera
 * @param {string} idAuthSupabase - ID de autenticación de Supabase
 * @returns {Promise<Object|null>} Usuario con datos de billetera
 */
export const obtenerUsuarioAppPorId = async (idAuthSupabase) => {
  try {
    const { data, error } = await supabase
      .from('usuarios_app')
      .select(`
        *,
        billeteras (
          id,
          saldo,
          estado,
          fecha_creacion,
          limite_diario,
          limite_transaccion,
          fecha_actualizacion,
          ultima_actividad,
          moneda,
          deuda
        )
      `)
      .eq('id_auth_supabase', idAuthSupabase)
      .single();

    if (error) {
      console.error('❌ Error al obtener usuario app:', error);
      throw error;
    }

    return data;
  } catch (error) {
    console.error('❌ Error en obtenerUsuarioAppPorId:', error);
    throw error;
  }
};

/**
 * Actualiza el estado de un usuario de la app
 * @param {string} idAuthSupabase - ID de autenticación de Supabase
 * @param {Object} datosActualizacion - Datos a actualizar
 * @returns {Promise<Object>} Usuario actualizado
 */
export const actualizarUsuarioApp = async (idAuthSupabase, datosActualizacion) => {
  try {
    const { data, error } = await supabase
      .from('usuarios_app')
      .update({
        ...datosActualizacion,
        fecha_actualizacion: new Date().toISOString()
      })
      .eq('id_auth_supabase', idAuthSupabase)
      .select()
      .single();

    if (error) {
      console.error('❌ Error al actualizar usuario app:', error);
      throw error;
    }

    console.log('✅ Usuario app actualizado:', data);
    return data;
  } catch (error) {
    console.error('❌ Error en actualizarUsuarioApp:', error);
    throw error;
  }
};

/**
 * Obtiene estadísticas de usuarios de la app
 * @returns {Promise<Object>} Estadísticas de usuarios
 */
export const obtenerEstadisticasUsuariosApp = async () => {
  try {
    const { data, error } = await supabase
      .from('usuarios_app')
      .select(`
        id,
        estado,
        verificado,
        fecha_creacion,
        billeteras (
          saldo,
          estado,
          deuda
        )
      `);

    if (error) {
      console.error('❌ Error al obtener estadísticas:', error);
      throw error;
    }

    const estadisticas = {
      total: data?.length || 0,
      activos: data?.filter(u => u.estado === 'activo').length || 0,
      verificados: data?.filter(u => u.verificado).length || 0,
      conBilletera: data?.filter(u => u.billeteras && u.billeteras.length > 0).length || 0,
      saldoTotal: data?.reduce((total, u) => {
        const saldo = u.billeteras?.[0]?.saldo || 0;
        return total + parseFloat(saldo);
      }, 0) || 0,
      deudaTotal: data?.reduce((total, u) => {
        const deuda = u.billeteras?.[0]?.deuda || 0;
        return total + parseFloat(deuda);
      }, 0) || 0
    };

    console.log('✅ Estadísticas obtenidas:', estadisticas);
    return estadisticas;
  } catch (error) {
    console.error('❌ Error en obtenerEstadisticasUsuariosApp:', error);
    throw error;
  }
};

/**
 * Obtiene todas las transacciones de billetera de un usuario específico
 * @param {string} idAuthSupabase - ID de autenticación de Supabase
 * @returns {Promise<Array>} Lista de transacciones
 */
export const obtenerTransaccionesUsuario = async (idAuthSupabase) => {
  try {
    console.log('🔍 Buscando transacciones para usuario:', idAuthSupabase);
    
    // Primero obtener el ID de la billetera
    const { data: billetera, error: errorBilletera } = await supabase
      .from('billeteras')
      .select('id')
      .eq('id_usuario_app', idAuthSupabase)
      .single();

    if (errorBilletera || !billetera) {
      console.log('⚠️ No se encontró billetera para el usuario:', idAuthSupabase);
      return [];
    }

    console.log('💳 Billetera encontrada:', billetera.id);

    // Obtener transacciones de la billetera
    const { data: transacciones, error } = await supabase
      .from('transacciones_billetera')
      .select('*')
      .eq('id_billetera', billetera.id)
      .order('fecha', { ascending: false });

    if (error) {
      console.error('❌ Error al obtener transacciones:', error);
      throw error;
    }

    console.log('✅ Transacciones obtenidas:', transacciones?.length || 0);
    console.log('📋 Detalles de transacciones:', transacciones?.map(t => ({
      id: t.id,
      tipo: t.tipo,
      monto: t.monto,
      descripcion: t.descripcion,
      id_venta: t.id_venta,
      fecha: t.fecha
    })));
    
    return transacciones || [];
  } catch (error) {
    console.error('❌ Error en obtenerTransaccionesUsuario:', error);
    throw error;
  }
};

/**
 * Obtiene todas las compras realizadas por un usuario específico a través de transacciones
 * @param {string} idAuthSupabase - ID de autenticación de Supabase
 * @returns {Promise<Array>} Lista de compras con detalles
 */
export const obtenerComprasUsuario = async (idAuthSupabase) => {
  try {
    console.log('🔍 Buscando compras para usuario:', idAuthSupabase);
    
    // Primero obtener el ID de la billetera
    const { data: billetera, error: errorBilletera } = await supabase
      .from('billeteras')
      .select('id')
      .eq('id_usuario_app', idAuthSupabase)
      .single();

    if (errorBilletera || !billetera) {
      console.log('⚠️ No se encontró billetera para el usuario:', idAuthSupabase);
      return [];
    }

    console.log('💳 Billetera encontrada:', billetera.id);

    // Obtener TODAS las transacciones de compras (con y sin id_venta)
    const { data: transaccionesCompras, error: errorTransacciones } = await supabase
      .from('transacciones_billetera')
      .select('*')
      .eq('id_billetera', billetera.id)
      .in('tipo', ['pago', 'compra_credito'])
      .order('fecha', { ascending: false });

    if (errorTransacciones) {
      console.error('❌ Error al obtener transacciones de compras:', errorTransacciones);
      throw errorTransacciones;
    }

    console.log('✅ Transacciones de compras obtenidas:', transaccionesCompras?.length || 0);
    
    // Procesar cada transacción para crear el objeto compra
    const compras = [];
    
    for (const transaccion of transaccionesCompras || []) {
      try {
        let compra = {
          // Datos básicos de la transacción
          id: transaccion.id, // Usar ID de transacción como ID de compra
          fecha: transaccion.fecha,
          monto_total: Math.abs(transaccion.monto), // Monto siempre positivo
          saldo: 0,
          pago_con: Math.abs(transaccion.monto),
          referencia_tarjeta: idAuthSupabase,
          nro_comprobante: `TXN-${transaccion.id}`,
          detalle_venta: [],
          transaccion: {
            id: transaccion.id,
            tipo: transaccion.tipo,
            monto: transaccion.monto,
            descripcion: transaccion.descripcion,
            fecha_transaccion: transaccion.fecha
          }
        };

        // Si tiene id_venta, obtener detalles de la venta real
        if (transaccion.id_venta) {
          try {
            const { data: venta, error: errorVenta } = await supabase
              .from('ventas')
              .select(`
                *,
                detalle_venta (
                  id,
                  cantidad,
                  precio_venta,
                  total,
                  descripcion,
                  productos (
                    id,
                    nombre,
                    codigo_barras,
                    codigo_interno
                  )
                )
              `)
              .eq('id', transaccion.id_venta)
              .single();

            if (!errorVenta && venta) {
              // Usar datos de la venta real
              compra = {
                ...venta,
                transaccion: {
                  id: transaccion.id,
                  tipo: transaccion.tipo,
                  monto: transaccion.monto,
                  descripcion: transaccion.descripcion,
                  fecha_transaccion: transaccion.fecha
                }
              };
            }
          } catch (error) {
            console.warn('⚠️ Error obteniendo venta', transaccion.id_venta, ':', error);
          }
        } else {
          // Si no tiene id_venta, crear un detalle genérico basado en la descripción
          compra.detalle_venta = [{
            id: transaccion.id,
            cantidad: 1,
            precio_venta: Math.abs(transaccion.monto),
            total: Math.abs(transaccion.monto),
            descripcion: transaccion.descripcion || 'Compra desde app móvil',
            productos: {
              id: null,
              nombre: transaccion.descripcion || 'Producto',
              codigo_barras: null,
              codigo_interno: null
            }
          }];
        }

        compras.push(compra);
      } catch (error) {
        console.warn('⚠️ Error procesando transacción', transaccion.id, ':', error);
      }
    }

    console.log('📋 Detalles de compras:', compras?.map(c => ({
      id: c.id,
      monto_total: c.monto_total,
      fecha: c.fecha,
      tipo_transaccion: c.transaccion.tipo,
      tiene_venta_real: !!c.nro_comprobante && !c.nro_comprobante.startsWith('TXN-')
    })));
    
    return compras;
  } catch (error) {
    console.error('❌ Error en obtenerComprasUsuario:', error);
    throw error;
  }
};

/**
 * Obtiene información completa de un usuario incluyendo transacciones y ventas
 * @param {string} idAuthSupabase - ID de autenticación de Supabase
 * @returns {Promise<Object>} Usuario con información completa
 */
export const obtenerUsuarioCompleto = async (idAuthSupabase) => {
  try {
    // Obtener datos básicos del usuario
    const usuario = await obtenerUsuarioAppPorId(idAuthSupabase);
    if (!usuario) {
      throw new Error('Usuario no encontrado');
    }

    // Obtener transacciones y compras en paralelo
    const [transacciones, compras] = await Promise.all([
      obtenerTransaccionesUsuario(idAuthSupabase),
      obtenerComprasUsuario(idAuthSupabase)
    ]);

    // Separar transacciones por tipo
    const transaccionesNormales = transacciones.filter(t => 
      t.tipo === 'pago' || t.tipo === 'recarga'
    );
    const transaccionesCredito = transacciones.filter(t => 
      t.tipo === 'compra_credito'
    );

    // Separar compras por tipo de pago - LÓGICA SIMPLIFICADA Y CORRECTA
    const comprasNormales = compras.filter(c => {
      // SOLO las transacciones tipo 'pago' son normales
      return c.transaccion.tipo === 'pago';
    });
    
    const comprasCredito = compras.filter(c => {
      // SOLO las transacciones tipo 'compra_credito' son crédito
      return c.transaccion.tipo === 'compra_credito';
    });

    // Calcular estadísticas correctamente
    const montoTotalGastado = compras.reduce((total, c) => total + parseFloat(c.monto_total || 0), 0);
    const montoTotalCredito = comprasCredito.reduce((total, c) => total + parseFloat(c.monto_total || 0), 0);
    const montoTotalNormal = comprasNormales.reduce((total, c) => total + parseFloat(c.monto_total || 0), 0);

    const estadisticas = {
      totalTransacciones: transacciones.length,
      totalCompras: compras.length,
      montoTotalGastado: montoTotalGastado,
      montoTotalCredito: montoTotalCredito,
      montoTotalNormal: montoTotalNormal,
      ultimaCompra: compras.length > 0 ? compras[0].fecha : null,
      primeraCompra: compras.length > 0 ? compras[compras.length - 1].fecha : null
    };

    console.log('📊 Estadísticas calculadas:', {
      totalTransacciones: estadisticas.totalTransacciones,
      totalCompras: estadisticas.totalCompras,
      montoTotalGastado: estadisticas.montoTotalGastado,
      montoTotalCredito: estadisticas.montoTotalCredito,
      montoTotalNormal: estadisticas.montoTotalNormal,
      comprasEncontradas: compras.length,
      transaccionesEncontradas: transacciones.length,
      comprasNormales: comprasNormales.length,
      comprasCredito: comprasCredito.length
    });

    // Log detallado de cómo se clasificó cada compra
    console.log('🔍 Clasificación de compras:');
    compras.forEach((compra, index) => {
      const esNormal = comprasNormales.includes(compra);
      const esCredito = comprasCredito.includes(compra);
      
      console.log(`📋 Compra ${index + 1} (ID: ${compra.id}):`, {
        monto_total: compra.monto_total,
        saldo: compra.saldo,
        pago_con: compra.pago_con,
        tipo_transaccion: compra.transaccion?.tipo || 'SIN_TIPO',
        clasificacion: esNormal ? '✅ NORMAL' : esCredito ? '💳 CREDITO' : '❓ NO_CLASIFICADA',
        razon: compra.transaccion?.tipo === 'pago' ? 'Transacción tipo PAGO' :
               compra.transaccion?.tipo === 'compra_credito' ? 'Transacción tipo COMPRA_CREDITO' :
               'Sin tipo de transacción definido'
      });
    });
    
    console.log('📊 Resumen de clasificación:');
    console.log(`✅ Compras Normales: ${comprasNormales.length}`);
    console.log(`💳 Compras Crédito: ${comprasCredito.length}`);
    console.log(`❓ Sin clasificar: ${compras.length - comprasNormales.length - comprasCredito.length}`);
    
    // Log adicional para debuggear
    console.log('🔍 Detalles de transacciones encontradas:');
    transacciones.forEach((t, index) => {
      if (t.id_venta) {
        console.log(`Transacción ${index + 1}:`, {
          id: t.id,
          tipo: t.tipo,
          monto: t.monto,
          id_venta: t.id_venta,
          descripcion: t.descripcion
        });
      }
    });

    const usuarioCompleto = {
      ...usuario,
      transacciones: {
        todas: transacciones,
        normales: transaccionesNormales,
        credito: transaccionesCredito
      },
      compras: {
        todas: compras,
        normales: comprasNormales,
        credito: comprasCredito
      },
      estadisticas
    };

    console.log('✅ Usuario completo obtenido:', usuarioCompleto);
    return usuarioCompleto;
  } catch (error) {
    console.error('❌ Error en obtenerUsuarioCompleto:', error);
    throw error;
  }
};

/**
 * Cancela/Reduce la deuda de un usuario específico
 * @param {string} idAuthSupabase - ID de autenticación de Supabase
 * @param {number} montoAbono - Monto a abonar a la deuda
 * @returns {Promise<Object>} Resultado de la operación
 */
export const cancelarDeudaUsuario = async (idAuthSupabase, montoAbono) => {
  try {
    console.log('💰 Cancelando deuda para usuario:', idAuthSupabase, 'Monto:', montoAbono);
    
    // Primero obtener la billetera actual
    const { data: billetera, error: errorBilletera } = await supabase
      .from('billeteras')
      .select('*')
      .eq('id_usuario_app', idAuthSupabase)
      .single();

    if (errorBilletera || !billetera) {
      throw new Error('Billetera no encontrada');
    }

    console.log('💳 Billetera encontrada:', {
      id: billetera.id,
      deuda_actual: billetera.deuda,
      saldo: billetera.saldo
    });

    // Validar que el monto no exceda la deuda actual
    if (montoAbono > billetera.deuda) {
      throw new Error(`El monto a abonar ($${montoAbono.toLocaleString()}) no puede ser mayor a la deuda actual ($${billetera.deuda.toLocaleString()})`);
    }

    // Calcular nueva deuda
    const nuevaDeuda = billetera.deuda - montoAbono;
    const nuevaDeudaRedondeada = Math.round(nuevaDeuda * 100) / 100; // Redondear a 2 decimales

    console.log('📊 Cálculo de deuda:', {
      deuda_anterior: billetera.deuda,
      monto_abono: montoAbono,
      nueva_deuda: nuevaDeudaRedondeada
    });

    // Crear transacción de reducción de deuda
    const { error: errorTransaccion } = await supabase
      .from('transacciones_billetera')
      .insert({
        id_billetera: billetera.id,
        tipo: 'reduccion_deuda',
        monto: montoAbono, // Monto positivo para indicar reducción
        descripcion: `Abono a deuda: $${montoAbono.toLocaleString()}`,
        fecha: new Date().toISOString(),
        estado: 'completada'
      });

    if (errorTransaccion) {
      console.error('❌ Error creando transacción:', errorTransaccion);
      throw new Error('Error al crear la transacción de abono');
    }

    // Actualizar la deuda en la billetera
    const { error: errorUpdate } = await supabase
      .from('billeteras')
      .update({
        deuda: nuevaDeudaRedondeada,
        fecha_actualizacion: new Date().toISOString(),
        ultima_actividad: new Date().toISOString()
      })
      .eq('id', billetera.id);

    if (errorUpdate) {
      console.error('❌ Error actualizando deuda:', errorUpdate);
      throw new Error('Error al actualizar la deuda');
    }

    const resultado = {
      success: true,
      deudaAnterior: billetera.deuda,
      montoAbonado: montoAbono,
      nuevaDeuda: nuevaDeudaRedondeada,
      mensaje: nuevaDeudaRedondeada === 0 
        ? '¡Deuda cancelada completamente!' 
        : `Deuda reducida en $${montoAbono.toLocaleString()}. Nueva deuda: $${nuevaDeudaRedondeada.toLocaleString()}`
    };

    console.log('✅ Deuda cancelada exitosamente:', resultado);
    return resultado;

  } catch (error) {
    console.error('❌ Error en cancelarDeudaUsuario:', error);
    throw error;
  }
};
