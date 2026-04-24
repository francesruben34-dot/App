USE sistema_soporte_unificado;
ALTER TABLE tickets ADD COLUMN tipo VARCHAR(50) NOT NULL AFTER departamento;
ALTER TABLE tickets ADD COLUMN prioridad VARCHAR(50) NOT NULL AFTER tipo;