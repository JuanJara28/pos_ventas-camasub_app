import { supabase } from './supabaseClient';

/**
 * Servicio para manejar las operaciones de deuda en billeteras
 */
export class BilleterasDeudaService {
  
  /**
   * Actualizar la deuda de una billetera
   * @param {number} id_billetera - ID de la billetera
   * @param {number} nuevaDeuda - Nueva cantidad de deuda
   * @returns {Promise<Object>} Resultado de la operación
   */
  static async actualizarDeuda(id_billetera, nuevaDeuda) {
    try {
      const { data, error } = await supabase
        .from('billeteras')
        .update({ 
          deuda: nuevaDeuda,
          fecha_actualizacion: new Date().toISOString()
        })
        .eq('id', id_billetera)
        .select()
        .single();

      if (error) {
        console.error('Error al actualizar deuda:', error);
        return {
          success: false,
          message: error.message,
          data: null
        };
      }

      return {
        success: true,
        message: 'Deuda actualizada exitosamente',
        data: data
      };
    } catch (error) {
      console.error('Error inesperado al actualizar deuda:', error);
      return {
        success: false,
        message: 'Error inesperado al actualizar la deuda',
        data: null
      };
    }
  }

  /**
   * Agregar deuda a una billetera
   * @param {number} id_billetera - ID de la billetera
   * @param {number} cantidad - Cantidad a agregar a la deuda
   * @returns {Promise<Object>} Resultado de la operación
   */
  static async agregarDeuda(id_billetera, cantidad) {
    try {
      // Primero obtener la deuda actual
      const { data: billetera, error: errorBilletera } = await supabase
        .from('billeteras')
        .select('deuda')
        .eq('id', id_billetera)
        .single();

      if (errorBilletera) {
        console.error('Error al obtener billetera:', errorBilletera);
        return {
          success: false,
          message: errorBilletera.message,
          data: null
        };
      }

      const deudaActual = billetera.deuda || 0;
      const nuevaDeuda = deudaActual + cantidad;

      return await this.actualizarDeuda(id_billetera, nuevaDeuda);
    } catch (error) {
      console.error('Error inesperado al agregar deuda:', error);
      return {
        success: false,
        message: 'Error inesperado al agregar la deuda',
        data: null
      };
    }
  }

  /**
   * Reducir deuda de una billetera
   * @param {number} id_billetera - ID de la billetera
   * @param {number} cantidad - Cantidad a reducir de la deuda
   * @returns {Promise<Object>} Resultado de la operación
   */
  static async reducirDeuda(id_billetera, cantidad) {
    try {
      // Primero obtener la deuda actual
      const { data: billetera, error: errorBilletera } = await supabase
        .from('billeteras')
        .select('deuda')
        .eq('id', id_billetera)
        .single();

      if (errorBilletera) {
        console.error('Error al obtener billetera:', errorBilletera);
        return {
          success: false,
          message: errorBilletera.message,
          data: null
        };
      }

      const deudaActual = billetera.deuda || 0;
      const nuevaDeuda = Math.max(0, deudaActual - cantidad); // No permitir deuda negativa

      return await this.actualizarDeuda(id_billetera, nuevaDeuda);
    } catch (error) {
      console.error('Error inesperado al reducir deuda:', error);
      return {
        success: false,
        message: 'Error inesperado al reducir la deuda',
        data: null
      };
    }
  }

  /**
   * Obtener información de deuda de una billetera
   * @param {number} id_billetera - ID de la billetera
   * @returns {Promise<Object>} Información de la billetera
   */
  static async obtenerInfoDeuda(id_billetera) {
    try {
      const { data, error } = await supabase
        .from('billeteras')
        .select('id, deuda, saldo, limite_diario, limite_transaccion, estado')
        .eq('id', id_billetera)
        .single();

      if (error) {
        console.error('Error al obtener información de deuda:', error);
        return {
          success: false,
          message: error.message,
          data: null
        };
      }

      return {
        success: true,
        message: 'Información obtenida exitosamente',
        data: data
      };
    } catch (error) {
      console.error('Error inesperado al obtener información de deuda:', error);
      return {
        success: false,
        message: 'Error inesperado al obtener la información',
        data: null
      };
    }
  }

