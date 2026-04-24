import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'create_ticket_screen.dart';
import 'my_tickets_screen.dart';
import 'login_screen.dart';

/// Pantalla Principal (Home)
/// Muestra el menú con las opciones principales de la aplicación
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _apiService = ApiService();
  
  // Datos del usuario
  String _nombreUsuario = '';
  String _departamento = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatosUsuario();
  }

  /// Carga los datos del usuario guardados localmente
  Future<void> _cargarDatosUsuario() async {
    final datos = await _apiService.obtenerDatosUsuario();
    
    if (datos != null) {
      setState(() {
        _nombreUsuario = datos['nombre'] ?? 'Usuario';
        _departamento = datos['departamento'] ?? '';
        _isLoading = false;
      });
    } else {
      // Si no hay datos, volver al login
      _navegarALogin();
    }
  }

  /// Navega a la pantalla de crear ticket
  void _navegarACrearTicket() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateTicketScreen(
          departamento: _departamento,
        ),
      ),
    );
  }

  /// Navega a la pantalla de mis tickets
  void _navegarAMisTickets() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MyTicketsScreen(),
      ),
    );
  }

  /// Cierra la sesión y navega al login
  Future<void> _cerrarSesion() async {
    // Mostrar diálogo de confirmación
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await _apiService.cerrarSesion();
      _navegarALogin();
    }
  }

  /// Navega a la pantalla de login y elimina el historial
  void _navegarALogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistema de Soporte'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Botón de cerrar sesión en el AppBar
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _cerrarSesion,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade700,
              Colors.blue.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Cabecera con información del usuario
              Container(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 60,
                        color: Colors.blue.shade700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Bienvenido',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _nombreUsuario,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _departamento,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Opciones del menú
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: ListView(
                      children: [
                        const SizedBox(height: 20),
                        Text(
                          '¿Qué deseas hacer?',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Botón: Crear nuevo ticket
                        _MenuCard(
                          icon: Icons.add_circle,
                          iconColor: Colors.green,
                          title: 'Crear Nuevo Ticket',
                          subtitle: 'Reporta un problema técnico',
                          onTap: _navegarACrearTicket,
                        ),
                        const SizedBox(height: 16),
                        
                        // Botón: Ver mis tickets
                        _MenuCard(
                          icon: Icons.list_alt,
                          iconColor: Colors.blue,
                          title: 'Mis Tickets',
                          subtitle: 'Consulta el estado de tus reportes',
                          onTap: _navegarAMisTickets,
                        ),
                        const SizedBox(height: 16),
                        
                        // Botón: Cerrar sesión
                        _MenuCard(
                          icon: Icons.exit_to_app,
                          iconColor: Colors.red,
                          title: 'Cerrar Sesión',
                          subtitle: 'Salir de la aplicación',
                          onTap: _cerrarSesion,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Widget personalizado para cada opción del menú
class _MenuCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Icono
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: iconColor,
                ),
              ),
              const SizedBox(width: 16),
              
              // Textos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Flecha
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey.shade400,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
