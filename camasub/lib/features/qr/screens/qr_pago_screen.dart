import 'package:flutter/material.dart';
import 'package:camasub/features/qr/screens/qr_screen.dart';

class QrPagoScreen extends StatelessWidget {
  const QrPagoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pagar con QR')),
      body: const QrScreen(),
    );
  }
}
