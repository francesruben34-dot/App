<?php
// ARCHIVO: login.php
// ENDPOINT para autenticación de usuarios
// Recibe: usuario y password en JSON
// Responde: token y datos del usuario

// Permitir solicitudes CORS
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json; charset=utf-8');

// Si es una solicitud OPTIONS, responder y terminar
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Solo aceptar POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Método no permitido']);
    exit();
}

try {
    // Leer los datos JSON del body
    $input = json_decode(file_get_contents('php://input'), true);
    
    if (!$input || !isset($input['usuario']) || !isset($input['password'])) {
        http_response_code(400);
        echo json_encode(['success' => false, 'message' => 'Usuario y contraseña son requeridos']);
        exit();
    }

    $usuario = $input['usuario'];
    $password = $input['password'];

    // Conexión a la BD
    $conexion = new mysqli('localhost', 'root', '', 'sistema_soporte_unificado');
    
    if ($conexion->connect_error) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error de conexión a la BD']);
        exit();
    }

    // Buscar usuario en la BD
    $sql = "SELECT id, nombre, usuario, departamento, email, password FROM usuarios WHERE usuario = ?";
    $stmt = $conexion->prepare($sql);
    
    if (!$stmt) {
        http_response_code(500);
        echo json_encode(['success' => false, 'message' => 'Error en la consulta']);
        exit();
    }

    $stmt->bind_param('s', $usuario);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($result->num_rows === 0) {
        http_response_code(401);
        echo json_encode(['success' => false, 'message' => 'Usuario o contraseña incorrectos']);
        exit();
    }

    $user = $result->fetch_assoc();

    // Verificar contraseña (usar password_verify si usas hash en BD)
    // Por ahora comparamos en texto plano (en producción usa hash)
    if ($user['password'] !== $password) {
        http_response_code(401);
        echo json_encode(['success' => false, 'message' => 'Usuario o contraseña incorrectos']);
        exit();
    }

    // Generar token simple (en producción usar JWT)
    $token = bin2hex(random_bytes(32));

    // Guardar token en la BD (opcional, para validar en otras peticiones)
    $sql_token = "UPDATE usuarios SET token = ? WHERE id = ?";
    $stmt_token = $conexion->prepare($sql_token);
    $stmt_token->bind_param('si', $token, $user['id']);
    $stmt_token->execute();

    // Respuesta exitosa
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'message' => 'Inicio de sesión exitoso',
        'data' => [
            'token' => $token,
            'usuario' => [
                'id' => (int)$user['id'],
                'nombre' => $user['nombre'],
                'usuario' => $user['usuario'],
                'departamento' => $user['departamento'],
                'email' => $user['email']
            ]
        ]
    ]);

    $stmt->close();
    $conexion->close();

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Error del servidor: ' . $e->getMessage()]);
}
?>
