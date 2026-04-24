import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

/// Punto de entrada de la aplicación
/// Este es el archivo principal que inicia la app
void main() {
  runApp(const SoporteApp());
}

/// Widget principal de la aplicación
class SoporteApp extends StatelessWidget {
  const SoporteApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Configuración general de la app
      title: 'Sistema de Soporte',
      debugShowCheckedModeBanner: false,
      
      // Tema de la aplicación
      theme: ThemeData(
        // Color principal
        primarySwatch: Colors.blue,
        primaryColor: Colors.blue.shade700,
        
        // Color de acento
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        
        // Fuentes
        fontFamily: 'Roboto',
        
        // Configuración de los botones elevados
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            elevation: 2,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
        ),
        
        // Configuración de las tarjetas
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        
        // Configuración de los campos de texto
        inputDecorationTheme: InputDecorationTheme(
          filled: false,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      
      // Pantalla inicial - verifica si hay sesión activa
      home: const SplashScreen(),
    );
  }
}

/// Pantalla de Splash (inicio)
/// Verifica si el usuario tiene sesión activa
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _verificarSesion();
  }

  /// Verifica si existe una sesión activa
  /// Si existe, navega al Home, sino al Login
  Future<void> _verificarSesion() async {
    // Esperar un momento para mostrar el splash
    await Future.delayed(const Duration(seconds: 2));

    // Verificar sesión
    final tieneSesion = await _apiService.tieneSesionActiva();

    if (mounted) {
      if (tieneSesion) {
        // Navegar al Home
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        // Navegar al Login
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade800,
              Colors.blue.shade400,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono de la app
              Icon(
                Icons.support_agent,
                size: 120,
                color: Colors.white,
              ),
              const SizedBox(height: 24),
              
              // Título
              Text(
                'Sistema de Soporte',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              
              // Subtítulo
              Text(
                'Proyecto de Titulación',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 40),
              
              // Indicador de carga
              CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
