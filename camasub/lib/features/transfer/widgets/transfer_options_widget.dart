import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/billetera_provider.dart';

class TransferOptionsWidget extends StatelessWidget {
  const TransferOptionsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BilleteraProvider>(
      builder: (context, billeteraProvider, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Transferencias',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 16),

            // Opciones de transferencia
            Row(
              children: [
                Expanded(
                  child: _buildTransferOption(
                    context: context,
                    icon: Icons.send,
                    title: 'Enviar Dinero',
                    subtitle: 'Transferir a contactos',
                    color: const Color(0xFF1E3A8A),
                    onTap: () {
                      Navigator.pushNamed(context, '/transfer-method');
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTransferOption(
                    context: context,
                    icon: Icons.history,
                    title: 'Historial',
                    subtitle: 'Ver transferencias',
                    color: const Color(0xFF10B981),
                    onTap: () {
                      Navigator.pushNamed(context, '/transfer-history');
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Información adicional
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade700,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Transferencias instantáneas y seguras',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTransferOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
