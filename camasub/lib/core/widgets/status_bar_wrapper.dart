import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StatusBarWrapper extends StatelessWidget {
  final Widget child;
  final SystemUiOverlayStyle? statusBarStyle;

  const StatusBarWrapper({super.key, required this.child, this.statusBarStyle});

  @override
  Widget build(BuildContext context) {
    // Configurar barra de estado para esta pantalla
    WidgetsBinding.instance.addPostFrameCallback((_) {
      SystemChrome.setSystemUIOverlayStyle(
        statusBarStyle ??
            const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              statusBarBrightness: Brightness.light,
              systemNavigationBarColor: Colors.white,
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
      );
    });

    return child;
  }
}

// Wrapper específico para pantallas con fondo oscuro
class DarkStatusBarWrapper extends StatelessWidget {
  final Widget child;

  const DarkStatusBarWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return StatusBarWrapper(
      statusBarStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: child,
    );
  }
}

// Wrapper específico para pantallas con fondo claro
class LightStatusBarWrapper extends StatelessWidget {
  final Widget child;

  const LightStatusBarWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return StatusBarWrapper(
      statusBarStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: child,
    );
  }
}
