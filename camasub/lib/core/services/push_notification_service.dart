import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../config/supabase_config.dart';

class PushNotificationService {
  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static String? _fcmToken;
  static String? get fcmToken => _fcmToken;

  // Inicializar el servicio de notificaciones push
  static Future<void> initialize() async {
    try {
      // Configurar notificaciones locales
      await _initializeLocalNotifications();

      // Solicitar permisos
      await _requestPermissions();

      // Obtener token FCM
      await _getFCMToken();

      // Configurar manejadores de mensajes
      _setupMessageHandlers();

      print('✅ Push Notification Service inicializado correctamente');
    } catch (e) {
      print('❌ Error inicializando Push Notification Service: $e');
    }
  }

  // Configurar notificaciones locales
  static Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
  }

  // Solicitar permisos de notificaciones
  static Future<void> _requestPermissions() async {
    if (Platform.isAndroid) {
      await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
    } else if (Platform.isIOS) {
      await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );
    }
  }

  // Obtener token FCM
  static Future<void> _getFCMToken() async {
    try {
      _fcmToken = await _firebaseMessaging.getToken();
      print('📱 FCM Token: $_fcmToken');

      // Guardar token en Supabase
      await _saveTokenToSupabase(_fcmToken);
    } catch (e) {
      print('❌ Error obteniendo FCM token: $e');
    }
  }

  // Guardar token en Supabase
  static Future<void> _saveTokenToSupabase(String? token) async {
    if (token == null) return;

    try {
      final user = SupabaseConfig.supabase.auth.currentUser;
      if (user == null) return;

      await SupabaseConfig.supabase.from('user_fcm_tokens').upsert({
        'user_id': user.id,
        'fcm_token': token,
        'platform': Platform.isAndroid ? 'android' : 'ios',
        'updated_at': DateTime.now().toIso8601String(),
      });

      print('✅ Token FCM guardado en Supabase');
    } catch (e) {
      print('❌ Error guardando token FCM: $e');
    }
  }

  // Configurar manejadores de mensajes
  static void _setupMessageHandlers() {
    // Mensaje cuando la app está en primer plano
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Mensaje cuando la app está en segundo plano pero abierta
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);

    // Mensaje cuando la app está completamente cerrada
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleBackgroundMessage(message);
      }
    });
  }

  // Manejar mensaje en primer plano
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print(
      '📨 Mensaje recibido en primer plano: ${message.notification?.title}',
    );

    // Mostrar notificación local
    await _showLocalNotification(message);
  }

  // Manejar mensaje en segundo plano
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    print(
      '📨 Mensaje recibido en segundo plano: ${message.notification?.title}',
    );

    // Aquí puedes manejar la navegación o acciones específicas
    // cuando el usuario toca la notificación
  }

  // Mostrar notificación local
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'camasub_channel',
          'Camasub Notifications',
          channelDescription: 'Notificaciones de la aplicación Camasub',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
        );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _localNotifications.show(
      message.hashCode,
      message.notification?.title ?? 'Nueva notificación',
      message.notification?.body ?? 'Tienes una nueva notificación',
      platformChannelSpecifics,
      payload: message.data.toString(),
    );
  }

  // Manejar cuando se toca una notificación
  static void _onNotificationTapped(NotificationResponse response) {
    print('🔔 Notificación tocada: ${response.payload}');

    // Aquí puedes manejar la navegación específica
    // basada en el tipo de notificación
  }

  // Suscribirse a un tema
  static Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      print('✅ Suscrito al tema: $topic');
    } catch (e) {
      print('❌ Error suscribiéndose al tema $topic: $e');
    }
  }

  // Desuscribirse de un tema
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      print('✅ Desuscrito del tema: $topic');
    } catch (e) {
      print('❌ Error desuscribiéndose del tema $topic: $e');
    }
  }

  // Enviar notificación push a un usuario específico
  static Future<void> enviarNotificacionPush({
    required String titulo,
    required String mensaje,
    Map<String, dynamic>? datos,
  }) async {
    try {
      const AndroidNotificationDetails androidPlatformChannelSpecifics =
          AndroidNotificationDetails(
            'camasub_channel',
            'Camasub Notifications',
            channelDescription: 'Notificaciones de la aplicación Camasub',
            importance: Importance.high,
            priority: Priority.high,
            showWhen: true,
            icon: '@mipmap/ic_launcher',
          );

      const DarwinNotificationDetails iOSPlatformChannelSpecifics =
          DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          );

      const NotificationDetails platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
        iOS: iOSPlatformChannelSpecifics,
      );

      await _localNotifications.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        titulo,
        mensaje,
        platformChannelSpecifics,
        payload: datos?.toString(),
      );

      print('✅ Notificación push local enviada: $titulo');
    } catch (e) {
      print('❌ Error enviando notificación push local: $e');
    }
  }

  // Manejar notificaciones de crédito específicamente
  static Future<void> manejarNotificacionCredito(
    Map<String, dynamic> data,
  ) async {
    try {
      final tipo = data['tipo'] as String?;

      if (tipo == 'credito_aprobado') {
        await enviarNotificacionPush(
          titulo: '✅ Crédito Aprobado',
          mensaje:
              'Tu solicitud de crédito ha sido aprobada. ¡Ahora puedes comprar sin límite!',
          datos: data,
        );
      } else if (tipo == 'credito_rechazado') {
        await enviarNotificacionPush(
          titulo: '❌ Crédito Rechazado',
          mensaje:
              'Tu solicitud de crédito ha sido rechazada. Contacta al administrador.',
          datos: data,
        );
      }
    } catch (e) {
      print('❌ Error manejando notificación de crédito: $e');
    }
  }

  static Future<void> sendPushNotification({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      // Aquí necesitarías implementar un endpoint en tu backend
      // que use el token FCM del usuario para enviar la notificación
      print('📤 Enviando notificación push a usuario: $userId');
      print('📤 Título: $title');
      print('📤 Cuerpo: $body');
      print('📤 Datos: $data');
    } catch (e) {
      print('❌ Error enviando notificación push: $e');
    }
  }
}

// Handler para mensajes en segundo plano (debe ser una función de nivel superior)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📨 Mensaje en segundo plano: ${message.messageId}');
  print('📨 Título: ${message.notification?.title}');
  print('📨 Cuerpo: ${message.notification?.body}');
  print('📨 Datos: ${message.data}');
}
