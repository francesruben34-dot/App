# Guía de Implementación y Defensa del Proyecto

## Para el Desarrollador / Estudiante

Esta guía te ayudará a entender, implementar y defender tu proyecto de titulación.

---

## 1. CONFIGURACIÓN INICIAL

### Paso 1: Instalar Flutter
1. Descargar Flutter SDK desde: https://flutter.dev/docs/get-started/install/windows
2. Extraer el archivo ZIP en `C:\src\flutter`
3. Agregar `C:\src\flutter\bin` a las variables de entorno PATH
4. Abrir terminal y ejecutar:
   ```bash
   flutter doctor
   ```
5. Seguir las recomendaciones de `flutter doctor`

### Paso 2: Configurar VS Code
1. Instalar VS Code desde: https://code.visualstudio.com/
2. Abrir VS Code
3. Ir a Extensions (Ctrl+Shift+X)
4. Buscar e instalar:
   - Flutter
   - Dart
5. Reiniciar VS Code

### Paso 3: Configurar Emulador o Dispositivo
**Opción A: Emulador Android**
1. Instalar Android Studio
2. Abrir AVD Manager
3. Crear un dispositivo virtual (ej: Pixel 5)

**Opción B: Dispositivo Físico**
1. Activar modo desarrollador en el teléfono
2. Habilitar depuración USB
3. Conectar el teléfono a la PC

### Paso 4: Configurar el Backend
1. Editar el archivo `lib/utils/constants.dart`
2. Cambiar la URL del API:
   ```dart
   static const String baseUrl = 'http://TU_IP:TU_PUERTO/api';
   ```
3. Ejemplo: `'http://192.168.1.100/api'` (si tu backend está en XAMPP local)

---

## 2. INSTALACIÓN Y EJECUCIÓN

### Instalar Dependencias
```bash
# En la carpeta del proyecto
cd c:\xampp\htdocs\App
flutter pub get
```

### Ejecutar la Aplicación
```bash
flutter run
```

### Compilar APK para Android
```bash
# APK de prueba
flutter build apk

# APK de producción
flutter build apk --release
```

El APK estará en: `build/app/outputs/flutter-apk/app-release.apk`

---

## 3. ESTRUCTURA DEL PROYECTO EXPLICADA

### 📁 lib/models/
Contiene los modelos de datos que representan las entidades del sistema.

**user.dart**: Modelo del usuario con sus datos (id, nombre, departamento, etc.)
**ticket.dart**: Modelo del ticket con toda su información

### 📁 lib/screens/
Contiene todas las pantallas (vistas) de la aplicación.

**login_screen.dart**: Pantalla de inicio de sesión
**home_screen.dart**: Pantalla principal con el menú
**create_ticket_screen.dart**: Formulario para crear tickets
**my_tickets_screen.dart**: Lista de tickets del usuario

### 📁 lib/services/
Contiene la lógica de comunicación con el backend.

**api_service.dart**: Maneja todas las peticiones HTTP al API REST en PHP

### 📁 lib/utils/
Contiene constantes y utilidades.

**constants.dart**: URLs del API, tipos de problema, prioridades, etc.

### 📄 lib/main.dart
Punto de entrada de la aplicación. Configura el tema y la navegación inicial.

---

## 4. FLUJO DE LA APLICACIÓN

```
1. INICIO (main.dart)
   └─> SplashScreen
       ├─> ¿Tiene sesión? → SÍ → HomeScreen
       └─> ¿Tiene sesión? → NO → LoginScreen

2. LOGIN (login_screen.dart)
   └─> Usuario ingresa credenciales
       └─> ApiService.login() → Envía POST a /login.php
           ├─> Éxito → Guarda token → Navega a HomeScreen
           └─> Error → Muestra mensaje de error

3. HOME (home_screen.dart)
   └─> Muestra nombre y departamento del usuario
       ├─> Botón "Crear Ticket" → CreateTicketScreen
       ├─> Botón "Mis Tickets" → MyTicketsScreen
       └─> Botón "Cerrar Sesión" → Borra datos → LoginScreen

4. CREAR TICKET (create_ticket_screen.dart)
   └─> Usuario completa formulario
       └─> ApiService.crearTicket() → Envía POST a /crear_ticket.php
           ├─> Éxito → Muestra mensaje → Vuelve a Home
           └─> Error → Muestra mensaje de error

5. MIS TICKETS (my_tickets_screen.dart)
   └─> ApiService.obtenerMisTickets() → Envía GET a /mis_tickets.php
       ├─> Éxito → Muestra lista de tickets
       └─> Error → Muestra mensaje de error
```

---

## 5. COMUNICACIÓN CON EL API

### Autenticación
- Al hacer login, se recibe un **token** del servidor
- El token se guarda localmente usando `SharedPreferences`
- Todas las peticiones posteriores incluyen este token

### Formato de Peticiones
Todas las peticiones usan JSON:
```dart
// Ejemplo de login
{
  "usuario": "juan.perez",
  "password": "mipassword"
}
```

