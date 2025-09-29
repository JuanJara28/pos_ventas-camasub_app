import 'package:flutter/material.dart';

class RecargarScreen extends StatelessWidget {
  const RecargarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recargar Billetera')),
      body: const Center(child: Text('Pantalla de recarga (demo)')),
    );
  }
}
