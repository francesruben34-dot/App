<?php
// ARCHIVO: crear_ticket.php
// ENDPOINT para crear un nuevo ticket
// Recibe: token, usuario_id, departamento, descripcion, telefono, extension, tipo, prioridad, foto (opcional)
// Responde: ticket_id y información del ticket creado

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json; charset=utf-8');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Método no permitido']);
    exit();
}

try {
    // Obtener los parámetros POST
    $token = $_POST['token'] ?? null;
    $usuario_id = $_POST['usuario_id'] ?? null;
    $descripcion = trim($_POST['descripcion'] ?? '');
    $departamento = trim($_POST['departamento'] ?? '');
    $telefono = trim($_POST['telefono'] ?? '');
    $extension = trim($_POST['extension'] ?? '');
    $tipo = trim($_POST['tipo'] ?? '');
    $prioridad = trim($_POST['prioridad'] ?? '');

    // Log inicial
    file_put_contents('debug.log', "=== NUEVO TICKET ===\n", FILE_APPEND);
    file_put_contents('debug.log', "token: '$token'\n", FILE_APPEND);
    file_put_contents('debug.log', "usuario_id: '$usuario_id'\n", FILE_APPEND);
    file_put_contents('debug.log', "descripcion: '$descripcion'\n", FILE_APPEND);
    file_put_contents('debug.log', "departamento: '$departamento'\n", FILE_APPEND);
    file_put_contents('debug.log', "telefono: '$telefono'\n", FILE_APPEND);
    file_put_contents('debug.log', "tipo: '$tipo'\n", FILE_APPEND);
    file_put_contents('debug.log', "prioridad: '$prioridad'\n", FILE_APPEND);

    // Procesar archivo de foto si existe
    $foto_url = null;
    if (isset($_FILES['foto']) && $_FILES['foto']['error'] === UPLOAD_ERR_OK) {
        $upload_dir = __DIR__ . '/uploads/';

        if (!is_dir($upload_dir)) {
            mkdir($upload_dir, 0755, true);
        }

        $file_ext = pathinfo($_FILES['foto']['name'], PATHINFO_EXTENSION);
        $allowed_ext = ['jpg', 'jpeg', 'png', 'gif'];

        if (!in_array(strtolower($file_ext), $allowed_ext)) {
            http_response_code(400);
            echo json_encode(['success' => false, 'message' => 'Tipo de archivo no permitido']);
            exit();
        }

        $file_name = 'foto_' . time() . '_' . uniqid() . '.' . $file_ext;
        $file_path = $upload_dir . $file_name;

        if (move_uploaded_file($_FILES['foto']['tmp_name'], $file_path)) {
            $foto_url = 'uploads/' . $file_name;
        } else {
            http_response_code(500);
            echo json_encode(['success' => false, 'message' => 'Error al guardar la foto']);
            exit();
        }
    }

    // Conexión a la BD
    $conexion = new mysqli('localhost', 'root', '', 'sistema_soporte_unificado');
    if ($conexion->connect_error) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error de conexión a la BD']);
        exit();
    }

    // Validar token y obtener el departamento del usuario
    $sql_validate = "SELECT id, departamento FROM usuarios WHERE id = ? AND token = ?";
    $stmt_validate = $conexion->prepare($sql_validate);
    if (!$stmt_validate) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error en la consulta de validación']);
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

    $usuario = $result_validate->fetch_assoc();
    if (empty($departamento)) {
        $departamento = $usuario['departamento'];
    }

    if (empty($departamento)) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Departamento no disponible']);
        exit();
    }

    // Obtener o crear el departamento en la tabla departamentos
    $sql_departamento = "SELECT id FROM departamentos WHERE nombre = ?";
    $stmt_departamento = $conexion->prepare($sql_departamento);
    if (!$stmt_departamento) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error en la consulta de departamento']);
        exit();
    }

    $stmt_departamento->bind_param('s', $departamento);
    $stmt_departamento->execute();
    $result_departamento = $stmt_departamento->get_result();

    if ($result_departamento->num_rows > 0) {
        $row = $result_departamento->fetch_assoc();
        $departamento_id = (int)$row['id'];
    } else {
        $sql_insert_departamento = "INSERT INTO departamentos (nombre, descripcion) VALUES (?, '')";
        $stmt_insert_departamento = $conexion->prepare($sql_insert_departamento);
        if (!$stmt_insert_departamento) {
            http_response_code(500);
            echo json_encode(['success' => false, 'message' => 'Error creando el departamento']);
            exit();
        }

        $stmt_insert_departamento->bind_param('s', $departamento);
        if (!$stmt_insert_departamento->execute()) {
            http_response_code(500);
            echo json_encode(['success' => false, 'message' => 'Error al crear el departamento: ' . $stmt_insert_departamento->error]);
            exit();
        }

        $departamento_id = $stmt_insert_departamento->insert_id;
        $stmt_insert_departamento->close();
    }

    $titulo = mb_substr($descripcion, 0, 150);
    $estado = 'Pendiente';
    $tipo_solicitud = 'Correo';
    $ahora = date('Y-m-d H:i:s');

    file_put_contents('debug.log', "titulo: '$titulo'\n", FILE_APPEND);
    file_put_contents('debug.log', "estado: '$estado'\n", FILE_APPEND);
    file_put_contents('debug.log', "tipo_solicitud: '$tipo_solicitud'\n", FILE_APPEND);
    file_put_contents('debug.log', "ahora: '$ahora'\n", FILE_APPEND);
    file_put_contents('debug.log', "departamento_id: '$departamento_id'\n", FILE_APPEND);

    $sql = "INSERT INTO tickets (usuario_id, admin_id, departamento_id, titulo, descripcion, tipo, tipo_solicitud, prioridad, estado, telefono, extension, foto_url, fecha_creacion, fecha_actualizacion)
            VALUES (?, NULL, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
    $stmt_insert = $conexion->prepare($sql);
    if (!$stmt_insert) {
        file_put_contents('debug.log', "Error preparando inserción: " . $conexion->error . "\n", FILE_APPEND);
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error preparando la inserción: ' . $conexion->error]);
        exit();
    }

    $stmt_insert->bind_param(
        'iisssssssssss',
        $usuario_id,
        $departamento_id,
        $titulo,
        $descripcion,
        $tipo,
        $tipo_solicitud,
        $prioridad,
        $estado,
        $telefono,
        $extension,
        $foto_url,
        $ahora,
        $ahora
    );

    if (!$stmt_insert->execute()) {
        file_put_contents('debug.log', "Error ejecutando inserción: " . $stmt_insert->error . "\n", FILE_APPEND);
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error al crear el ticket: ' . $stmt_insert->error]);
        exit();
    }

    $ticket_id = $stmt_insert->insert_id;
    file_put_contents('debug.log', "Ticket insertado con ID: $ticket_id\n", FILE_APPEND);
    $numero_ticket = 'TKT-' . date('Y') . '-' . $ticket_id;

    $sql_update = "UPDATE tickets SET numero_ticket = ? WHERE id = ?";
    $stmt_update = $conexion->prepare($sql_update);
    if ($stmt_update) {
        $stmt_update->bind_param('si', $numero_ticket, $ticket_id);
        $stmt_update->execute();
        $stmt_update->close();
    }

    http_response_code(201);
    echo json_encode([
        'success' => true,
        'message' => 'Ticket creado exitosamente',
        'data' => [
            'ticket_id' => (int)$ticket_id,
            'numero_ticket' => $numero_ticket,
            'estado' => $estado,
            'tipo' => $tipo,
            'prioridad' => $prioridad,
            'fecha_creacion' => $ahora,
            'foto_url' => $foto_url
        ]
    ]);

    $stmt_insert->close();
    $stmt_departamento->close();
    $stmt_validate->close();
    $conexion->close();

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Error del servidor: ' . $e->getMessage()]);
}
?>
