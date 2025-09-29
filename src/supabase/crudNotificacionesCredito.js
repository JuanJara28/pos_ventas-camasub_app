import { supabase } from './supabase.config';

/**
 * Servicio para manejar notificaciones relacionadas con crédito
 */
export class NotificacionesCreditoService {
  
  /**
   * Enviar notificación de aprobación de crédito
   * @param {Object} solicitud - Datos de la solicitud de crédito
   * @param {string} observaciones - Observaciones del administrador
   */
  static async enviarNotificacionAprobacion(solicitud, observaciones = '') {
    try {
      const titulo = '✅ Crédito Aprobado';
      const mensaje = `Tu solicitud de crédito ha sido aprobada. Ahora puedes realizar compras sin límite de monto.${observaciones ? `\n\nObservaciones: ${observaciones}` : ''}`;
      
      // Crear notificación interna
      await this.crearNotificacionInterna({
        id_usuario_app: solicitud.id_usuario_app,
        titulo,
        mensaje,
        tipo: 'credito_aprobado',
        datos_extra: {
          solicitud_id: solicitud.id,
          monto_aprobado: solicitud.monto_aprobado,
          fecha_aprobacion: solicitud.fecha_aprobacion,
          observaciones
        }
      });

      // Enviar notificación push
      await this.enviarNotificacionPush({
        id_usuario_app: solicitud.id_usuario_app,
        titulo,
        mensaje,
        tipo: 'credito_aprobado',
        datos: {
          solicitud_id: solicitud.id,
          monto_aprobado: solicitud.monto_aprobado,
          fecha_aprobacion: solicitud.fecha_aprobacion
        }
      });

      console.log('✅ Notificación de aprobación enviada a usuario:', solicitud.id_usuario_app);
    } catch (error) {
      console.error('❌ Error enviando notificación de aprobación:', error);
      throw error;
    }
  }

  /**
   * Enviar notificación de rechazo de crédito
   * @param {Object} solicitud - Datos de la solicitud de crédito
   * @param {string} observaciones - Observaciones del administrador
   */
  static async enviarNotificacionRechazo(solicitud, observaciones = '') {
    try {
      const titulo = '❌ Crédito Rechazado';
      const mensaje = `Tu solicitud de crédito ha sido rechazada.${observaciones ? `\n\nMotivo: ${observaciones}` : '\n\nPuedes contactar al administrador para más información.'}`;
      
      // Crear notificación interna
      await this.crearNotificacionInterna({
        id_usuario_app: solicitud.id_usuario_app,
        titulo,
        mensaje,
        tipo: 'credito_rechazado',
        datos_extra: {
          solicitud_id: solicitud.id,
          fecha_rechazo: new Date().toISOString(),
          observaciones
        }
      });

      // Enviar notificación push
      await this.enviarNotificacionPush({
        id_usuario_app: solicitud.id_usuario_app,
        titulo,
        mensaje,
        tipo: 'credito_rechazado',
        datos: {
          solicitud_id: solicitud.id,
          fecha_rechazo: new Date().toISOString()
        }
      });

      console.log('✅ Notificación de rechazo enviada a usuario:', solicitud.id_usuario_app);
    } catch (error) {
      console.error('❌ Error enviando notificación de rechazo:', error);
      throw error;
    }
  }

  /**
   * Crear notificación interna en la base de datos
   * @param {Object} datos - Datos de la notificación
   */
  static async crearNotificacionInterna({
    id_usuario_app,
    titulo,
    mensaje,
    tipo,
    datos_extra = {}
  }) {
    try {
      const { error } = await supabase
        .from('notificaciones')
        .insert({
          id_usuario_app,
          titulo,
          mensaje,
          tipo,
          leida: false,
          fecha_creacion: new Date().toISOString(),
          datos_extra
        });

      if (error) {
        throw error;
      }

      console.log('✅ Notificación interna creada:', titulo);
    } catch (error) {
      console.error('❌ Error creando notificación interna:', error);
      throw error;
    }
  }

  /**
   * Enviar notificación push usando Firebase Functions
   * @param {Object} datos - Datos de la notificación push
   */
  static async enviarNotificacionPush({
    id_usuario_app,
    titulo,
    mensaje,
    tipo,
    datos = {}
  }) {
    try {
      // Obtener el token FCM del usuario
      const { data: fcmData, error: fcmError } = await supabase
        .from('user_fcm_tokens')
        .select('fcm_token')
        .eq('user_id', id_usuario_app)
        .eq('is_active', true)
        .order('updated_at', { ascending: false })
        .limit(1)
        .single();

      if (fcmError || !fcmData) {
        console.warn('⚠️ No se encontró token FCM para usuario:', id_usuario_app);
        return;
      }

      // Enviar push notification usando Firebase Functions
      const { error: pushError } = await supabase.functions.invoke('sendPush', {
        body: {
          token: fcmData.fcm_token,
          title: titulo,
          body: mensaje,
          data: {
            tipo,
            ...datos
          }
        }
      });

      if (pushError) {
        console.warn('⚠️ Error enviando push notification:', pushError);
      } else {
        console.log('✅ Push notification enviada a usuario:', id_usuario_app);
      }
    } catch (error) {
      console.error('❌ Error enviando notificación push:', error);
      // No lanzar error para no interrumpir el flujo principal
    }
  }

  /**
   * Obtener notificaciones de crédito de un usuario
   * @param {string} id_usuario_app - ID del usuario
   * @param {number} limit - Límite de notificaciones
   */
  static async obtenerNotificacionesCredito(id_usuario_app, limit = 10) {
    try {
      const { data, error } = await supabase
        .from('notificaciones')
        .select('*')
        .eq('id_usuario_app', id_usuario_app)
        .in('tipo', ['credito_aprobado', 'credito_rechazado'])
        .order('fecha_creacion', { ascending: false })
        .limit(limit);

      if (error) {
        throw error;
      }

      return data;
    } catch (error) {
      console.error('❌ Error obteniendo notificaciones de crédito:', error);
      throw error;
    }
  }

  /**
   * Marcar notificación como leída
   * @param {number} id_notificacion - ID de la notificación
   */
  static async marcarComoLeida(id_notificacion) {
    try {
      const { error } = await supabase
        .from('notificaciones')
        .update({ leida: true })
        .eq('id', id_notificacion);

      if (error) {
        throw error;
      }

      console.log('✅ Notificación marcada como leída:', id_notificacion);
    } catch (error) {
      console.error('❌ Error marcando notificación como leída:', error);
      throw error;
    }
  }
}
