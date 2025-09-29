import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettingsService {
  static const String _keyPushNotifications = 'push_notifications_enabled';
  static const String _keyEmailNotifications = 'email_notifications_enabled';
  static const String _keyBiometricVerification =
      'biometric_verification_enabled';
  static const String _keyDarkMode = 'dark_mode_enabled';
  static const String _keyLanguage = 'selected_language';
  static const String _keyCurrency = 'selected_currency';

  // Obtener preferencias de notificaciones push
  Future<bool> getPushNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPushNotifications) ??
        true; // Por defecto habilitado
  }

  // Guardar preferencias de notificaciones push
  Future<void> setPushNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPushNotifications, enabled);
  }

  // Obtener preferencias de notificaciones por email
  Future<bool> getEmailNotificationsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyEmailNotifications) ??
        true; // Por defecto habilitado
  }

  // Guardar preferencias de notificaciones por email
  Future<void> setEmailNotificationsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyEmailNotifications, enabled);
  }

  // Obtener preferencias de verificación biométrica
  Future<bool> getBiometricVerificationEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyBiometricVerification) ??
        true; // Por defecto habilitado
  }

  // Guardar preferencias de verificación biométrica
  Future<void> setBiometricVerificationEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyBiometricVerification, enabled);
  }

  // Obtener preferencias de modo oscuro
  Future<bool> getDarkModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyDarkMode) ?? false; // Por defecto deshabilitado
  }

  // Guardar preferencias de modo oscuro
  Future<void> setDarkModeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDarkMode, enabled);
  }

  // Obtener idioma seleccionado
  Future<String> getSelectedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? 'Español';
  }

  // Guardar idioma seleccionado
  Future<void> setSelectedLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, language);
  }

  // Obtener moneda seleccionada
  Future<String> getSelectedCurrency() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyCurrency) ?? 'COP';
  }

  // Guardar moneda seleccionada
  Future<void> setSelectedCurrency(String currency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrency, currency);
  }

  // Cargar todas las configuraciones
  Future<Map<String, dynamic>> loadAllSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'pushNotifications': prefs.getBool(_keyPushNotifications) ?? true,
      'emailNotifications': prefs.getBool(_keyEmailNotifications) ?? true,
      'biometricVerification': prefs.getBool(_keyBiometricVerification) ?? true,
      'darkMode': prefs.getBool(_keyDarkMode) ?? false,
      'language': prefs.getString(_keyLanguage) ?? 'Español',
      'currency': prefs.getString(_keyCurrency) ?? 'COP',
    };
  }

  // Guardar todas las configuraciones
  Future<void> saveAllSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      _keyPushNotifications,
      settings['pushNotifications'] ?? true,
    );
    await prefs.setBool(
      _keyEmailNotifications,
      settings['emailNotifications'] ?? true,
    );
    await prefs.setBool(
      _keyBiometricVerification,
      settings['biometricVerification'] ?? true,
    );
    await prefs.setBool(_keyDarkMode, settings['darkMode'] ?? false);
    await prefs.setString(_keyLanguage, settings['language'] ?? 'Español');
    await prefs.setString(_keyCurrency, settings['currency'] ?? 'COP');
  }
}
