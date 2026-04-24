import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../utils/constants.dart';

/// Pantalla para Crear un Nuevo Ticket
/// Permite al usuario reportar un problema técnico
class CreateTicketScreen extends StatefulWidget {
  final String departamento;

  const CreateTicketScreen({
    Key? key,
    required this.departamento,
  }) : super(key: key);

  @override
  State<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends State<CreateTicketScreen> {
  // Controladores para los campos
  final _descripcionController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _extensionController = TextEditingController();
  
  // Llave del formulario
  final _formKey = GlobalKey<FormState>();
  
  // Servicio de API
  final _apiService = ApiService();
  
  // Archivo de foto seleccionado
  File? _fotoSeleccionada;
  final _imagePicker = ImagePicker();
  
  // Estado de carga
  bool _isLoading = false;
  
  // Campos de dropdown
  String? _tipoSeleccionado;
  String? _prioridadSeleccionada;

  /// Selecciona una imagen de la galería
  Future<void> _seleccionarFoto() async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        setState(() {
          _fotoSeleccionada = File(pickedFile.path);
        });
        _mostrarMensaje('Foto seleccionada correctamente', isError: false);
      }
    } catch (e) {
      _mostrarMensaje('Error al seleccionar foto', isError: true);
    }
  }

  /// Retorna el color según la prioridad
  Color _getPrioridadColor(String prioridad) {
    switch (prioridad) {
      case 'alta':
        return Colors.red;
      case 'media':
        return Colors.orange;
      case 'baja':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  /// Construye un título de sección
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }

  /// Función que se ejecuta al presionar el botón de crear ticket
  Future<void> _handleCrearTicket() async {
    // Validar formulario
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_tipoSeleccionado == null) {
      _mostrarMensaje('Por favor selecciona un tipo de problema', isError: true);
      return;
    }

    if (_prioridadSeleccionada == null) {
      _mostrarMensaje('Por favor selecciona una prioridad', isError: true);
      return;
    }

    // Mostrar indicador de carga
    setState(() {
      _isLoading = true;
    });

    try {
      // Llamar al servicio para crear ticket
      final result = await _apiService.crearTicket(
        descripcion: _descripcionController.text.trim(),
        departamento: widget.departamento,
        telefono: _telefonoController.text.trim(),
        extension: _extensionController.text.trim(),
        tipo: _tipoSeleccionado!,
        prioridad: _prioridadSeleccionada!,
        foto: _fotoSeleccionada,
      );

      // Ocultar indicador de carga
      setState(() {
        _isLoading = false;
      });

      if (result['success'] == true) {
        // Ticket creado exitosamente
        _mostrarMensaje('Ticket creado exitosamente', isError: false);
        
        // Esperar un momento y volver a la pantalla anterior
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context, true); // Retornar true para indicar que se creó
        }
      } else {
        // Mostrar mensaje de error
        _mostrarMensaje(result['message'] ?? 'Error al crear ticket', isError: true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      _mostrarMensaje('Error de conexión', isError: true);
    }
  }

  /// Muestra un mensaje en pantalla
  void _mostrarMensaje(String mensaje, {bool isError = false}) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _descripcionController.dispose();
    _telefonoController.dispose();
    _extensionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Ticket'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título
              Text(
                'Reporta tu Problema Técnico',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Completa el formulario con los detalles del problema',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),

              // Departamento (solo lectura)
              _buildSectionTitle('Departamento'),
              Card(
                child: ListTile(
                  leading: Icon(Icons.business, color: Colors.blue.shade700),
                  title: Text(widget.departamento),
                  subtitle: const Text('Tu departamento'),
                ),
              ),
              const SizedBox(height: 20),

              // Tipo de Problema
              _buildSectionTitle('Tipo de Problema *'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: DropdownButton<String>(
                    value: _tipoSeleccionado,
                    hint: const Text('Selecciona un tipo'),
                    isExpanded: true,
                    underline: const SizedBox(),
                    onChanged: _isLoading ? null : (value) {
                      setState(() {
                        _tipoSeleccionado = value;
                      });
                    },
                    items: AppConstants.tiposProblema.map((tipo) {
                      return DropdownMenuItem(
                        value: tipo,
                        child: Row(
                          children: [
                            Icon(Icons.category, color: Colors.blue.shade700),
                            const SizedBox(width: 8),
                            Text(AppConstants.tiposProblemaTexto[tipo] ?? tipo),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Prioridad
              _buildSectionTitle('Prioridad *'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: DropdownButton<String>(
                    value: _prioridadSeleccionada,
                    hint: const Text('Selecciona una prioridad'),
                    isExpanded: true,
                    underline: const SizedBox(),
                    onChanged: _isLoading ? null : (value) {
                      setState(() {
                        _prioridadSeleccionada = value;
                      });
                    },
                    items: AppConstants.prioridades.map((prioridad) {
                      return DropdownMenuItem(
                        value: prioridad,
                        child: Row(
                          children: [
                            Icon(Icons.priority_high, 
                              color: _getPrioridadColor(prioridad)),
                            const SizedBox(width: 8),
                            Text(AppConstants.prioridadesTexto[prioridad] ?? prioridad),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Teléfono
              _buildSectionTitle('Teléfono *'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextFormField(
                    controller: _telefonoController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Ej: 2234567890',
                      prefixIcon: Icon(Icons.phone, color: Colors.blue.shade700),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Por favor ingresa tu teléfono';
                      }
                      return null;
                    },
                    enabled: !_isLoading,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Extensión
              _buildSectionTitle('Extensión'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextFormField(
                    controller: _extensionController,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Ej: 105',
                      prefixIcon: Icon(Icons.dialpad, color: Colors.blue.shade700),
                    ),
                    enabled: !_isLoading,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Descripción
              _buildSectionTitle('Descripción del Problema *'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: TextFormField(
                    controller: _descripcionController,
                    maxLines: 6,
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Describe detalladamente el problema que estás experimentando...',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Por favor describe el problema';
                      }
                      if (value.trim().length < 10) {
                        return 'La descripción debe tener al menos 10 caracteres';
                      }
                      return null;
                    },
                    enabled: !_isLoading,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Foto (opcional)
              _buildSectionTitle('Foto del Problema (Opcional)'),
              _fotoSeleccionada != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            _fotoSeleccionada!,
                            height: 200,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _isLoading ? null : _seleccionarFoto,
                                icon: const Icon(Icons.image),
                                label: const Text('Cambiar foto'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.shade700,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: _isLoading
                                  ? null
                                  : () {
                                      setState(() {
                                        _fotoSeleccionada = null;
                                      });
                                    },
                              icon: const Icon(Icons.delete),
                              label: const Text('Eliminar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.shade600,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Card(
                      child: InkWell(
                        onTap: _isLoading ? null : _seleccionarFoto,
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            children: [
                              Icon(
                                Icons.image_not_supported,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Toca para seleccionar una foto',
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              const SizedBox(height: 30),

              // Botón de crear ticket
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleCrearTicket,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.send, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              'Crear Ticket',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue.shade700, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Tu ticket se creará como "Pendiente" y será revisado por el administrador.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
