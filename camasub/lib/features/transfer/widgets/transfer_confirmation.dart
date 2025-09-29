import 'package:flutter/material.dart';
import '../../../core/models/contacto_model.dart';

class TransferConfirmation extends StatelessWidget {
  final ContactoModel contact;
  final double amount;
  final String description;

  const TransferConfirmation({
    super.key,
    required this.contact,
    required this.amount,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Resumen de Transferencia',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),

          // Destinatario
          Row(
            children: [
              const Icon(Icons.person, color: Color(0xFF6B7280), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Para: ',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              Expanded(
                child: Text(
                  '${contact.nombres} ${contact.apellidos}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Email
          Row(
            children: [
              const Icon(Icons.email, color: Color(0xFF6B7280), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  contact.email,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Monto
          Row(
            children: [
              const Icon(
                Icons.attach_money,
                color: Color(0xFF1E3A8A),
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Monto: ',
                style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
              ),
              Text(
                '\$${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
              ),
            ],
          ),

          // Descripción si existe
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.description,
                  color: Color(0xFF6B7280),
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Nota: ',
                  style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
                ),
                Expanded(
                  child: Text(
                    description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),

          // Línea divisoria
          Container(height: 1, color: const Color(0xFFE5E7EB)),

          const SizedBox(height: 16),

          // Información adicional
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                color: Color(0xFF3B82F6),
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'La transferencia se procesará inmediatamente',
                  style: TextStyle(
                    fontSize: 12,
                    color: const Color(0xFF3B82F6).withOpacity(0.8),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
