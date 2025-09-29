import { supabase } from "./supabase.config";

// Busca usuario por UID (id_auth_supabase) en la tabla usuarios_app
export async function buscarUsuarioPorUid(uid) {
  console.log('🔍 === BUSCANDO USUARIO POR UID ===');
  console.log('🔍 UID recibido:', uid);
  console.log('🔍 Tipo de UID:', typeof uid);
  
  const { data, error } = await supabase
    .from("usuarios_app")
    .select("*, billeteras(*)")
    .eq("id_auth_supabase", uid)
    .maybeSingle();
    
  console.log('🔍 === RESULTADO DE BÚSQUEDA DE USUARIO ===');
  console.log('🔍 Data encontrada:', data);
  console.log('🔍 Error:', error);
  console.log('🔍 Usuario existe?', !!data);
  console.log('🔍 Tiene billeteras?', !!data?.billeteras);
    
  if (error) {
    console.error('❌ Error en consulta de usuario:', error);
    throw new Error(error.message);
  }
  
  console.log('🔍 Datos obtenidos de la consulta:', data);
  console.log('🔍 Billeteras encontradas:', data?.billeteras);
  
  if (data && data.billeteras) {
    console.log('🔍 Saldo de la billetera:', data.billeteras.saldo);
    console.log('🔍 Tipo de saldo:', typeof data.billeteras.saldo);
  }
  
  return data;
}

// Función alternativa para buscar billetera directamente
export async function buscarBilleteraDirecta(uid) {
  console.log('🔍 Buscando billetera directamente con UID:', uid);
  
  const { data, error } = await supabase
    .from("billeteras")
    .select("*")
    .eq("id_usuario_app", uid)
    .maybeSingle();
    
  if (error) {
    console.error('❌ Error en consulta directa de billetera:', error);
    throw new Error(error.message);
  }
  
  console.log('🔍 Billetera encontrada directamente:', data);
  
  return data;
}

