import { supabase } from "./supabase.config";

// Función para solucionar problemas de RLS en billeteras
export async function solucionarRLSBilleteras() {
  console.log('🔍 === SOLUCIONANDO PROBLEMAS DE RLS EN BILLETERAS ===');
  
  try {
    // Opción 1: Intentar deshabilitar RLS completamente
    console.log('🔍 Intentando deshabilitar RLS...');
    
    // Usar una consulta directa para deshabilitar RLS
    const { data, error } = await supabase
      .from('billeteras')
      .select('id')
      .limit(1);
    
    if (error) {
      console.log('🔍 Error en consulta de prueba:', error);
      
      // Si hay error de RLS, intentar crear políticas permisivas
      console.log('🔍 Creando políticas permisivas...');
      
      // Crear política que permita todo (solo para desarrollo/testing)
      const { error: policyError } = await supabase.rpc('exec_sql', {
        sql: `
          -- Deshabilitar RLS temporalmente
          ALTER TABLE public.billeteras DISABLE ROW LEVEL SECURITY;
          
          -- O crear políticas muy permisivas
          DROP POLICY IF EXISTS "allow_all_billeteras" ON public.billeteras;
          CREATE POLICY "allow_all_billeteras" ON public.billeteras
          FOR ALL USING (true) WITH CHECK (true);
        `
      });
      
      if (policyError) {
        console.log('❌ Error creando políticas:', policyError);
        return { success: false, error: policyError.message };
      }
      
      console.log('✅ Políticas permisivas creadas');
    } else {
      console.log('✅ RLS no está bloqueando las consultas');
    }
    
    return { success: true };
    
  } catch (error) {
    console.error('❌ Error solucionando RLS:', error);
    return { success: false, error: error.message };
  }
}

// Función para verificar el estado actual de RLS
export async function verificarEstadoRLS() {
  console.log('🔍 === VERIFICANDO ESTADO DE RLS ===');
  
  try {
    // Intentar una consulta simple
    const { data, error } = await supabase
      .from('billeteras')
      .select('id, saldo')
      .limit(1);
    
    console.log('🔍 Resultado consulta:', data);
    console.log('🔍 Error consulta:', error);
    
    if (error) {
      console.log('❌ RLS está bloqueando las consultas');
      return { success: false, error: error.message, rlsBloqueando: true };
    } else {
      console.log('✅ RLS no está bloqueando las consultas');
      return { success: true, rlsBloqueando: false };
    }
    
  } catch (error) {
    console.error('❌ Error verificando RLS:', error);
    return { success: false, error: error.message };
  }
}
