/// Modelo de Usuario
/// Representa los datos del usuario autenticado en la aplicación
class User {
  final int id;
  final String nombre;
  final String usuario;
  final String departamento;
  final String email;

  /// Constructor del modelo User
  User({
    required this.id,
    required this.nombre,
    required this.usuario,
    required this.departamento,
    required this.email,
  });

  /// Crea una instancia de User desde un JSON
  /// Usado para convertir la respuesta del API en un objeto User
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      nombre: json['nombre'],
      usuario: json['usuario'],
      departamento: json['departamento'],
      email: json['email'],
    );
  }

  /// Convierte el objeto User a JSON
  /// Útil para enviar datos al API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'usuario': usuario,
      'departamento': departamento,
      'email': email,
    };
  }
}
