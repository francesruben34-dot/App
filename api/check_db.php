<?php
// Script para verificar la estructura de la tabla tickets
$conexion = new mysqli('localhost', 'root', '', 'sistema_soporte_unificado');

if ($conexion->connect_error) {
    die('Error de conexión: ' . $conexion->connect_error);
}

echo "=== ESTRUCTURA DE LA TABLA TICKETS ===\n";
$result = $conexion->query('DESCRIBE tickets');
while ($row = $result->fetch_assoc()) {
    echo $row['Field'] . ' - ' . $row['Type'] . ' - ' . $row['Default'] . "\n";
}

echo "\n=== ÚLTIMOS 3 TICKETS ===\n";
$result = $conexion->query('SELECT id, numero_ticket, estado, tipo, prioridad, fecha_creacion FROM tickets ORDER BY id DESC LIMIT 3');
while ($row = $result->fetch_assoc()) {
    echo "ID: {$row['id']}, Numero: {$row['numero_ticket']}, Estado: '{$row['estado']}', Tipo: '{$row['tipo']}', Prioridad: '{$row['prioridad']}', Fecha: {$row['fecha_creacion']}\n";
}

$conexion->close();
?>