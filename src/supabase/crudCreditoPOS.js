import { supabase } from './supabase.config.jsx';

/**
 * Verifica si un usuario tiene crédito aprobado
 * @param {string} uidCliente - UID del cliente
 * @returns {Promise<Object>} - Resultado de la verificación
 */
export async function verificarCreditoAprobado(uidCliente) {
  try {
    console.log('🔍 Verificando crédito aprobado para UID:', uidCliente);
    
    // Primero obtener el id numérico del usuario desde usuarios_app
    const { data: usuarioApp, error: errorUsuario } = await supabase
      .from('usuarios_app')
      .select('id')
      .eq('id_auth_supabase', uidCliente)
      .maybeSingle();

    if (errorUsuario) {
      console.error('❌ Error obteniendo usuario app:', errorUsuario);
      return { success: false, message: 'Error obteniendo datos del usuario' };
    }

    if (!usuarioApp) {
      console.log('❌ Usuario no encontrado en usuarios_app');
      return { success: false, message: 'Usuario no encontrado' };
    }

    const idUsuarioApp = usuarioApp.id;
    console.log('🔍 ID usuario app:', idUsuarioApp);

    // Verificar si tiene crédito aprobado
    const { data: creditos, error: errorCreditos } = await supabase
      .from('creditos')
      .select('*')
      .eq('id_usuario_app', idUsuarioApp)
      .eq('estado', 'aprobado')
      .order('fecha_aprobacion', { ascending: false })
      .limit(1);

    if (errorCreditos) {
      console.error('❌ Error consultando créditos:', errorCreditos);
      return { success: false, message: 'Error consultando créditos' };
    }

    if (!creditos || creditos.length === 0) {
      console.log('❌ No tiene crédito aprobado');
      return { 
        success: true, 
        tieneCredito: false, 
        message: 'No tiene crédito aprobado' 
      };
    }

    const credito = creditos[0];
    console.log('✅ Crédito aprobado encontrado:', credito);

    return {
      success: true,
      tieneCredito: true,
      credito: credito,
      message: 'Crédito aprobado disponible'
    };

  } catch (error) {
    console.error('💥 Error en verificarCreditoAprobado:', error);
    return { 
      success: false, 
      message: `Error verificando crédito: ${error.message}` 
    };
  }
}

/**
 * Cobra usando crédito (suma a la deuda)
 * @param {string} uidCliente - UID del cliente
 * @param {number} monto - Monto a cobrar
 * @param {number} idVenta - ID de la venta
 * @returns {Promise<Object>} - Resultado del cobro
 */
export async function cobrarConCredito({ uid, monto, idVenta = null }) {
  try {
    console.log('🔍 === INICIO COBRO CON CRÉDITO ===');
    console.log('🔍 Parámetros:', { uid, monto, idVenta });

    // Verificar que el usuario tenga crédito aprobado
    const verificacionCredito = await verificarCreditoAprobado(uid);
    
    if (!verificacionCredito.success || !verificacionCredito.tieneCredito) {
      throw new Error('Usuario no tiene crédito aprobado');
    }

    // Obtener billetera actual
    const { data: billetera, error: errorBilletera } = await supabase
      .from('billeteras')
      .select('*')
      .eq('id_usuario_app', uid)
      .single();

    if (errorBilletera || !billetera) {
      throw new Error('Billetera no encontrada');
    }

    const deudaAnterior = parseFloat(billetera.deuda) || 0;
    const nuevaDeuda = deudaAnterior + monto;

    console.log('🔍 Deuda anterior:', deudaAnterior);
    console.log('🔍 Nueva deuda:', nuevaDeuda);

    // Actualizar deuda en billetera
    const { data: billeteraActualizada, error: errorActualizacion } = await supabase
      .from('billeteras')
      .update({ 
        deuda: nuevaDeuda,
        ultima_actividad: new Date().toISOString()
      })
      .eq('id_usuario_app', uid)
      .select()
      .single();

    if (errorActualizacion) {
      console.error('❌ Error actualizando deuda:', errorActualizacion);
      throw new Error('Error actualizando deuda en billetera');
    }

    // Crear transacción de crédito
    const { data: transaccion, error: errorTransaccion } = await supabase
      .from('transacciones_billetera')
      .insert({
        id_billetera: billetera.id,
        tipo: 'compra_credito',
        monto: monto,
        descripcion: `Compra a crédito - Venta #${idVenta || 'N/A'}`,
        id_venta: idVenta,
        fecha: new Date().toISOString(),
        estado: 'completada'
      })
      .select()
      .single();

    if (errorTransaccion) {
      console.error('❌ Error creando transacción:', errorTransaccion);
      // Revertir cambio en billetera
      await supabase
        .from('billeteras')
        .update({ deuda: deudaAnterior })
        .eq('id_usuario_app', uid);
      throw new Error('Error registrando transacción');
    }

    console.log('✅ Cobro con crédito exitoso');
    console.log('🔍 Transacción creada:', transaccion);

    return {
      success: true,
      tipoPago: 'credito',
      deudaAnterior: deudaAnterior,
      deudaNueva: nuevaDeuda,
      montoCobrado: monto,
      transaccion: transaccion,
      mensaje: `Compra realizada a crédito. Nueva deuda: $${nuevaDeuda.toLocaleString()}`
    };

  } catch (error) {
    console.error('💥 Error en cobrarConCredito:', error);
    return {
      success: false,
      message: error.message
    };
  }
}
