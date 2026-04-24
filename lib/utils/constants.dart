/// Constantes de la aplicación
/// Centraliza valores que se usan en toda la app
class AppConstants {
  /// URL base del API REST
  /// IMPORTANTE: Cambiar esta URL por la de tu servidor
  /// En este servidor Apache la app se sirve desde /App,
  /// y los scripts PHP están en /App/backend.
  static const String baseUrl = 'http://192.168.1.216/App/backend';

  /// Endpoints del API
  static const String loginEndpoint = '/login.php';
  static const String crearTicketEndpoint = '/crear_ticket.php';
  static const String misTicketsEndpoint = '/mis_tickets.php';

  /// Claves para SharedPreferences (almacenamiento local)
  static const String tokenKey = 'auth_token';
  static const String userIdKey = 'user_id';
  static const String userNameKey = 'user_name';
  static const String userDepartamentoKey = 'user_departamento';

  /// Tipos de problema disponibles
  static const List<String> tiposProblema = [
    'hardware',
    'software',
    'red',
  ];

  /// Nombres legibles de tipos de problema
  static const Map<String, String> tiposProblemaTexto = {
    'hardware': 'Hardware',
    'software': 'Software',
    'red': 'Red',
  };

  /// Niveles de prioridad
  static const List<String> prioridades = [
    'baja',
    'media',
    'alta',
  ];

  /// Nombres legibles de prioridades
  static const Map<String, String> prioridadesTexto = {
    'baja': 'Baja',
    'media': 'Media',
    'alta': 'Alta',
  };

  /// Timeout para peticiones HTTP (en segundos)
  static const int httpTimeout = 120;

  /// Mensajes de error comunes
  static const String errorConexion =
      'Error de conexión. Verifica tu internet.';
  static const String errorServidor = 'Error del servidor. Intenta más tarde.';
  static const String errorSesion =
      'Sesión expirada. Inicia sesión nuevamente.';
}
