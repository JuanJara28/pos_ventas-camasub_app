import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/providers/auth_provider.dart';

class QrScreen extends StatelessWidget {
  const QrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<AuthProvider>(context).user;
    final qrData = user != null ? user.idAuthSupabase : '';
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Mi Código QR')),
      body: Stack(
        children: [
          // Fondo decorativo
          Positioned(
            top: -70,
            right: -70,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Contenido principal
          Center(
            child: user == null
                ? const Text(
                    'No autenticado',
                    style: TextStyle(color: Colors.black, fontSize: 24),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      QrImageView(
                        data: qrData,
                        version: QrVersions.auto,
                        size: 240.0,
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        gapless: false,
                        errorStateBuilder: (cxt, err) => const Center(
                          child: Text(
                            'Error generando QR',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(user.email, style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(
                        'Escanea este código para pagar o recibir dinero',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
