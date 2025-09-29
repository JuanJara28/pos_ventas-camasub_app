import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AcercaNosotrosScreen extends StatelessWidget {
  const AcercaNosotrosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Acerca de Nosotros'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Logo y título principal
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E3A8A),
                        borderRadius: BorderRadius.circular(60),
                      ),
                      child: const Icon(
                        Icons.account_balance,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'CamaSub Wallet',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tu billetera digital segura',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Versión 1.0.0',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Información de la institución
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Escuela Naval de Suboficiales ARC',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Institución educativa militar de la Armada Nacional de Colombia, dedicada a la formación integral de suboficiales navales.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(Icons.location_on, 'Barranquilla, Colombia'),
                    _buildInfoRow(
                      Icons.web,
                      'https://www.escuelanavalsuboficiales.edu.co/',
                    ),
                    _buildInfoRow(Icons.phone, '+57 (320) 9939817'),
                    _buildInfoRow(
                      Icons.email,
                      'camaradesuboficialesensb@gmail.com',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Misión y visión
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nuestra Misión',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Formar suboficiales navales con excelencia académica, valores éticos y morales, preparados para servir a la patria con honor, lealtad y compromiso.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Nuestra Visión',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ser reconocida como la mejor escuela de formación de suboficiales navales de Latinoamérica, líder en innovación educativa y desarrollo tecnológico.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Sobre la aplicación
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sobre CamaSub Wallet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'CamaSub Wallet es una aplicación móvil desarrollada en Flutter para la Cámara de Suboficiales de la Escuela Naval de Suboficiales ARC Barranquilla.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Esta aplicación permite a los usuarios gestionar su billetera digital de manera segura, realizar transferencias P2P, pagos con QR integrados al sistema POS, y mantener un control completo de sus finanzas personales.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Desarrollada como complemento del Sistema POS principal, CamaSub Wallet facilita las transacciones digitales entre los miembros de la comunidad naval, proporcionando una experiencia de pago moderna y segura.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Características principales
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Características Principales',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildFeatureItem(
                      Icons.security,
                      'Seguridad Avanzada',
                      'Cifrado de extremo a extremo y verificación biométrica',
                    ),
                    _buildFeatureItem(
                      Icons.qr_code,
                      'Pagos con QR',
                      'Realiza y recibe pagos de manera rápida y segura',
                    ),
                    _buildFeatureItem(
                      Icons.swap_horiz,
                      'Transferencias',
                      'Envía dinero a contactos y otros usuarios',
                    ),
                    _buildFeatureItem(
                      Icons.history,
                      'Historial Completo',
                      'Consulta todas tus transacciones y movimientos',
                    ),
                    _buildFeatureItem(
                      Icons.account_balance_wallet,
                      'Gestión de Saldo',
                      'Control total de tu dinero digital',
                    ),
                    _buildFeatureItem(
                      Icons.face,
                      'Verificación Facial',
                      'Autenticación segura con reconocimiento facial',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Equipo de desarrollo
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Equipo de Desarrollo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Este proyecto fue desarrollado para la Cámara de Suboficiales de la Escuela Naval de Suboficiales ARC Barranquilla como parte de un sistema integral de gestión comercial que incluye el POS web y la billetera móvil.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Tecnologías utilizadas:',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildTechItem(
                      'Flutter 3.9.2',
                      'Framework de desarrollo móvil multiplataforma',
                    ),
                    _buildTechItem(
                      'Supabase 2.3.4',
                      'Backend como servicio y autenticación',
                    ),
                    _buildTechItem(
                      'PostgreSQL',
                      'Base de datos relacional con RLS',
                    ),
                    _buildTechItem(
                      'Provider 6.1.1',
                      'Gestión de estado de la aplicación',
                    ),
                    _buildTechItem(
                      'Google Sign-In',
                      'Autenticación con Google',
                    ),
                    _buildTechItem(
                      'QR Code Scanner',
                      'Escaneo de códigos QR para pagos',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Información legal
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Información Legal',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '© 2025 Armada Nacional de Colombia - Cámara de Suboficiales. Todos los derechos reservados.',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Esta aplicación es parte del sistema integral de gestión comercial desarrollado para la Cámara de Suboficiales de la Escuela Naval ARC Barranquilla.',
                      style: TextStyle(fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                const ClipboardData(
                                  text: 'camaradesuboficialesensb@gmail.com',
                                ),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Correo copiado al portapapeles',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy),
                            label: const Text('Copiar Email'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1E3A8A),
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                            },
                            icon: const Icon(Icons.close),
                            label: const Text('Cerrar'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.grey,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF1E3A8A), size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF1E3A8A), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechItem(String name, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Color(0xFF1E3A8A),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  description,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
