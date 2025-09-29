import 'package:flutter/material.dart';

class PoliticasPrivacidadScreen extends StatelessWidget {
  const PoliticasPrivacidadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Políticas de Privacidad'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Políticas de Privacidad',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Última actualización: ${_getCurrentDate()}',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            _buildSection('1. Información que Recopilamos', [
              'Información personal que nos proporcionas directamente (nombre, apellidos, correo electrónico, número de teléfono, documento de identidad).',
              'Información de tu dispositivo móvil y uso de la aplicación.',
              'Información financiera relacionada con tu billetera digital y transacciones.',
              'Datos biométricos para verificación facial (opcional).',
              'Información de ubicación (si permites el acceso).',
            ]),

            _buildSection('2. Cómo Utilizamos tu Información', [
              'Proporcionar y mejorar nuestros servicios de billetera digital.',
              'Procesar transacciones y pagos de manera segura.',
              'Verificar tu identidad y prevenir fraudes.',
              'Comunicarnos contigo sobre tu cuenta y nuestros servicios.',
              'Cumplir con obligaciones legales y regulatorias.',
              'Mejorar la experiencia del usuario y desarrollar nuevas funcionalidades.',
            ]),

            _buildSection('3. Compartir Información', [
              'No vendemos, alquilamos ni compartimos tu información personal con terceros para fines comerciales.',
              'Podemos compartir información con proveedores de servicios que nos ayudan a operar la aplicación.',
              'Podemos divulgar información si es requerido por ley o para proteger nuestros derechos.',
              'En caso de fusión o adquisición, tu información puede ser transferida a la nueva entidad.',
            ]),

            _buildSection('4. Seguridad de Datos', [
              'Utilizamos medidas de seguridad técnicas y organizativas para proteger tu información.',
              'Tus datos se almacenan en servidores seguros con cifrado de extremo a extremo.',
              'Implementamos autenticación de dos factores y verificación biométrica.',
              'Realizamos auditorías de seguridad regulares.',
              'En caso de violación de datos, te notificaremos según lo requiera la ley.',
            ]),

            _buildSection('5. Tus Derechos', [
              'Acceder a la información personal que tenemos sobre ti.',
              'Corregir información inexacta o incompleta.',
              'Solicitar la eliminación de tu información personal.',
              'Oponerte al procesamiento de tu información para ciertos fines.',
              'Retirar tu consentimiento en cualquier momento.',
              'Solicitar una copia de tus datos en formato portable.',
            ]),

            _buildSection('6. Retención de Datos', [
              'Conservamos tu información personal solo durante el tiempo necesario para cumplir con los propósitos descritos en esta política.',
              'Los datos financieros se conservan según los requisitos legales aplicables.',
              'Puedes solicitar la eliminación de tu cuenta y datos en cualquier momento.',
              'Algunos datos pueden conservarse por períodos más largos para cumplir con obligaciones legales.',
            ]),

            _buildSection('7. Cookies y Tecnologías Similares', [
              'Utilizamos cookies y tecnologías similares para mejorar tu experiencia.',
              'Puedes controlar las cookies a través de la configuración de tu dispositivo.',
              'Algunas funcionalidades pueden no estar disponibles si desactivas las cookies.',
            ]),

            _buildSection('8. Menores de Edad', [
              'Nuestros servicios no están dirigidos a menores de 18 años.',
              'No recopilamos conscientemente información de menores de edad.',
              'Si descubrimos que hemos recopilado información de un menor, la eliminaremos inmediatamente.',
            ]),

            _buildSection('9. Cambios en esta Política', [
              'Podemos actualizar esta política de privacidad ocasionalmente.',
              'Te notificaremos sobre cambios significativos a través de la aplicación o por correo electrónico.',
              'El uso continuado de nuestros servicios después de los cambios constituye tu aceptación de la nueva política.',
            ]),

            _buildSection('10. Contacto', [
              'Si tienes preguntas sobre esta política de privacidad, puedes contactarnos:',
              'Correo electrónico: camaradesuboficialesensb@gmail.com',
              'Teléfono: +57 (320) 9939817',
              'Dirección: Escuela Naval de Suboficiales ARC, Barranquilla, Colombia',
            ]),

            const SizedBox(height: 30),

            Card(
              color: const Color(0xFF1E3A8A).withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(
                      Icons.security,
                      size: 48,
                      color: Color(0xFF1E3A8A),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Tu Privacidad es Importante',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E3A8A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Nos comprometemos a proteger tu información personal y mantener la confidencialidad de tus datos financieros.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E3A8A),
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Entendido'),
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

  Widget _buildSection(String title, List<String> content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 12),
            ...content.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontSize: 16)),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(fontSize: 14, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCurrentDate() {
    final now = DateTime.now();
    return '${now.day}/${now.month}/${now.year}';
  }
}
