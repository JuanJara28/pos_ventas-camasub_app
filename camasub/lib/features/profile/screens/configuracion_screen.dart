import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../../../core/providers/billetera_provider.dart';
import '../../../core/providers/notification_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/services/notification_settings_service.dart';
import '../../../core/services/credit_service.dart';
import '../../credit/screens/aplicar_credito_screen.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  final NotificationSettingsService _settingsService =
      NotificationSettingsService();
  final CreditService _creditService = CreditService();

  bool _notificacionesPush = true;
  String _idiomaSeleccionado = 'Español';
  String _monedaSeleccionada = 'COP';
  bool _isLoading = false;
  bool _yaAplicoCredito = false;
  String _estadoCredito = '';

  @override
  void initState() {
    super.initState();
    _cargarConfiguracion();
  }

  Future<void> _cargarConfiguracion() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final settings = await _settingsService.loadAllSettings();
      setState(() {
        _notificacionesPush = settings['pushNotifications'] ?? true;
        _idiomaSeleccionado = settings['language'] ?? 'Español';
        _monedaSeleccionada = settings['currency'] ?? 'COP';
      });

      // Verificar si el usuario ya aplicó al crédito
      await _verificarEstadoCredito();
    } catch (e) {
      print('Error cargando configuración: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _verificarEstadoCredito() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.user?.id;

      if (userId != null) {
        final resultado = await _creditService.verificarSolicitudExistente(
          userId.toString(),
        );
        if (resultado['success']) {
          setState(() {
            _yaAplicoCredito = resultado['tieneSolicitud'] ?? false;
            _estadoCredito = resultado['estado'] ?? '';
          });
        }
      }
    } catch (e) {
      print('Error verificando estado de crédito: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: const Color(0xFF1E3A8A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF1E3A8A)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Configuración de cuenta
                  _buildSection('Configuración de Cuenta', [
                    _buildSettingTile(
                      icon: Icons.person,
                      title: 'Mi Perfil',
                      subtitle: 'Editar información personal',
                      onTap: () {
                        Navigator.pushNamed(context, '/mi-perfil');
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.security,
                      title: 'Seguridad',
                      subtitle: 'PIN',
                      onTap: () {
                        _showSecuritySettings();
                      },
                    ),
                    _buildCreditTile(),
                  ]),

                  const SizedBox(height: 20),

                  // Configuración de notificaciones
                  _buildSection('Notificaciones', [
                    _buildSwitchTile(
                      icon: Icons.notifications,
                      title: 'Notificaciones Push',
                      subtitle: 'Recibir notificaciones en el dispositivo',
                      value: _notificacionesPush,
                      onChanged: (value) async {
                        setState(() {
                          _notificacionesPush = value;
                        });

                        // Guardar configuración
                        await _settingsService.setPushNotificationsEnabled(
                          value,
                        );

                        // Actualizar provider de notificaciones
                        if (context.mounted) {
                          final notificationProvider = context
                              .read<NotificationProvider>();
                          await notificationProvider
                              .actualizarConfiguracionPush(value);

                          // Mostrar mensaje de confirmación
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                value
                                    ? 'Notificaciones push habilitadas'
                                    : 'Notificaciones push deshabilitadas',
                              ),
                              backgroundColor: value
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          );
                        }
                      },
                    ),
                  ]),

                  const SizedBox(height: 20),

                  // Configuración de la aplicación
                  _buildSection('Aplicación', [
                    _buildSettingTile(
                      icon: Icons.language,
                      title: 'Idioma',
                      subtitle: _idiomaSeleccionado,
                      onTap: () {
                        _showLanguageSelector();
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.attach_money,
                      title: 'Moneda',
                      subtitle: _monedaSeleccionada,
                      onTap: () {
                        _showCurrencySelector();
                      },
                    ),
                  ]),

                  const SizedBox(height: 20),

                  // Configuración de privacidad
                  _buildSection('Privacidad y Legal', [
                    _buildSettingTile(
                      icon: Icons.privacy_tip,
                      title: 'Políticas de Privacidad',
                      subtitle: 'Leer nuestras políticas de privacidad',
                      onTap: () {
                        Navigator.pushNamed(context, '/politicas-privacidad');
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.info,
                      title: 'Acerca de Nosotros',
                      subtitle: 'Información sobre la aplicación',
                      onTap: () {
                        Navigator.pushNamed(context, '/acerca-nosotros');
                      },
                    ),
                    _buildSettingTile(
                      icon: Icons.help,
                      title: 'Centro de Ayuda',
                      subtitle: 'Preguntas frecuentes y soporte',
                      onTap: () {
                        _showHelpCenter();
                      },
                    ),
                  ]),

                  // Información de la aplicación
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            'Información de la Aplicación',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow('Versión', '1.0.0'),
                          _buildInfoRow('Última actualización', '15/12/2024'),
                          _buildInfoRow('Tamaño', '25.6 MB'),
                          _buildInfoRow('Desarrollador', 'Escuela Naval ARC'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E3A8A),
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF1E3A8A)),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildCreditTile() {
    String subtitle;
    IconData icon = Icons.credit_card;
    Color iconColor = const Color(0xFF1E3A8A);
    VoidCallback? onTap;

    if (_yaAplicoCredito) {
      if (_estadoCredito == 'pendiente') {
        subtitle = 'Solicitud pendiente de revisión';
        icon = Icons.pending;
        iconColor = Colors.orange;
      } else if (_estadoCredito == 'aprobado') {
        subtitle = 'Crédito aprobado';
        icon = Icons.check_circle;
        iconColor = Colors.green;
      } else {
        subtitle = 'Ya aplicaste al crédito';
        icon = Icons.info;
        iconColor = Colors.grey;
      }
      onTap = () => _showCreditStatusDialog();
    } else {
      subtitle = 'Solicitar crédito para compras';
      onTap = () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AplicarCreditoScreen()),
        );
      };
    }

    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: const Text('Aplicar a Crédito'),
      subtitle: Text(subtitle),
      trailing: _yaAplicoCredito
          ? const Icon(Icons.info_outline, size: 16, color: Colors.grey)
          : const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
      enabled: !_yaAplicoCredito || _estadoCredito.isNotEmpty,
    );
  }

  void _showCreditStatusDialog() {
    String title;
    String content;
    Color iconColor;

    if (_estadoCredito == 'pendiente') {
      title = 'Solicitud Pendiente';
      content =
          'Tu solicitud de crédito está siendo revisada por nuestro equipo. '
          'Te notificaremos cuando tengamos una respuesta.';
      iconColor = Colors.orange;
    } else if (_estadoCredito == 'aprobado') {
      title = 'Crédito Aprobado';
      content =
          '¡Felicidades! Tu solicitud de crédito ha sido aprobada. '
          'Ya puedes realizar compras a crédito en el sistema POS.';
      iconColor = Colors.green;
    } else {
      title = 'Estado del Crédito';
      content = 'Ya tienes una solicitud de crédito en proceso.';
      iconColor = Colors.blue;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.info_outline, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 18)),
              ),
            ],
          ),
          content: Text(content),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Entendido'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF1E3A8A)),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF1E3A8A),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _showSecuritySettings() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _PinChangeDialog(),
    );
  }

  void _showLanguageSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Idioma'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Español'),
              value: 'Español',
              groupValue: _idiomaSeleccionado,
              onChanged: (value) {
                setState(() {
                  _idiomaSeleccionado = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('English'),
              value: 'English',
              groupValue: _idiomaSeleccionado,
              onChanged: (value) {
                setState(() {
                  _idiomaSeleccionado = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrencySelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar Moneda'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('Peso Colombiano (COP)'),
              value: 'COP',
              groupValue: _monedaSeleccionada,
              onChanged: (value) {
                setState(() {
                  _monedaSeleccionada = value!;
                });
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('Dólar Americano (USD)'),
              value: 'USD',
              groupValue: _monedaSeleccionada,
              onChanged: (value) {
                setState(() {
                  _monedaSeleccionada = value!;
                });
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showHelpCenter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Centro de Ayuda'),
        content: const Text(
          'Aquí encontrarás preguntas frecuentes, tutoriales y opciones de contacto para soporte técnico.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}

class _PinChangeDialog extends StatefulWidget {
  const _PinChangeDialog();

  @override
  State<_PinChangeDialog> createState() => _PinChangeDialogState();
}

class _PinChangeDialogState extends State<_PinChangeDialog> {
  final TextEditingController _pinActualController = TextEditingController();
  final TextEditingController _nuevoPinController = TextEditingController();
  final TextEditingController _confirmarPinController = TextEditingController();
  final FocusNode _pinActualFocus = FocusNode();
  final FocusNode _nuevoPinFocus = FocusNode();
  final FocusNode _confirmarPinFocus = FocusNode();

  bool _pinActualValido = false;
  bool _nuevoPinValido = false;
  bool _confirmacionValida = false;
  bool _mostroErrorPinActual = false;
  bool _mostroErrorNuevo = false;
  bool _mostroErrorConfirmacion = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _pinActualController.addListener(_validarPinActual);
    _nuevoPinController.addListener(_validarNuevoPin);
    _confirmarPinController.addListener(_validarConfirmacion);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pinActualFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _pinActualController.dispose();
    _nuevoPinController.dispose();
    _confirmarPinController.dispose();
    _pinActualFocus.dispose();
    _nuevoPinFocus.dispose();
    _confirmarPinFocus.dispose();
    super.dispose();
  }

  void _validarPinActual() {
    final value = _pinActualController.text;
    setState(() {
      _pinActualValido =
          value.length == 4 && RegExp(r'^\d{4}$').hasMatch(value);
      _mostroErrorPinActual = false;
    });
  }

  void _validarNuevoPin() {
    final value = _nuevoPinController.text;
    setState(() {
      _nuevoPinValido = value.length == 4 && RegExp(r'^\d{4}$').hasMatch(value);
      _mostroErrorNuevo = false;
    });
  }

  void _validarConfirmacion() {
    final value = _confirmarPinController.text;
    setState(() {
      _confirmacionValida =
          value.length == 4 &&
          RegExp(r'^\d{4}$').hasMatch(value) &&
          value == _nuevoPinController.text;
      _mostroErrorConfirmacion = false;
    });
  }

  Future<void> _guardar() async {
    if (!(_pinActualValido && _nuevoPinValido && _confirmacionValida)) {
      setState(() {
        _mostroErrorPinActual = !_pinActualValido;
        _mostroErrorNuevo = !_nuevoPinValido;
        _mostroErrorConfirmacion = !_confirmacionValida;
      });
      return;
    }

    if (_pinActualController.text == _nuevoPinController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El nuevo PIN no puede ser igual al actual'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final provider = context.read<BilleteraProvider>();
      final ok = await provider.cambiarPin(
        pinActual: _pinActualController.text,
        nuevoPin: _nuevoPinController.text,
      );
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PIN actualizado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      } else {
        final msg = provider.errorMessage ?? 'No fue posible actualizar el PIN';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Cambiar PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _pinActualController,
            focusNode: _pinActualFocus,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'PIN actual',
              counterText: '',
              errorText: _mostroErrorPinActual
                  ? 'Ingrese un PIN de 4 dígitos'
                  : null,
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _nuevoPinFocus.requestFocus(),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nuevoPinController,
            focusNode: _nuevoPinFocus,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Nuevo PIN',
              counterText: '',
              errorText: _mostroErrorNuevo
                  ? 'Ingrese un PIN de 4 dígitos'
                  : null,
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _confirmarPinFocus.requestFocus(),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _confirmarPinController,
            focusNode: _confirmarPinFocus,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Confirmar nuevo PIN',
              counterText: '',
              errorText: _mostroErrorConfirmacion
                  ? 'Los PIN no coinciden'
                  : null,
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onSubmitted: (_) => _guardar(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _guardar,
          child: _isSubmitting
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Guardar'),
        ),
      ],
    );
  }
}
