/// Modelo de Ticket
/// Representa un ticket de soporte técnico
class Ticket {
  final int? id;
  final String? numeroTicket;
  final String descripcion;
  final String? estado;
  final String? fechaCreacion;
  final String? fechaActualizacion;
  final String departamento;
  final String telefono;
  final String extension;
  final String? fotoUrl;

  /// Constructor del modelo Ticket
  Ticket({
    this.id,
    this.numeroTicket,
    required this.descripcion,
    this.estado,
    this.fechaCreacion,
    this.fechaActualizacion,
    required this.departamento,
    required this.telefono,
    required this.extension,
    this.fotoUrl,
  });

  /// Crea una instancia de Ticket desde un JSON
  /// Usado para convertir la respuesta del API en un objeto Ticket
  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      id: json['id'],
      numeroTicket: json['numero_ticket'],
      descripcion: json['descripcion'],
      estado: json['estado'],
      fechaCreacion: json['fecha_creacion'],
      fechaActualizacion: json['fecha_actualizacion'],
      departamento: json['departamento'],
      telefono: json['telefono'] ?? '',
      extension: json['extension'] ?? '',
      fotoUrl: json['foto_url'],
    );
  }

  /// Convierte el objeto Ticket a JSON
  /// Útil para enviar datos al API al crear un ticket
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (numeroTicket != null) 'numero_ticket': numeroTicket,
      'descripcion': descripcion,
      if (estado != null) 'estado': estado,
      if (fechaCreacion != null) 'fecha': fechaCreacion,
      'departamento': departamento,
      'telefono': telefono,
      'extension': extension,
      if (fotoUrl != null) 'foto_url': fotoUrl,
    };
  }

  /// Obtiene el texto del estado en español
  String getEstadoTexto() {
    switch (estado?.toLowerCase()) {
      case 'pendiente':
        return 'Pendiente';
      case 'en_proceso':
        return 'En Proceso';
      case 'resuelto':
        return 'Resuelto';
      default:
        return 'Desconocido';
    }
  }
}
