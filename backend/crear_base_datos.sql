CREATE DATABASE IF NOT EXISTS sistema_soporte_unificado;
USE sistema_soporte_unificado;

-- ======================
-- TABLA ADMIN
-- ======================
CREATE TABLE IF NOT EXISTS admin (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(50) UNIQUE,
    contrasena VARCHAR(255),
    nombre_completo VARCHAR(100),
    correo VARCHAR(100),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    activo TINYINT(1) DEFAULT 1
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ======================
-- TABLA DEPARTAMENTOS
-- ======================
CREATE TABLE IF NOT EXISTS departamentos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) UNIQUE,
    descripcion TEXT,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ======================
-- TABLA USUARIOS
-- ======================
CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100),
    usuario VARCHAR(50) UNIQUE,
    password VARCHAR(100),
    departamento VARCHAR(100),
    email VARCHAR(100),
    token VARCHAR(255),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ======================
-- TABLA EQUIPOS
-- ======================
CREATE TABLE IF NOT EXISTS equipos (
    id INT AUTO_INCREMENT PRIMARY KEY,
    codigo_inventario VARCHAR(50) UNIQUE,
    tipo VARCHAR(50),
    marca VARCHAR(50),
    modelo VARCHAR(50),
    numero_serie VARCHAR(100),
    departamento_id INT,
    procesador VARCHAR(100),
    memoria_ram VARCHAR(50),
    almacenamiento VARCHAR(100),
    sistema_operativo VARCHAR(100),
    estado ENUM('Activo','Inactivo','Mantenimiento') DEFAULT 'Activo',
    fecha_adquisicion DATE,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    observaciones TEXT,
    admin_id INT,
    FOREIGN KEY (departamento_id) REFERENCES departamentos(id),
    FOREIGN KEY (admin_id) REFERENCES admin(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ======================
-- BITÁCORA DE MANTENIMIENTO
-- ======================
CREATE TABLE IF NOT EXISTS bitacora_mantenimiento (
    id INT AUTO_INCREMENT PRIMARY KEY,
    equipo_id INT,
    admin_id INT,
    tipo_mantenimiento VARCHAR(50),
    descripcion TEXT,
    fecha TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (equipo_id) REFERENCES equipos(id),
    FOREIGN KEY (admin_id) REFERENCES admin(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ======================
-- TICKETS UNIFICADOS
-- ======================
CREATE TABLE IF NOT EXISTS tickets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    numero_ticket VARCHAR(50) UNIQUE,
    usuario_id INT,
    admin_id INT,
    departamento_id INT,
    titulo VARCHAR(150),
    descripcion TEXT,
    tipo VARCHAR(50),
    tipo_solicitud ENUM('Llamada','Oficio','Correo'),
    prioridad VARCHAR(50),
    estado VARCHAR(50),
    telefono VARCHAR(20),
    extension VARCHAR(10),
    foto_url VARCHAR(255),
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    fecha_resolucion DATETIME,
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE,
    FOREIGN KEY (admin_id) REFERENCES admin(id),
    FOREIGN KEY (departamento_id) REFERENCES departamentos(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ======================
-- DATOS DE EJEMPLO
-- ======================
INSERT INTO admin (usuario, contrasena, nombre_completo, correo) VALUES
('admin', 'admin123', 'Administrador Principal', 'admin@empresa.com');

INSERT INTO departamentos (nombre, descripcion) VALUES
('Administración', 'Departamento administrativo'),
('Sistemas', 'Área de tecnología de la información'),
('Recursos Humanos', 'Gestión de personal');

INSERT INTO usuarios (nombre, usuario, password, departamento, email, token) VALUES
('Juan Pérez', 'juan.perez', 'mipassword123', 'Administración', 'juan.perez@empresa.com', NULL),
('María García', 'maria.garcia', 'segura456', 'Recursos Humanos', 'maria.garcia@empresa.com', NULL),
('Carlos López', 'carlos.lopez', 'contra789', 'Sistemas', 'carlos.lopez@empresa.com', NULL);

INSERT INTO tickets (numero_ticket, usuario_id, departamento_id, titulo, descripcion, tipo, tipo_solicitud, prioridad, estado, telefono, extension, foto_url) VALUES
('TKT-2026-1', 1, 1, 'Problema con impresora', 'La impresora no enciende. Revisar conexión eléctrica.', 'hardware', 'Correo', 'alta', 'Pendiente', '5551234567', '101', NULL),
('TKT-2026-2', 2, 3, 'Internet lento', 'Internet muy lento en la oficina.', 'red', 'Correo', 'media', 'Pendiente', '5559876543', '102', NULL);
