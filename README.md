# App Móvil de Soporte - Proyecto de Titulación

## Descripción
Aplicación móvil desarrollada en Flutter que permite a los usuarios de departamentos reportar y consultar tickets de soporte técnico.

## Tecnologías Utilizadas
- **Framework**: Flutter
- **Lenguaje**: Dart
- **Editor**: Visual Studio Code
- **Backend**: API REST en PHP
- **Formato de datos**: JSON

## Funcionalidades
1. ✅ Login de usuario
2. ✅ Registro de tickets de soporte
3. ✅ Consulta de estado de tickets
4. ✅ Cierre de sesión

## Estructura del Proyecto
```
lib/
├── main.dart                 # Punto de entrada de la aplicación
├── models/                   # Modelos de datos
│   ├── user.dart            # Modelo de usuario
│   └── ticket.dart          # Modelo de ticket
├── screens/                 # Pantallas de la app
│   ├── login_screen.dart    # Pantalla de inicio de sesión
│   ├── home_screen.dart     # Pantalla principal
│   ├── create_ticket_screen.dart  # Crear nuevo ticket
│   └── my_tickets_screen.dart     # Ver mis tickets
├── services/                # Servicios
│   └── api_service.dart     # Comunicación con API REST
└── utils/                   # Utilidades
    └── constants.dart       # Constantes de la app
```

## Instalación y Configuración

### Prerrequisitos
1. Instalar Flutter SDK: https://flutter.dev/docs/get-started/install
2. Instalar VS Code con extensión de Flutter
3. Tener un dispositivo Android/iOS o emulador configurado

### Pasos de Instalación
1. Abrir el proyecto en VS Code
2. Abrir terminal y ejecutar:
   ```bash
   flutter pub get
   ```
3. Configurar la URL del API en `lib/utils/constants.dart`
4. Ejecutar la aplicación:
   ```bash
   flutter run
   ```

## Configuración del API
Editar el archivo `lib/utils/constants.dart` y cambiar la URL base del API:
```dart
static const String baseUrl = 'http://tu-servidor.com/api';
```

## Endpoints del API (Backend PHP)
- `POST /login.php` - Autenticación de usuario
- `POST /crear_ticket.php` - Crear nuevo ticket
- `GET /mis_tickets.php` - Obtener tickets del usuario

## Pantallas de la Aplicación

### 1. Login Screen (Pantalla de Inicio de Sesión)
- Campos: Usuario y Contraseña
- Botón de inicio de sesión
- Validación de campos

### 2. Home Screen (Pantalla Principal)
- Menú con opciones:
  - Crear nuevo ticket
  - Ver mis tickets
  - Cerrar sesión

### 3. Create Ticket Screen (Crear Ticket)
- Formulario con:
  - Departamento
  - Tipo de problema (Hardware, Software, Red)
  - Descripción
  - Prioridad (Baja, Media, Alta)
  - Fecha automática

### 4. My Tickets Screen (Mis Tickets)
- Lista de tickets del usuario
- Información mostrada:
  - ID del ticket
  - Tipo de problema
  - Estado (Pendiente, En Proceso, Resuelto)
  - Fecha de creación

## Uso de la Aplicación

1. **Iniciar Sesión**: Ingresar credenciales del usuario
2. **Crear Ticket**: Completar formulario y enviar
3. **Consultar Tickets**: Ver el estado de los tickets reportados
4. **Cerrar Sesión**: Salir de la aplicación

## Notas para la Defensa del Proyecto
- La aplicación usa arquitectura separada por capas (models, screens, services)
- Comunicación segura con API mediante tokens
- Validación de datos en el cliente
- Manejo de errores y mensajes informativos
- Código comentado y fácil de mantener

## Autor
[Tu Nombre] - Proyecto de Titulación 2026