### Formato de Respuestas
El API siempre responde con este formato:
```json
{
  "success": true/false,
  "message": "Mensaje descriptivo",
  "data": { /* datos específicos */ }
}
```

---

## 6. PUNTOS CLAVE PARA LA DEFENSA

### ¿Por qué Flutter?
- **Multiplataforma**: Un código para Android e iOS
- **Desarrollo rápido**: Hot reload para ver cambios al instante
- **Moderno**: Usado por Google y empresas importantes
- **Gratuito**: No requiere licencias

### ¿Cómo funciona la arquitectura?
- **Separación en capas**: Models, Views (Screens), Services
- **Principio de responsabilidad única**: Cada archivo tiene una función específica
- **Comunicación clara**: ApiService centraliza todas las llamadas al backend

### ¿Cómo se asegura la sesión?
- Uso de tokens de autenticación
- Almacenamiento seguro local (SharedPreferences)
- Validación en cada petición al API

### ¿Cómo se validan los datos?
- Validación en el cliente (formularios con validators)
- Validación en el servidor (PHP backend)
- Mensajes claros al usuario

---

## 7. PRUEBAS DE LA APLICACIÓN

### Casos de Prueba Básicos

**1. Login Exitoso**
- Usuario: usuario válido
- Password: contraseña correcta
- Resultado esperado: Navega al Home

**2. Login Fallido**
- Usuario: usuario inválido
- Password: cualquiera
- Resultado esperado: Muestra error

**3. Crear Ticket**
- Completar todos los campos
- Resultado esperado: Ticket creado exitosamente

**4. Ver Tickets**
- Abrir "Mis Tickets"
- Resultado esperado: Lista de tickets o mensaje "No hay tickets"

**5. Cerrar Sesión**
- Click en "Cerrar Sesión"
- Resultado esperado: Vuelve al Login

---

## 8. PREGUNTAS FRECUENTES EN LA DEFENSA

**P: ¿Por qué no usaste notificaciones push?**
R: El proyecto se enfoca en las funcionalidades esenciales. Las notificaciones push requieren servicios adicionales (Firebase) que aumentarían la complejidad sin agregar valor académico significativo al proyecto de titulación.

**P: ¿Cómo manejas la seguridad?**
R: Se usa autenticación con tokens. El token se envía en cada petición para verificar la identidad del usuario. El backend valida este token antes de procesar cualquier solicitud.

**P: ¿Qué pasa si no hay internet?**
R: La aplicación muestra mensajes de error claros al usuario cuando hay problemas de conexión. Se implementó un timeout de 30 segundos para las peticiones HTTP.

**P: ¿Por qué usaste esta estructura de carpetas?**
R: Sigo el patrón arquitectónico recomendado por Flutter. Separo modelos (datos), vistas (pantallas) y servicios (lógica de negocio) para mantener el código organizado y mantenible.

**P: ¿Cómo se actualiza la lista de tickets?**
R: Hay dos formas: automáticamente al abrir la pantalla y manualmente con el botón de refrescar (pull-to-refresh).

---

## 9. MEJORAS FUTURAS (Para mencionar en la defensa)

1. **Notificaciones Push**: Avisar al usuario cuando su ticket cambia de estado
2. **Modo Offline**: Guardar tickets localmente cuando no hay internet
3. **Adjuntar Imágenes**: Permitir subir fotos del problema
4. **Chat en Tiempo Real**: Comunicación directa con el área de sistemas
5. **Historial de Tickets**: Ver tickets resueltos anteriormente
6. **Calificación del Servicio**: Evaluar la atención recibida

---

## 10. COMANDOS ÚTILES

```bash
# Ver dispositivos conectados
flutter devices

# Limpiar proyecto
flutter clean

# Ver logs en tiempo real
flutter logs

# Analizar el código
flutter analyze

# Ejecutar en modo release
flutter run --release

# Compilar APK
flutter build apk --release
```

---

## 11. SOLUCIÓN DE PROBLEMAS COMUNES

### Error: "No se puede conectar al API"
- Verificar que el backend esté corriendo
- Verificar la URL en `constants.dart`
- Verificar que el dispositivo/emulador tenga acceso a la red
- Si usas emulador, usar IP 10.0.2.2 en lugar de localhost

### Error: "Token inválido"
- Cerrar sesión y volver a iniciar
- Verificar que el backend esté generando tokens correctamente

### Error: "Failed to build APK"
- Ejecutar `flutter clean`
- Ejecutar `flutter pub get`
- Intentar nuevamente

---

## CONCLUSIÓN

Esta aplicación demuestra conocimientos en:
- Desarrollo móvil con Flutter
- Consumo de APIs REST
- Manejo de estados y navegación
- Validación de formularios
- Persistencia de datos local
- Buenas prácticas de programación
- Arquitectura de software

**Recuerda**: La clave de una buena defensa es entender el código que presentas. Lee cada archivo, entiende su propósito, y practica explicar cómo funcionan las diferentes partes del sistema.

¡Éxito en tu defensa! 🎓
