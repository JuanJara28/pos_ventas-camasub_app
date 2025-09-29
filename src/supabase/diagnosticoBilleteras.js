import { supabase } from "./supabase.config";

// Script de diagnóstico para verificar problemas con billeteras
export async function diagnosticarBilleteras(uid) {
  console.log('🔍 === DIAGNÓSTICO DE BILLETERAS ===');
  console.log('🔍 UID a diagnosticar:', uid);
  
  try {
    // 1. Verificar si el usuario existe en usuarios_app
    console.log('\n🔍 1. Verificando usuario en usuarios_app...');
    const { data: usuario, error: errorUsuario } = await supabase
      .from('usuarios_app')
      .select('*')
      .eq('id_auth_supabase', uid)
      .maybeSingle();
    
    console.log('🔍 Usuario encontrado:', usuario);
    console.log('🔍 Error usuario:', errorUsuario);
    
    if (!usuario) {
      console.log('❌ Usuario no encontrado en usuarios_app');
      return { success: false, error: 'Usuario no encontrado' };
    }
    
    // 2. Verificar si existe billetera para este usuario
    console.log('\n🔍 2. Verificando billetera...');
    const { data: billetera, error: errorBilletera } = await supabase
      .from('billeteras')
      .select('*')
      .eq('id_usuario_app', uid)
      .maybeSingle();
    
    console.log('🔍 Billetera encontrada:', billetera);
    console.log('🔍 Error billetera:', errorBilletera);
    
    if (!billetera) {
      console.log('❌ Billetera no encontrada');
      return { success: false, error: 'Billetera no encontrada' };
    }
    
    // 3. Verificar políticas RLS
    console.log('\n🔍 3. Verificando políticas RLS...');
    const { data: politicas, error: errorPoliticas } = await supabase
      .rpc('get_table_policies', { table_name: 'billeteras' });
    
    console.log('🔍 Políticas encontradas:', politicas);
    console.log('🔍 Error políticas:', errorPoliticas);
    
    // 4. Intentar una actualización de prueba (solo logging)
    console.log('\n🔍 4. Probando actualización...');
    const saldoAnterior = billetera.saldo;
    const nuevoSaldo = saldoAnterior; // No cambiar el saldo, solo probar
    
    const { data: updateTest, error: errorUpdate } = await supabase
      .from('billeteras')
      .update({ 
        fecha_actualizacion: new Date().toISOString(),
        ultima_actividad: new Date().toISOString()
      })
      .eq('id', billetera.id)
      .select();
    
    console.log('🔍 Resultado actualización prueba:', updateTest);
    console.log('🔍 Error actualización:', errorUpdate);
    
    if (errorUpdate) {
      console.log('❌ Error en actualización de prueba:', errorUpdate.message);
      return { 
        success: false, 
        error: `Error de actualización: ${errorUpdate.message}`,
        detalles: {
          usuario: !!usuario,
          billetera: !!billetera,
          saldo: billetera.saldo,
          errorUpdate: errorUpdate.message
        }
      };
    }
    
    console.log('✅ Diagnóstico completado exitosamente');
    return {
      success: true,
      detalles: {
        usuario: usuario,
        billetera: billetera,
        saldo: billetera.saldo,
        politicas: politicas
      }
    };
    
  } catch (error) {
    console.error('❌ Error en diagnóstico:', error);
    return { success: false, error: error.message };
  }
}

// Función para crear políticas RLS si no existen
export async function crearPoliticasRLSBilleteras() {
  console.log('🔍 === CREANDO POLÍTICAS RLS PARA BILLETERAS ===');
  
  try {
    // Primero verificar si RLS está habilitado
    console.log('🔍 Verificando si RLS está habilitado...');
    
    // Política para SELECT - permitir lectura de billeteras (más permisiva para el POS)
    const { error: errorSelect } = await supabase.rpc('exec_sql', {
      sql: `
        DROP POLICY IF EXISTS "usuarios_ven_su_billetera" ON public.billeteras;
        CREATE POLICY "usuarios_ven_su_billetera" ON public.billeteras
        FOR SELECT USING (true);
      `
    });
    
    // Política para UPDATE - permitir actualización de billeteras (más permisiva para el POS)
    const { error: errorUpdate } = await supabase.rpc('exec_sql', {
      sql: `
        DROP POLICY IF EXISTS "usuarios_actualizan_su_billetera" ON public.billeteras;
        CREATE POLICY "usuarios_actualizan_su_billetera" ON public.billeteras
        FOR UPDATE USING (true);
      `
    });
    
    // Política para INSERT - permitir creación de billeteras
    const { error: errorInsert } = await supabase.rpc('exec_sql', {
      sql: `
        DROP POLICY IF EXISTS "permitir_crear_billeteras" ON public.billeteras;
        CREATE POLICY "permitir_crear_billeteras" ON public.billeteras
        FOR INSERT WITH CHECK (true);
      `
    });
    
    console.log('🔍 Error SELECT:', errorSelect);
    console.log('🔍 Error UPDATE:', errorUpdate);
    console.log('🔍 Error INSERT:', errorInsert);
    
    if (errorSelect || errorUpdate || errorInsert) {
      console.log('❌ Error creando políticas RLS');
      return { success: false, errors: { errorSelect, errorUpdate, errorInsert } };
    }
    
    console.log('✅ Políticas RLS creadas exitosamente (modo permisivo para POS)');
    return { success: true };
    
  } catch (error) {
    console.error('❌ Error creando políticas:', error);
    return { success: false, error: error.message };
  }
}

// Función alternativa para deshabilitar RLS temporalmente
export async function deshabilitarRLSBilleteras() {
  console.log('🔍 === DESHABILITANDO RLS TEMPORALMENTE ===');
  
  try {
    const { error } = await supabase.rpc('exec_sql', {
      sql: `ALTER TABLE public.billeteras DISABLE ROW LEVEL SECURITY;`
    });
    
    if (error) {
      console.log('❌ Error deshabilitando RLS:', error);
      return { success: false, error: error.message };
    }
    
    console.log('✅ RLS deshabilitado temporalmente');
    return { success: true };
    
  } catch (error) {
    console.error('❌ Error deshabilitando RLS:', error);
    return { success: false, error: error.message };
  }
}
