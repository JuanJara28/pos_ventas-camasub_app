import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../contacts/screens/contacts_screen.dart';
import '../../qr/screens/qr_screen.dart';
import '../../movements/screens/movements_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../widgets/saldo_card.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/providers/credit_provider.dart';
import '../../transfer/widgets/transfer_options_widget.dart';
import '../widgets/products_preview.dart';
import '../widgets/notification_badge.dart';
import '../../../core/widgets/status_bar_wrapper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Widget> _screens = [
    _HomeTab(),
    _ContactsTab(),
    _QrTab(),
    _MovementsTab(),
    _ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    return LightStatusBarWrapper(
      child: Consumer<NavigationProvider>(
        builder: (context, navigationProvider, child) {
          return Scaffold(
            backgroundColor: Colors.grey.shade50,
            body: Stack(
              children: [
                _screens[navigationProvider.selectedIndex],
                _buildFloatingNotificationButton(),
              ],
            ),
            bottomNavigationBar: BottomAppBar(
              color: Colors.white,
              shape: const CircularNotchedRectangle(),
              notchMargin: 8.0,
              child: SizedBox(
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    _buildNavItem(
                      Icons.home,
                      "Inicio",
                      0,
                      const Color(0xFF1E3A8A),
                    ),
                    _buildNavItem(
                      Icons.people,
                      "Contactos",
                      1,
                      const Color(0xFF1E3A8A),
                    ),
                    _buildQrButton(),
                    _buildNavItem(
                      Icons.receipt_long,
                      "Movimientos",
                      3,
                      const Color(0xFF1E3A8A),
                    ),
                    _buildNavItem(
                      Icons.person,
                      "Perfil",
                      4,
                      const Color(0xFF1E3A8A),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    Color selectedColor,
  ) {
    return Consumer<NavigationProvider>(
      builder: (context, navigationProvider, child) {
        final isSelected = navigationProvider.selectedIndex == index;
        return GestureDetector(
          onTap: () => navigationProvider.setSelectedIndex(index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? selectedColor : Colors.grey,
                size: 28,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? selectedColor : Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQrButton() {
    return Consumer<NavigationProvider>(
      builder: (context, navigationProvider, child) {
        return GestureDetector(
          onTap: () => navigationProvider.setSelectedIndex(2),
          child: Container(
            margin: const EdgeInsets.only(top: 0),
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF1E3A8A),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E3A8A).withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.qr_code_scanner,
              color: Colors.white,
              size: 32,
            ),
          ),
        );
      },
    );
  }

  Widget _buildFloatingNotificationButton() {
    return Positioned(
      top: 50,
      right: 16,
      child: NotificationBadge(
        onTap: () => Navigator.pushNamed(context, '/notificaciones'),
      ),
    );
  }
}

class _HomeTab extends StatefulWidget {
  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> {
  @override
  void initState() {
    super.initState();
    // Inicializar la billetera cuando se carga la pantalla de inicio
    // Usar un microtask para evitar bloquear el hilo principal
    Future.microtask(() {
      if (mounted) {
        context.read<BilleteraProvider>().inicializarBilletera();
        context.read<NotificationProvider>().cargarNotificaciones();
        context.read<NotificationProvider>().inicializarStream();
        context.read<CreditProvider>().verificarCreditoAprobado();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<NavigationProvider>(
              builder: (context, navigationProvider, child) {
                return SaldoCard(
                  onNavigateToQr: () => navigationProvider.navigateToQr(),
                );
              },
            ),
            const SizedBox(height: 24),
            const TransferOptionsWidget(),
            const SizedBox(height: 24),
            const ProductsPreview(),
          ],
        ),
      ),
    );
  }
}

class _ContactsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const ContactsScreen();
  }
}

class _QrTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const QrScreen();
  }
}

class _MovementsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const MovementsScreen();
  }
}

class _ProfileTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const ProfileScreen();
  }
}
