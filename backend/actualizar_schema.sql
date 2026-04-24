-- Script para actualizar la BD al nuevo esquema
-- Elimina columnas antiguas (tipo_problema, prioridad) y agrega nuevas (telefono, extension, foto_url)
USE sistema_soporte_unificado;

-- Verificar si las columnas nuevas ya existen, si no, agregarlas
ALTER TABLE tickets 
    DROP COLUMN IF EXISTS tipo_problema,
    DROP COLUMN IF EXISTS prioridad,
    ADD COLUMN telefono VARCHAR(20) NOT NULL DEFAULT '' AFTER departamento,
    ADD COLUMN extension VARCHAR(10) AFTER telefono,
    ADD COLUMN foto_url VARCHAR(255) AFTER extension;

-- Actualizar tickets de prueba existentes con los nuevos datos
UPDATE tickets SET 
    telefono = '2234567890',
    extension = '105'
WHERE numero_ticket LIKE 'TKT-%';

-- Mostrar el esquema actualizado
DESCRIBE tickets;
