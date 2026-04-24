# Ejemplos de JSON - Comunicación con API

Este documento contiene ejemplos de los datos JSON enviados y recibidos en cada endpoint del API.

---

## 1. LOGIN - `/login.php`

### Petición (Request)
```json
{
  "usuario": "juan.perez",
  "password": "mipassword123"
}
```

### Respuesta Exitosa (Response - Success)
```json
{
  "success": true,
  "message": "Inicio de sesión exitoso",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "usuario": {
      "id": 15,
      "nombre": "Juan Pérez",
      "usuario": "juan.perez",
      "departamento": "Administración",
      "email": "juan.perez@empresa.com"
    }
  }
}
```

### Respuesta con Error (Response - Error)
```json
{
  "success": false,
  "message": "Credenciales incorrectas"
}
```

---

## 2. CREAR TICKET - `/crear_ticket.php`

### Petición (Request)
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "usuario_id": 15,
  "departamento": "Administración",
  "tipo_problema": "hardware",
  "descripcion": "La impresora del departamento no enciende. Revisar conexión eléctrica.",
  "prioridad": "alta",
  "fecha": "2026-01-20 14:30:00"
}
```

### Respuesta Exitosa (Response - Success)
```json
{
  "success": true,
  "message": "Ticket creado exitosamente",
  "data": {
    "ticket_id": 145,
    "numero_ticket": "TKT-2026-145",
    "estado": "pendiente",
    "fecha_creacion": "2026-01-20 14:30:00"
  }
}
```

### Respuesta con Error (Response - Error)
```json
{
  "success": false,
  "message": "Error al crear el ticket. Token inválido."
}
```

---

## 3. MIS TICKETS - `/mis_tickets.php`

### Petición (Request)
```
GET /mis_tickets.php?token=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...&usuario_id=15
```

### Respuesta Exitosa (Response - Success)
```json
{
  "success": true,
  "message": "Tickets obtenidos exitosamente",
  "data": {
    "total": 3,
    "tickets": [
      {
        "id": 145,
        "numero_ticket": "TKT-2026-145",
        "tipo_problema": "hardware",
        "descripcion": "La impresora del departamento no enciende",
        "prioridad": "alta",
        "estado": "pendiente",
        "fecha_creacion": "2026-01-20 14:30:00",
        "fecha_actualizacion": "2026-01-20 14:30:00",
        "departamento": "Administración"
      },
      {
        "id": 142,
        "numero_ticket": "TKT-2026-142",
        "tipo_problema": "software",
        "descripcion": "No puedo acceder al sistema de nómina",
        "prioridad": "media",
        "estado": "en_proceso",
        "fecha_creacion": "2026-01-19 10:15:00",
        "fecha_actualizacion": "2026-01-19 15:20:00",
        "departamento": "Administración"
      },
      {
        "id": 138,
        "numero_ticket": "TKT-2026-138",
        "tipo_problema": "red",
        "descripcion": "Internet muy lento en la oficina",
        "prioridad": "baja",
        "estado": "resuelto",
        "fecha_creacion": "2026-01-18 08:00:00",
        "fecha_actualizacion": "2026-01-18 16:45:00",
        "departamento": "Administración"
      }
    ]
  }
}
```

### Respuesta con Error (Response - Error)
```json
{
  "success": false,
  "message": "Token inválido o expirado"
}
```

---

## Notas Importantes

### Estados de Ticket
- `pendiente`: Ticket recién creado, esperando asignación
- `en_proceso`: Ticket siendo atendido por el área de sistemas
- `resuelto`: Ticket completado y cerrado

### Tipos de Problema
- `hardware`: Problemas físicos (equipos, impresoras, etc.)
- `software`: Problemas de programas y aplicaciones
- `red`: Problemas de conectividad e internet

### Niveles de Prioridad
- `baja`: No urgente
- `media`: Requiere atención pronto
- `alta`: Urgente, requiere atención inmediata

### Autenticación
Todas las peticiones (excepto login) requieren enviar el `token` obtenido en el inicio de sesión.
