import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/ticket.dart';

/// Pantalla de Mis Tickets
/// Muestra la lista de tickets reportados por el usuario
class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({Key? key}) : super(key: key);

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  final _apiService = ApiService();

  // Lista de tickets
  List<Ticket> _tickets = [];

  // Estado de carga
  bool _isLoading = true;

  // Mensaje de error si hay alguno
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _cargarTickets();
  }

  /// Carga los tickets del usuario desde el API
  Future<void> _cargarTickets() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.obtenerMisTickets();

      if (result['success'] == true) {
        // Obtener lista de tickets convertidos a objetos
        final ticketsObjects = result['tickets_objects'] as List<Ticket>?;

        setState(() {
          _tickets = ticketsObjects ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Error al cargar tickets';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error de conexión: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  /// Refresca la lista de tickets
  Future<void> _refrescarTickets() async {
    await _cargarTickets();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tickets'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          // Botón de refrescar
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refrescarTickets,
            tooltip: 'Refrescar',
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  /// Construye el cuerpo de la pantalla según el estado
  Widget _buildBody() {
    if (_isLoading) {
      // Mostrar indicador de carga
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('Cargando tickets...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      // Mostrar mensaje de error
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _cargarTickets,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_tickets.isEmpty) {
      // No hay tickets
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inbox,
                size: 100,
                color: Colors.grey.shade300,
              ),
              const SizedBox(height: 16),
              Text(
                'No tienes tickets reportados',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Cuando reportes un problema aparecerá aquí',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Mostrar lista de tickets
    return RefreshIndicator(
      onRefresh: _refrescarTickets,
      child: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _tickets.length,
        itemBuilder: (context, index) {
          return _TicketCard(ticket: _tickets[index]);
        },
      ),
    );
  }
}

/// Widget de tarjeta para cada ticket
class _TicketCard extends StatelessWidget {
  final Ticket ticket;

  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16.0),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          // Mostrar detalles del ticket en un diálogo
          _mostrarDetalles(context);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cabecera: número de ticket y estado
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Número de ticket
                  Text(
                    ticket.numeroTicket ?? 'N/A',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade700,
                    ),
                  ),
                  // Estado
                  _buildEstadoChip(),
                ],
              ),
              const SizedBox(height: 12),

              // Departamento
              Row(
                children: [
                  Icon(Icons.business, size: 16, color: Colors.grey.shade600),
                  const SizedBox(width: 8),
                  Text(
                    ticket.departamento,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Descripción (limitada)
              Text(
                ticket.descripcion,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 12),

              // Pie: teléfono y fecha
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Teléfono
                  Row(
                    children: [
                      Icon(
                        Icons.phone,
                        size: 16,
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        ticket.telefono,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                  // Fecha
                  Text(
                    _formatearFecha(),
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Muestra un diálogo con los detalles completos del ticket
  void _mostrarDetalles(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ticket.numeroTicket ?? 'Detalles del Ticket'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Estado', ticket.getEstadoTexto()),
              _buildDetailRow('Departamento', ticket.departamento),
              _buildDetailRow('Teléfono', ticket.telefono),
              _buildDetailRow('Extensión', ticket.extension ?? 'N/A'),
              const SizedBox(height: 8),
              Text(
                'Descripción:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(ticket.descripcion),
              if (ticket.fotoUrl != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Foto:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(ticket.fotoUrl!),
              ],
              const SizedBox(height: 8),
              _buildDetailRow('Creado', _formatearFecha()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  /// Widget para una fila de detalle
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  /// Construye el chip de estado
  Widget _buildEstadoChip() {
    Color color;
    IconData icon;

    switch (ticket.estado?.toLowerCase()) {
      case 'pendiente':
        color = Colors.orange;
        icon = Icons.schedule;
        break;
      case 'en_proceso':
        color = Colors.blue;
        icon = Icons.sync;
        break;
      case 'resuelto':
        color = Colors.green;
        icon = Icons.check_circle;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            ticket.getEstadoTexto(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  /// Obtiene el color según el estado
  Color _getEstadoColor() {
    switch ((ticket.estado ?? '').toLowerCase()) {
      case 'pendiente':
        return Colors.orange;
      case 'en_proceso':
        return Colors.blue;
      case 'resuelto':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  /// Formatea la fecha para mostrar
  String _formatearFecha() {
    if (ticket.fechaCreacion == null) return 'N/A';

    try {
      final fecha = DateTime.parse(ticket.fechaCreacion!);
      return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
    } catch (e) {
      return ticket.fechaCreacion!;
    }
  }
}