  /**
   * Obtener información de deuda por usuario de app
   * @param {string} id_usuario_app - ID del usuario de la app
   * @returns {Promise<Object>} Información de la billetera del usuario
   */
  static async obtenerDeudaPorUsuario(id_usuario_app) {
    try {
      const { data, error } = await supabase
        .from('billeteras')
        .select(`
          id,
          deuda,
          saldo,
          limite_diario,
          limite_transaccion,
          estado,
          fecha_creacion,
          fecha_actualizacion
        `)
        .eq('id_usuario_app', id_usuario_app)
        .single();

      if (error) {
        console.error('Error al obtener deuda por usuario:', error);
        return {
          success: false,
          message: error.message,
          data: null
        };
      }

      return {
        success: true,
        message: 'Información de deuda obtenida exitosamente',
        data: data
      };
    } catch (error) {
      console.error('Error inesperado al obtener deuda por usuario:', error);
      return {
        success: false,
        message: 'Error inesperado al obtener la información de deuda',
        data: null
      };
    }
  }

  /**
   * Verificar si un usuario puede realizar una compra a crédito
   * @param {string} id_usuario_app - ID del usuario de la app
   * @param {number} montoCompra - Monto de la compra
   * @returns {Promise<Object>} Resultado de la verificación
   */
  static async verificarCreditoDisponible(id_usuario_app, montoCompra) {
    try {
      const { data, error } = await supabase
        .from('billeteras')
        .select('deuda, saldo, limite_diario, limite_transaccion, estado')
        .eq('id_usuario_app', id_usuario_app)
        .single();

      if (error) {
        console.error('Error al verificar crédito disponible:', error);
        return {
          success: false,
          message: error.message,
          puedeComprar: false
        };
      }

      const deudaActual = data.deuda || 0;
      const saldoActual = data.saldo || 0;
      const limiteDiario = data.limite_diario || 0;
      const limiteTransaccion = data.limite_transaccion || 0;
      const estado = data.estado;

      // Verificar si la billetera está activa
      if (estado !== 'activo') {
        return {
          success: true,
          message: 'La billetera no está activa',
          puedeComprar: false,
          razon: 'billetera_inactiva'
        };
      }

      // Verificar límite de transacción - deshabilitado para crédito ilimitado
      // if (montoCompra > limiteTransaccion) {
      //   return {
      //     success: true,
      //     message: 'El monto excede el límite de transacción',
      //     puedeComprar: false,
      //     razon: 'limite_transaccion_excedido'
      //   };
      // }

      // Verificar límite diario (esto requeriría un cálculo más complejo)
      // Por simplicidad, asumimos que el límite diario se maneja en otra parte

      return {
        success: true,
        message: 'Verificación completada',
        puedeComprar: true,
        datos: {
          deudaActual,
          saldoActual,
          limiteDiario,
          limiteTransaccion
        }
      };
    } catch (error) {
      console.error('Error inesperado al verificar crédito:', error);
      return {
        success: false,
        message: 'Error inesperado al verificar el crédito',
        puedeComprar: false
      };
    }
  }

  /**
   * Obtener estadísticas de deudas
   * @returns {Promise<Object>} Estadísticas de deudas
   */
  static async obtenerEstadisticasDeudas() {
    try {
      const { data, error } = await supabase
        .from('billeteras')
        .select('deuda, saldo, estado');

      if (error) {
        console.error('Error al obtener estadísticas de deudas:', error);
        return {
          success: false,
          message: error.message,
          data: null
        };
      }

      // Calcular estadísticas
      const estadisticas = {
        totalBilleteras: data.length,
        billeterasConDeuda: data.filter(item => (item.deuda || 0) > 0).length,
        deudaTotal: data.reduce((sum, item) => sum + (item.deuda || 0), 0),
        saldoTotal: data.reduce((sum, item) => sum + (item.saldo || 0), 0),
        billeterasActivas: data.filter(item => item.estado === 'activo').length
      };

      return {
        success: true,
        message: 'Estadísticas obtenidas exitosamente',
        data: estadisticas
      };
    } catch (error) {
      console.error('Error inesperado al obtener estadísticas:', error);
      return {
        success: false,
        message: 'Error inesperado al obtener las estadísticas',
        data: null
      };
    }
  }
}

export default BilleterasDeudaService;
