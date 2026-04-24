import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/ticket.dart';
import '../utils/constants.dart';

/// Servicio para comunicación con el API REST
/// Maneja todas las peticiones HTTP al backend en PHP
class ApiService {
  /// Realiza el login del usuario
  /// Envía credenciales y recibe token de autenticación
  ///
  /// Parámetros:
  /// - usuario: nombre de usuario
  /// - password: contraseña
  ///
  /// Retorna:
  /// - Map con success, message y data (token y usuario)
  Future<Map<String, dynamic>> login(String usuario, String password) async {
    try {
      // URL completa del endpoint
      final url =
          Uri.parse('${AppConstants.baseUrl}${AppConstants.loginEndpoint}');

      // Preparar datos a enviar
      final body = jsonEncode({
        'usuario': usuario,
        'password': password,
      });

      // Realizar petición POST
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: body,
          )
          .timeout(Duration(seconds: AppConstants.httpTimeout));

      // Decodificar respuesta JSON
      final responseData = jsonDecode(response.body);

      // Si el login es exitoso, guardar token y datos del usuario
      if (responseData['success'] == true) {
        await _saveAuthData(responseData['data']);
      }

      return responseData;
    } catch (e) {
      // Manejo de errores
      return {
        'success': false,
        'message': 'Error de conexión: ${e.toString()}',
      };
    }
  }

  /// Crea un nuevo ticket de soporte
  ///
  /// Parámetros:
  /// - descripcion: descripción del problema
  /// - departamento: departamento del usuario
  /// - telefono: teléfono de contacto
  /// - extension: extensión del usuario
  /// - tipo: tipo de problema (hardware, software, red)
  /// - prioridad: prioridad del ticket (baja, media, alta)
  /// - foto: archivo de imagen opcional
  ///
  /// Retorna:
  /// - Map con success, message y data del ticket creado
  Future<Map<String, dynamic>> crearTicket({
    required String descripcion,
    required String departamento,
    required String telefono,
    required String extension,
    required String tipo,
    required String prioridad,
    File? foto,
  }) async {
    try {
      // Obtener token y usuario_id guardados
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.tokenKey);
      final usuarioId = prefs.getInt(AppConstants.userIdKey);

      if (token == null || usuarioId == null) {
        return {
          'success': false,
          'message': AppConstants.errorSesion,
        };
      }

      // URL completa del endpoint
      final url = Uri.parse(
          '${AppConstants.baseUrl}${AppConstants.crearTicketEndpoint}');

      // Crear MultipartRequest para enviar archivo
      final request = http.MultipartRequest('POST', url);

      // Agregar campos de texto
      request.fields['token'] = token;
      request.fields['usuario_id'] = usuarioId.toString();
      request.fields['departamento'] = departamento;
      request.fields['descripcion'] = descripcion;
      request.fields['telefono'] = telefono;
      request.fields['extension'] = extension;
      request.fields['tipo'] = tipo;
      request.fields['prioridad'] = prioridad;

      // Agregar archivo de foto si existe
      if (foto != null) {
        request.files.add(
          await http.MultipartFile.fromPath('foto', foto.path),
        );
      }

      // Realizar petición
      final streamedResponse = await request.send().timeout(
            Duration(seconds: AppConstants.httpTimeout),
          );

      // Convertir streamed response a response normal
      final response = await http.Response.fromStream(streamedResponse);

      // Decodificar y retornar respuesta
      return jsonDecode(response.body);
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al crear ticket: ${e.toString()}',
      };
    }
  }

  /// Obtiene la lista de tickets del usuario autenticado
  ///
  /// Retorna:
  /// - Map con success, message y lista de tickets
  Future<Map<String, dynamic>> obtenerMisTickets() async {
    try {
      // Obtener token y usuario_id guardados
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.tokenKey);
      final usuarioId = prefs.getInt(AppConstants.userIdKey);

      if (token == null || usuarioId == null) {
        return {
          'success': false,
          'message': AppConstants.errorSesion,
        };
      }

      // URL completa del endpoint con parámetros GET
      final url = Uri.parse(
          '${AppConstants.baseUrl}${AppConstants.misTicketsEndpoint}?token=$token&usuario_id=$usuarioId');

      // Realizar petición GET
      final response = await http.get(
        url,
        headers: {'Content-Type': 'application/json'},
      ).timeout(Duration(seconds: AppConstants.httpTimeout));

      // Decodificar respuesta
      final responseData = jsonDecode(response.body);

      // Convertir lista de tickets JSON a objetos Ticket
      if (responseData['success'] == true &&
          responseData['data']['tickets'] != null) {
        List<Ticket> tickets = [];
        for (var ticketJson in responseData['data']['tickets']) {
          tickets.add(Ticket.fromJson(ticketJson));
        }

        // Agregar lista de objetos Ticket
        responseData['tickets_objects'] = tickets;
      }

      return responseData;
    } catch (e) {
      return {
        'success': false,
        'message': 'Error al obtener tickets: ${e.toString()}',
      };
    }
  }

  /// Guarda los datos de autenticación en almacenamiento local
  /// Permite mantener la sesión del usuario
  Future<void> _saveAuthData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    // Guardar token
    await prefs.setString(AppConstants.tokenKey, data['token']);

    // Guardar datos del usuario
    final usuario = data['usuario'];
    await prefs.setInt(AppConstants.userIdKey, usuario['id']);
    await prefs.setString(AppConstants.userNameKey, usuario['nombre']);
    await prefs.setString(
        AppConstants.userDepartamentoKey, usuario['departamento']);
  }

  /// Obtiene los datos del usuario guardados localmente
  Future<Map<String, dynamic>?> obtenerDatosUsuario() async {
    final prefs = await SharedPreferences.getInstance();

    final userId = prefs.getInt(AppConstants.userIdKey);
    if (userId == null) return null;

    return {
      'id': userId,
      'nombre': prefs.getString(AppConstants.userNameKey),
      'departamento': prefs.getString(AppConstants.userDepartamentoKey),
    };
  }

  /// Cierra la sesión del usuario
  /// Elimina todos los datos guardados localmente
  Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  /// Verifica si el usuario tiene una sesión activa
  Future<bool> tieneSesionActiva() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    return token != null;
  }
}