// Verifica saldo y descuenta si es suficiente
export async function cobrarConBilletera({ uid, monto, idVenta = null }) {
  console.log('🔍 === INICIO COBRAR CON BILLETERA ===');
  console.log('🔍 Parámetros recibidos:', { uid, monto, idVenta });
  console.log('🔍 Tipo de uid:', typeof uid);
  console.log('🔍 Tipo de monto:', typeof monto);
  console.log('🔍 Tipo de idVenta:', typeof idVenta);
  console.log('🔍 idVenta es null?', idVenta === null);
  console.log('🔍 idVenta es undefined?', idVenta === undefined);
  console.log('🔍 idVenta como string:', String(idVenta));
  console.log('🔍 idVenta como number:', Number(idVenta));
  console.log('🔍 idVenta parseInt:', parseInt(idVenta));
  console.log('🔍 idVenta es NaN?', isNaN(parseInt(idVenta)));
  
  // Validar parámetros
  if (!uid) throw new Error("UID es requerido");
  if (!monto || monto <= 0) throw new Error("Monto debe ser mayor a 0");
  
  // Buscar usuario y billetera
  const usuario = await buscarUsuarioPorUid(uid);
  if (!usuario) throw new Error("Usuario no encontrado");
  
  // Si no se encontró billetera en el join, buscar directamente
  let billetera = usuario.billeteras;
  if (!billetera) {
    console.log('🔍 No se encontró billetera en el join, buscando directamente...');
    billetera = await buscarBilleteraDirecta(uid);
    if (!billetera) throw new Error("Billetera no encontrada");
  }
  
  if (billetera.saldo < monto) throw new Error("Saldo insuficiente");

  console.log('🔍 === ANÁLISIS DE BILLETERA ===');
  console.log('🔍 Usuario completo:', usuario);
  console.log('🔍 Billetera encontrada:', billetera);
  console.log('🔍 Tipo de billetera:', typeof billetera);
  console.log('🔍 Es array?', Array.isArray(billetera));
  console.log('🔍 Propiedades de billetera:', Object.keys(billetera));
  console.log('🔍 ID de billetera:', billetera.id);
  console.log('🔍 Tipo del ID:', typeof billetera.id);
  console.log('🔍 Saldo de billetera:', billetera.saldo);
  console.log('🔍 Tipo del saldo:', typeof billetera.saldo);

  // Si billetera es un array, tomar el primer elemento
  if (Array.isArray(billetera)) {
    console.log('🔍 Billetera es array, tomando primer elemento');
    billetera = billetera[0];
    console.log('🔍 Primer elemento:', billetera);
    console.log('🔍 ID del primer elemento:', billetera?.id);
    console.log('🔍 Saldo del primer elemento:', billetera?.saldo);
  }

  if (!billetera || !billetera.id) {
    throw new Error(`Billetera no válida. ID: ${billetera?.id}, Tipo: ${typeof billetera?.id}`);
  }

  console.log('🔍 Usuario encontrado:', {
    id: billetera.id,
    saldo: billetera.saldo,
    idVenta: idVenta
  });

  const nuevoSaldo = billetera.saldo - monto;

  // Crear transacción en transacciones_billetera usando función de BD
  try {
    // Preparar parámetros para la función RPC
    const parametrosRPC = {
      p_id_billetera: billetera.id,
      p_tipo: 'pago',
      p_monto: -monto,
      p_descripcion: 'Pago en tienda POS',
      p_estado: 'completada'
    };
    
            // Solo agregar id_venta si no es null/undefined y es un número válido
            console.log('🔍 === VALIDACIÓN ID VENTA PARA RPC ===');
            console.log('🔍 idVenta original:', idVenta);
            console.log('🔍 idVenta !== null?', idVenta !== null);
            console.log('🔍 idVenta !== undefined?', idVenta !== undefined);
            console.log('🔍 idVenta !== "undefined"?', idVenta !== 'undefined');
            console.log('🔍 !isNaN(parseInt(idVenta))?', !isNaN(parseInt(idVenta)));
            console.log('🔍 parseInt(idVenta):', parseInt(idVenta));
            
            if (idVenta && idVenta !== null && idVenta !== 'undefined' && !isNaN(parseInt(idVenta))) {
              parametrosRPC.p_id_venta = parseInt(idVenta);
              console.log('✅ ID de venta válido para RPC:', parametrosRPC.p_id_venta);
            } else {
              console.log('⚠️ ID de venta no válido para RPC, omitiendo:', idVenta);
            }
    
    console.log('🔍 Parámetros RPC:', parametrosRPC);
    
    const { data: resultadoTransaccion, error: errorTransaccion } = await supabase
      .rpc('crear_transaccion_billetera', parametrosRPC);

    if (errorTransaccion) {
      console.warn('No se pudo crear transacción usando función RPC:', errorTransaccion.message);
      // Intentar inserción directa como fallback
      const datosInsercion = {
        id_billetera: billetera.id,
        tipo: "pago",
        monto: -monto,
        descripcion: "Pago en tienda POS",
        estado: "completada"
      };
      
              // Solo agregar id_venta si no es null/undefined y es un número válido
              console.log('🔍 === VALIDACIÓN ID VENTA PARA INSERCIÓN DIRECTA ===');
              console.log('🔍 idVenta original:', idVenta);
              console.log('🔍 idVenta !== null?', idVenta !== null);
              console.log('🔍 idVenta !== undefined?', idVenta !== undefined);
              console.log('🔍 idVenta !== "undefined"?', idVenta !== 'undefined');
              console.log('🔍 !isNaN(parseInt(idVenta))?', !isNaN(parseInt(idVenta)));
              console.log('🔍 parseInt(idVenta):', parseInt(idVenta));
              
              if (idVenta && idVenta !== null && idVenta !== 'undefined' && !isNaN(parseInt(idVenta))) {
                datosInsercion.id_venta = parseInt(idVenta);
                console.log('✅ ID de venta válido para inserción directa:', datosInsercion.id_venta);
              } else {
                console.log('⚠️ ID de venta no válido para inserción directa, omitiendo:', idVenta);
              }
      
      console.log('🔍 Datos inserción directa:', datosInsercion);
      
      const { error: errorDirecto } = await supabase
        .from("transacciones_billetera")
        .insert(datosInsercion);
      
      if (errorDirecto) {
        console.warn('No se pudo crear transacción directamente:', errorDirecto.message);
        // Continuar sin la transacción
      }
    } else {
      console.log('Transacción creada exitosamente:', resultadoTransaccion);
    }
  } catch (error) {
    console.warn('Error al crear transacción:', error.message);
    // Continuar sin la transacción
  }

  // Actualizar saldo en billeteras
  console.log('🔍 === ACTUALIZANDO SALDO EN BILLETERA ===');
  console.log('🔍 ID de billetera:', billetera.id);
  console.log('🔍 Saldo anterior:', billetera.saldo);
  console.log('🔍 Monto a descontar:', monto);
  console.log('🔍 Nuevo saldo calculado:', nuevoSaldo);
  
  const { data: updateData, error } = await supabase
    .from("billeteras")
    .update({ 
      saldo: nuevoSaldo,
      fecha_actualizacion: new Date().toISOString(),
      ultima_actividad: new Date().toISOString()
    })
    .eq("id", billetera.id)
    .select();
  
  console.log('🔍 === RESULTADO DE ACTUALIZACIÓN ===');
  console.log('🔍 Data de actualización:', updateData);
  console.log('🔍 Error de actualización:', error);
  console.log('🔍 Registros afectados:', updateData?.length || 0);
  
  if (error) {
    console.error('❌ Error actualizando billetera:', error);
    throw new Error(`Error actualizando billetera: ${error.message}`);
  }
  
  // Verificar que la actualización afectó al menos un registro
  if (!updateData || updateData.length === 0) {
    console.error('❌ La actualización no afectó ningún registro');
    console.log('🔍 Esto puede deberse a:');
    console.log('🔍 1. Políticas RLS que bloquean la actualización');
    console.log('🔍 2. ID de billetera incorrecto');
    console.log('🔍 3. Usuario sin permisos de actualización');
    
    // Intentar verificar el registro actual
    console.log('🔍 Verificando registro actual...');
    const { data: registroActual, error: errorVerificacion } = await supabase
      .from('billeteras')
      .select('*')
      .eq('id', billetera.id)
      .single();
    
    console.log('🔍 Registro actual:', registroActual);
    console.log('🔍 Error verificación:', errorVerificacion);
    
    throw new Error('La actualización no afectó ningún registro. Posible problema con políticas RLS.');
  }
  
  console.log('✅ Billetera actualizada exitosamente');
  
  const resultado = {
    success: true,
    saldoAnterior: billetera.saldo,
    saldoNuevo: nuevoSaldo,
    montoDescontado: monto
  };
  
  console.log('🔍 === RESULTADO FINAL DE COBRAR CON BILLETERA ===');
  console.log('🔍 Resultado completo:', resultado);
  console.log('🔍 Success:', resultado.success);
  console.log('🔍 Saldo anterior:', resultado.saldoAnterior);
  console.log('🔍 Saldo nuevo:', resultado.saldoNuevo);
  console.log('🔍 Monto descontado:', resultado.montoDescontado);
  
  return resultado;
}

