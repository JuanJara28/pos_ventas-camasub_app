import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'core/config/supabase_config.dart';
import 'core/services/push_notification_service.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/billetera_provider.dart';
import 'core/providers/contacts_provider.dart';
import 'core/providers/product_provider.dart';
import 'core/providers/navigation_provider.dart';
import 'core/providers/notification_provider.dart';
import 'core/providers/credit_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/face_verification_screen.dart';
import 'features/home/screens/home_screen.dart';
import 'features/auth/screens/pin_gate_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/recargar/screens/recargar_screen.dart';
import 'features/transfer/screens/transfer_method_screen.dart';
import 'features/transfer/screens/transfer_history_screen.dart';
import 'features/qr/screens/qr_pago_screen.dart';
import 'features/profile/screens/mi_perfil_screen.dart';
import 'features/profile/screens/politicas_privacidad_screen.dart';
import 'features/profile/screens/acerca_nosotros_screen.dart';
import 'features/profile/screens/configuracion_screen.dart';
import 'features/products/screens/products_explore_screen.dart';
import 'features/notifications/screens/notifications_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configurar orientación vertical únicamente
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configurar barra de estado globalmente
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Inicializar Firebase
  await Firebase.initializeApp();

  // Configurar handler para mensajes en segundo plano
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Inicializar Supabase
  await SupabaseConfig.initialize();

  // Inicializar servicio de notificaciones push
  await PushNotificationService.initialize();

  runApp(const CamaSubApp());
}

class CamaSubApp extends StatelessWidget {
  const CamaSubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BilleteraProvider()),
        ChangeNotifierProvider(create: (_) => ContactsProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => CreditProvider()),
      ],
      child: MaterialApp(
        title: 'CamaSub Wallet',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          primaryColor: const Color(0xFF1E3A8A),
          scaffoldBackgroundColor: Colors.grey.shade50,
          fontFamily: 'Roboto',
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1E3A8A),
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          cardTheme: CardThemeData(
            elevation: 4,
            shadowColor: Colors.grey.withOpacity(0.2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E3A8A), width: 2),
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
          ),
        ),
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/face-verification': (context) => const FaceVerificationScreen(),
          // Wrapper que decide a dónde ir (incluye PinGateScreen para usuarios existentes)
          '/home': (context) => const AuthWrapper(),
          // Home real de la app una vez superados los gates
          '/app-home': (context) => const HomeScreen(),
          '/recargar': (context) => const RecargarScreen(),
          '/qr-pago': (context) => QrPagoScreen(),
          '/transfer-method': (context) => const TransferMethodScreen(),
          '/transfer-history': (context) => const TransferHistoryScreen(),
          '/mi-perfil': (context) => const MiPerfilScreen(),
          '/politicas-privacidad': (context) =>
              const PoliticasPrivacidadScreen(),
          '/acerca-nosotros': (context) => const AcercaNosotrosScreen(),
          '/configuracion': (context) => const ConfiguracionScreen(),
          '/productos-explore': (context) => const ProductsExploreScreen(),
          '/notificaciones': (context) => const NotificationsScreen(),
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isCheckingUser = true;
  bool _userExistsInDB = false;

  @override
  void initState() {
    super.initState();
    _checkUserExists();
  }

  Future<void> _checkUserExists() async {
    final authProvider = context.read<AuthProvider>();
    if (authProvider.isAuthenticated) {
      try {
        final user = authProvider.user;
        if (user != null && user.id > 0) {
          // Usuario existe en la base de datos
          setState(() {
            _userExistsInDB = true;
            _isCheckingUser = false;
          });
        } else {
          // Usuario no existe en la base de datos
          setState(() {
            _userExistsInDB = false;
            _isCheckingUser = false;
          });
        }
      } catch (e) {
        setState(() {
          _userExistsInDB = false;
          _isCheckingUser = false;
        });
      }
    } else {
      setState(() {
        _isCheckingUser = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Mostrar splash screen mientras se verifica la autenticación
        if (authProvider.isLoading || _isCheckingUser) {
          return const SplashScreen();
        }

        // Si no está autenticado, mostrar login
        if (!authProvider.isAuthenticated) {
          return const LoginScreen();
        }

        // Si está autenticado pero NO existe en la base de datos, ir a verificación facial
        if (!_userExistsInDB) {
          return const FaceVerificationScreen();
        }

        // Si está autenticado pero requiere verificación facial
        if (authProvider.requiresFaceVerification) {
          return const FaceVerificationScreen();
        }

        // Si está completamente autenticado y verificado
        // Usuario existente: requerir PIN antes de entrar al Home
        return const PinGateScreen();
      },
    );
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
