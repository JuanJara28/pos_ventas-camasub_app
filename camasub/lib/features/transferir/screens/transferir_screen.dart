import 'package:flutter/material.dart';

class TransferirScreen extends StatelessWidget {
  const TransferirScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transferir')),
      body: const Center(child: Text('Pantalla de transferencias (demo)')),
    );
  }
}