// Recargar saldo a la billetera del usuario
export async function recargarBilletera({ uid, monto, metodo = "efectivo", descripcion = "Recarga manual en POS" }) {
  if (!uid) throw new Error("UID es requerido");
  const montoNumero = parseFloat(monto);
  if (isNaN(montoNumero) || montoNumero <= 0) throw new Error("Monto inválido");

  // Buscar usuario y billetera
  const usuario = await buscarUsuarioPorUid(uid);
  if (!usuario) throw new Error("Usuario no encontrado");

  let billetera = usuario.billeteras || (await buscarBilleteraDirecta(uid));
  if (Array.isArray(billetera)) billetera = billetera[0];
  if (!billetera || !billetera.id) throw new Error("Billetera no encontrada");

  const nuevoSaldo = (parseFloat(billetera.saldo) || 0) + montoNumero;

  // Registrar transacción de recarga
  try {
    const { error: errorTxn } = await supabase.from("transacciones_billetera").insert({
      id_billetera: billetera.id,
      tipo: "recarga",
      monto: montoNumero,
      descripcion: `${descripcion} - método: ${metodo}`,
      estado: "completada",
    });
    if (errorTxn) {
      console.warn("No se pudo registrar transacción de recarga:", errorTxn.message);
    }
  } catch (e) {
    console.warn("Fallo al insertar transacción de recarga:", e.message);
  }

  // Actualizar saldo
  const { data, error } = await supabase
    .from("billeteras")
    .update({
      saldo: nuevoSaldo,
      fecha_actualizacion: new Date().toISOString(),
      ultima_actividad: new Date().toISOString(),
    })
    .eq("id", billetera.id)
    .select();

  if (error) throw new Error(error.message);

  return { success: true, saldoAnterior: billetera.saldo, saldoNuevo: nuevoSaldo };
}
