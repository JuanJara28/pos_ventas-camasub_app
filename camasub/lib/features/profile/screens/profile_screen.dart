import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import 'mi_perfil_screen.dart';
import 'politicas_privacidad_screen.dart';
import 'acerca_nosotros_screen.dart';
import 'configuracion_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Obtener el usuario autenticado desde el AuthProvider
    final user = Provider.of<AuthProvider>(context).user;
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: const Color(0xFF1E3A8A),
                      backgroundImage:
                          (user != null &&
                              user.avatarUrl != null &&
                              user.avatarUrl!.isNotEmpty)
                          ? NetworkImage(user.avatarUrl!)
                          : null,
                      child:
                          (user == null ||
                              user.avatarUrl == null ||
                              user.avatarUrl!.isEmpty)
                          ? const Icon(
                              Icons.account_circle,
                              size: 60,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      user?.nombres ?? 'Usuario',
                      style: const TextStyle(
                        color: Color(0xFF1E3A8A),
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildProfileOption(
                context,
                Icons.person,
                'Mi Perfil',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MiPerfilScreen(),
                    ),
                  );
                },
              ),
              _buildProfileOption(
                context,
                Icons.privacy_tip,
                'Políticas de Privacidad',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PoliticasPrivacidadScreen(),
                    ),
                  );
                },
              ),
              _buildProfileOption(
                context,
                Icons.info,
                'Acerca de Nosotros',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AcercaNosotrosScreen(),
                    ),
                  );
                },
              ),
              _buildProfileOption(
                context,
                Icons.settings,
                'Configuración',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ConfiguracionScreen(),
                    ),
                  );
                },
              ),
              _buildProfileOption(
                context,
                Icons.logout,
                'Cerrar Sesión',
                color: Colors.red,
                isLogout: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileOption(
    BuildContext context,
    IconData icon,
    String title, {
    Color? color,
    bool isLogout = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Icon(icon, color: color ?? const Color(0xFF1E3A8A)),
          title: Text(
            title,
            style: TextStyle(color: color ?? const Color(0xFF1E3A8A)),
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            color: Color(0xFF1E3A8A),
            size: 16,
          ),
          onTap: () {
            if (isLogout) {
              _showLogoutDialog(context);
            } else if (onTap != null) {
              onTap();
            }
          },
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Cerrar Sesión'),
          content: const Text('¿Estás seguro que deseas cerrar sesión?'),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
            TextButton(
              child: const Text(
                'Cerrar Sesión',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                // Cerrar sesión correctamente
                await Provider.of<AuthProvider>(
                  parentContext,
                  listen: false,
                ).signOut();
                if (parentContext.mounted) {
                  Navigator.of(
                    parentContext,
                  ).pushNamedAndRemoveUntil('/login', (route) => false);
                }
              },
            ),
          ],
        );
      },
    );
  }
}
