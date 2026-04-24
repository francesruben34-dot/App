<?php
// ARCHIVO: mis_tickets.php
// ENDPOINT para obtener los tickets del usuario
// Recibe: token y usuario_id (como parámetros GET)
// Responde: lista de tickets del usuario

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Método no permitido']);
    exit();
}

try {
    // Obtener parámetros GET
    $token = $_GET['token'] ?? null;
    $usuario_id = $_GET['usuario_id'] ?? null;

    if (!$token || !$usuario_id) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Token y usuario_id son requeridos']);
        exit();
    }

    // Conexión a la BD
    $conexion = new mysqli('localhost', 'root', '', 'sistema_soporte_unificado');
    
    if ($conexion->connect_error) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error de conexión a la BD']);
        exit();
    }

    // Validar token
    $sql_validate = "SELECT id FROM usuarios WHERE id = ? AND token = ?";
    $stmt_validate = $conexion->prepare($sql_validate);
    
    if (!$stmt_validate) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error en la consulta']);
        exit();
    }

    $stmt_validate->bind_param('is', $usuario_id, $token);
    $stmt_validate->execute();
    $result_validate = $stmt_validate->get_result();

    if ($result_validate->num_rows === 0) {
        http_response_code(401);
        echo json_encode(['success' => false, 'message' => 'Token inválido o expirado']);
        exit();
    }

    // Obtener tickets del usuario y asociar el nombre de departamento
    $sql = "SELECT t.id, t.numero_ticket, t.descripcion, t.estado, t.telefono, t.extension, t.foto_url, t.fecha_creacion, t.fecha_actualizacion, t.tipo, t.prioridad, IFNULL(d.nombre, '') AS departamento
            FROM tickets t
            LEFT JOIN departamentos d ON t.departamento_id = d.id
            WHERE t.usuario_id = ?
            ORDER BY t.fecha_creacion DESC";
    
    $stmt = $conexion->prepare($sql);
    
    if (!$stmt) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error en la consulta']);
        exit();
    }

    $stmt->bind_param('i', $usuario_id);
    $stmt->execute();
    $result = $stmt->get_result();

    $tickets = [];
    while ($row = $result->fetch_assoc()) {
        $tickets[] = [
            'id' => (int)$row['id'],
            'numero_ticket' => $row['numero_ticket'],
            'descripcion' => $row['descripcion'],
            'estado' => $row['estado'],
            'departamento' => $row['departamento'],
            'telefono' => $row['telefono'],
            'extension' => $row['extension'],
            'fotoUrl' => $row['foto_url'],
            'fecha_creacion' => $row['fecha_creacion'],
            'fecha_actualizacion' => $row['fecha_actualizacion'],
            'tipo' => $row['tipo'],
            'prioridad' => $row['prioridad'],
        ];
    }

    http_response_code(200);
    echo json_encode([
        'success' => true,
        'message' => 'Tickets obtenidos exitosamente',
        'data' => [
            'total' => count($tickets),
            'tickets' => $tickets
        ]
    ]);

    $stmt->close();
    $stmt_validate->close();
    $conexion->close();

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Error del servidor: ' . $e->getMessage()]);
}
?>
