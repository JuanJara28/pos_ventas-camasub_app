# 📱 CamaSub Wallet - Billetera Digital

## Aplicación Móvil para la Cámara de Suboficiales

Aplicación móvil estilo **Nequi** desarrollada en Flutter que permite a los usuarios gestionar su billetera digital, realizar pagos con QR, transferir dinero y consultar su historial de transacciones.

![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue)
![Supabase](https://img.shields.io/badge/Supabase-2.3.4-green)
![Provider](https://img.shields.io/badge/Provider-6.1.1-orange)

---

## 🎯 **Características Principales**

### 💰 **Gestión de Billetera**
- **Visualización de saldo** en tiempo real
- **Recarga de dinero** mediante múltiples métodos
- **Historial completo** de transacciones
- **Notificaciones** de movimientos

### 📱 **Pagos con QR**
- **Generación de QR** para pagos en el POS
- **Escaneo de códigos QR** para compras rápidas
- **Validación en tiempo real** del saldo
- **Confirmación instantánea** de transacciones

### 👥 **Transferencias P2P**
- **Envío de dinero** entre usuarios registrados
- **Búsqueda de contactos** por email
- **Transferencias instantáneas**
- **Notificaciones** de envío y recepción

### 🔐 **Seguridad**
- **Autenticación con Supabase Auth**
- **Biometría** (huella/facial) *(próximamente)*
- **Encriptación** de datos sensibles
- **Sesiones seguras** con JWT

---

## 🏗️ **Arquitectura**

### **Estado Global**
- **Provider** para gestión de estado
- **AuthProvider** - Manejo de autenticación
- **BilleteraProvider** - Gestión de billetera y transacciones

### **Servicios**
- **AuthService** - Operaciones de autenticación
- **BilleteraService** - CRUD de billetera y transacciones
- **SupabaseConfig** - Configuración de conexión

### **Estructura de Carpetas**
```
lib/
├── core/
│   ├── config/          # Configuraciones
│   ├── models/          # Modelos de datos
│   ├── providers/       # Gestión de estado
│   └── services/        # Servicios de negocio
├── features/
│   ├── auth/           # Autenticación
│   │   ├── screens/
│   │   └── widgets/
│   └── home/           # Pantalla principal
│       ├── screens/
│       └── widgets/
└── main.dart
```

---

## ⚙️ **Configuración e Instalación**

### **1. Requisitos Previos**

```bash
# Flutter SDK 3.9.2+
flutter --version

# Editor de código (VS Code/Android Studio)
# Android Studio / Xcode para desarrollo móvil
```

### **2. Clonar y Configurar**

```bash
# Navegar al directorio del proyecto Flutter
cd camasub

# Instalar dependencias
flutter pub get

# Verificar configuración
flutter doctor
```

### **3. Configuración de Supabase**

Editar `lib/core/config/supabase_config.dart`:

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'https://tu-proyecto.supabase.co';
  static const String supabaseAnonKey = 'tu_clave_anonima_de_supabase';
  
  // ... resto del código
}
```

### **4. Configuración de Base de Datos**

La aplicación utiliza las siguientes tablas (ya existentes en tu POS):

```sql
-- Tabla principal de billeteras
billeteras (
  id, id_usuario_app, saldo, estado, fecha_creacion
)

-- Tabla de transacciones
transacciones_billetera (
  id, id_billetera, tipo, monto, descripcion, id_venta, fecha
)

-- Tabla de pagos QR
qr_pagos (
  id, codigo_qr, id_billetera, monto, estado, fecha_expiracion, fecha_creacion
)

-- Tabla de usuarios de la app (nueva)
usuarios_app (
  id, id_auth, email, nombres, telefono, nro_doc, fecha_creacion
)
```

**Crear tabla de usuarios app:**
```sql
CREATE TABLE usuarios_app (
  id BIGSERIAL PRIMARY KEY,
  id_auth TEXT UNIQUE REFERENCES auth.users(id),
  email TEXT NOT NULL,
  nombres TEXT,
  telefono TEXT,
  nro_doc TEXT,
  fecha_creacion TIMESTAMP DEFAULT NOW()
);

-- RLS Policy
ALTER TABLE usuarios_app ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Usuarios pueden ver su propio perfil" ON usuarios_app
  FOR SELECT USING (auth.uid() = id_auth);

CREATE POLICY "Usuarios pueden actualizar su propio perfil" ON usuarios_app
  FOR UPDATE USING (auth.uid() = id_auth);
```

### **5. Ejecutar la Aplicación**

```bash
# Ejecutar en modo debug
flutter run

# Compilar para producción (Android)
flutter build apk --release

# Compilar para producción (iOS)
flutter build ios --release
```

---

## 📱 **Pantallas Implementadas**

### **🔐 Login/Registro**
- **Diseño moderno** con gradiente azul naval
- **Tabs dinámicos** para alternar entre login y registro
- **Validación en tiempo real** de formularios
- **Manejo de errores** con mensajes amigables

### **🏠 Pantalla Principal**
- **Tarjeta de saldo** con diseño tipo Nequi
- **Acciones rápidas** (Recargar, Pagar, Enviar)
- **Lista de transacciones** recientes
- **Header personalizado** con información del usuario

### **📊 Componentes Reutilizables**
- **SaldoCard** - Visualización del saldo con acciones
- **QuickActions** - Botones de acciones principales
- **RecentTransactions** - Lista de movimientos recientes
- **AuthForm** - Formulario de autenticación

---

## 🎨 **Diseño y UI**

### **Paleta de Colores**
```dart
// Azul Naval Oficial (Armada)
Color(0xFF1E3A8A) // Primary
Color(0xFF3B82F6) // Secondary

// Estados
Color(0xFF10B981) // Success (Verde)
Color(0xFFEF4444) // Error (Rojo)
Color(0xFFF59E0B) // Warning (Amarillo)
```

### **Tipografía**
- **Fuente:** Roboto
- **Títulos:** Bold, 20-32px
- **Texto normal:** Regular, 14-16px
- **Subtítulos:** Medium, 12-14px

---

## 🔌 **Integración con POS**

### **Flujo de Pago con QR**

1. **App Móvil:**
   - Usuario genera QR para pago
   - QR contiene: `código_único`, `monto`, `id_billetera`
   - QR válido por 15 minutos

2. **Sistema POS:**
   - Escáner lee el QR
   - Valida el código en tiempo real
   - Procesa el pago si es válido
   - Actualiza saldo de la billetera

3. **Sincronización:**
   - Notificación push al móvil *(próximamente)*
   - Actualización automática del saldo
   - Registro en historial de transacciones

### **Endpoints de Integración**

```dart
// Generar QR para pago
billeteraService.generarQrPago(monto: 50000.0)

// Procesar pago desde POS
billeteraService.procesarPagoQr(
  codigoQr: "uuid-del-qr",
  idVenta: 123
)

// Stream de saldo en tiempo real
billeteraService.saldoStream()
```

---

## 🚀 **Próximas Funcionalidades**

### **📱 Pantallas Pendientes**
- [ ] **RecargarScreen** - Métodos de recarga
- [ ] **QrPagoScreen** - Generador de QR
- [ ] **EscanearQrScreen** - Escáner de códigos
- [ ] **TransferirScreen** - Envío de dinero
- [ ] **HistorialScreen** - Historial completo
- [ ] **ProfileScreen** - Perfil del usuario
- [ ] **ContactosScreen** - Lista de contactos

### **🔧 Mejoras Técnicas**
- [ ] **Biometría** para autenticación
- [ ] **Notificaciones push** con Firebase
- [ ] **Modo offline** con sincronización
- [ ] **Animaciones** y micro-interacciones
- [ ] **Tests unitarios** y de integración

### **📊 Analytics**
- [ ] **Tracking de eventos** con Firebase Analytics
- [ ] **Reportes de uso** y comportamiento
- [ ] **Métricas de conversión**

---

## 🧪 **Testing**

```bash
# Ejecutar tests unitarios
flutter test

# Tests de integración
flutter test integration_test/

# Análisis de código
flutter analyze
```

---

## 📦 **Build y Distribución**

### **Android**
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle (Google Play)
flutter build appbundle --release
```

### **iOS**
```bash
# Debug
flutter build ios --debug

# Release
flutter build ios --release
```

---

## 🤝 **Contribución**

### **Workflow de Desarrollo**
1. **Feature Branch:** `git checkout -b feature/nueva-funcionalidad`
2. **Commit:** `git commit -m "feat: agregar pantalla de recarga"`
3. **Pull Request** con descripción detallada
4. **Code Review** y testing
5. **Merge** a develop/main

### **Convenciones**
- **Commits:** Conventional Commits
- **Código:** Dart/Flutter conventions
- **UI:** Material Design 3
- **Estados:** Provider pattern

---

## 📞 **Soporte**

### **Contacto Técnico**
- **Email:** soporte.tecnico@armada.mil.co
- **Teléfono:** +57 (5) XXX-XXXX

### **Documentación**
- [Flutter Docs](https://docs.flutter.dev/)
- [Supabase Docs](https://supabase.com/docs)
- [Provider Package](https://pub.dev/packages/provider)

---

## 📄 **Licencia**

Este proyecto está bajo la licencia **MIT** para la Armada Nacional de Colombia.

**© 2025 Cámara de Suboficiales - Escuela Naval ARC Barranquilla**

---

## 🏛️ **Información Institucional**

**Desarrollado para:**
- **Cámara de Suboficiales**
- **Escuela Naval de Suboficiales ARC Barranquilla**
- **Armada Nacional de Colombia**

**Valores:**
- Servicio • Honor • Tradición