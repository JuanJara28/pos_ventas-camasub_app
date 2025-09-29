// Función de Supabase para enviar notificaciones push
// Este archivo debe ser subido como función de Supabase Edge Functions

import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  // Manejar CORS
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    // Crear cliente de Supabase
    const supabaseClient = createClient(
      Deno.env.get('https://waujafodzycstdbvrsse.supabase.co') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      {
        global: {
          headers: { Authorization: req.headers.get('Authorization') || '' },
        },
      }
    )

    const { userId, title, body, data } = await req.json()

    // Obtener token FCM del usuario
    const { data: fcmData, error: fcmError } = await supabaseClient
      .from('user_fcm_tokens')
      .select('fcm_token')
      .eq('user_id', userId)
      .eq('is_active', true)
      .single()

    if (fcmError || !fcmData) {
      throw new Error('Token FCM no encontrado para el usuario')
    }

    // Construir payload para FCM (Legacy HTTP API)
    const message = {
      to: fcmData.fcm_token,
      notification: { title, body },
      data: data || {},
      android: {
        priority: 'high',
        notification: { icon: 'ic_notification', color: '#1E3A8A', sound: 'default' },
      },
      apns: {
        headers: { 'apns-priority': '10' },
        payload: { aps: { sound: 'default', badge: 1, contentAvailable: true } },
      },
    }

    // Usar FCM V1 API con Service Account
    const serviceAccountKey = Deno.env.get('FIREBASE_SERVICE_ACCOUNT_KEY')
    if (!serviceAccountKey) {
      throw new Error('FIREBASE_SERVICE_ACCOUNT_KEY no configurado en variables de entorno')
    }

    const serviceAccount = JSON.parse(serviceAccountKey)
    
    // Crear JWT para autenticación OAuth2
    const header = {
      alg: 'RS256',
      typ: 'JWT'
    }
    
    const now = Math.floor(Date.now() / 1000)
    const payload = {
      iss: serviceAccount.client_email,
      scope: 'https://www.googleapis.com/auth/firebase.messaging',
      aud: 'https://oauth2.googleapis.com/token',
      iat: now,
      exp: now + 3600
    }

    // Codificar header y payload
    const encodedHeader = btoa(JSON.stringify(header)).replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_')
    const encodedPayload = btoa(JSON.stringify(payload)).replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_')
    const signatureInput = `${encodedHeader}.${encodedPayload}`

    // Importar clave privada
    const privateKey = await crypto.subtle.importKey(
      'pkcs8',
      new TextEncoder().encode(serviceAccount.private_key.replace(/\\n/g, '\n')),
      {
        name: 'RSASSA-PKCS1-v1_5',
        hash: 'SHA-256'
      },
      false,
      ['sign']
    )

    // Firmar JWT
    const signature = await crypto.subtle.sign(
      'RSASSA-PKCS1-v1_5',
      privateKey,
      new TextEncoder().encode(signatureInput)
    )

    const encodedSignature = btoa(String.fromCharCode(...new Uint8Array(signature)))
      .replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_')
    
    const jwt = `${signatureInput}.${encodedSignature}`

    // Obtener token de acceso OAuth2
    const tokenResponse = await fetch('https://oauth2.googleapis.com/token', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded'
      },
      body: `grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=${jwt}`
    })

    const tokenData = await tokenResponse.json()
    if (!tokenResponse.ok) {
      throw new Error('Error obteniendo token OAuth2: ' + JSON.stringify(tokenData))
    }

    // Enviar notificación con FCM V1 API
    const fcmResponse = await fetch(`https://fcm.googleapis.com/v1/projects/${serviceAccount.project_id}/messages:send`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${tokenData.access_token}`
      },
      body: JSON.stringify({ message })
    })

    const fcmResult = await fcmResponse.json()
    if (!fcmResponse.ok) {
      console.error('Error FCM:', fcmResult)
      throw new Error('Fallo al enviar notificación FCM')
    }

    // Crear notificación en la base de datos
    const { error: notificationError } = await supabaseClient
      .from('notificaciones')
      .insert({
        id_usuario_app: userId,
        titulo: title,
        mensaje: body,
        tipo: data?.tipo || 'sistema',
        leida: false,
        fecha_creacion: new Date().toISOString(),
        datos_extra: data,
      })

    if (notificationError) {
      throw new Error('Error creando notificación: ' + notificationError.message)
    }

    return new Response(
      JSON.stringify({ success: true, message: 'Notificación enviada correctamente', fcm: fcmResult }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      }
    )

  } catch (error) {
    return new Response(
      JSON.stringify({ 
        success: false, 
        error: error.message 
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 400,
      }
    )
  }
})
