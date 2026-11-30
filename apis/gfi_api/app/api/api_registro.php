<?php
header('Content-Type: application/json; charset=UTF-8');

require_once __DIR__ . '/../models/Usuario.php';

// Crear cuenta: no pide token (igual que el login)
try {
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        http_response_code(405);
        echo json_encode(['status' => 'error', 'message' => 'Método no permitido.'], JSON_UNESCAPED_UNICODE);
        exit();
    }

    // Datos enviados como JSON
    $data = json_decode(file_get_contents('php://input'), true);
    if (!$data || !is_array($data)) {
        http_response_code(400);
        echo json_encode(['status' => 'error', 'message' => 'La petición debe mandarse en formato JSON.'], JSON_UNESCAPED_UNICODE);
        exit();
    }

    $nombre = trim((string) ($data['nombre'] ?? ''));
    $correo = strtolower(trim((string) ($data['correo'] ?? '')));
    $contrasena = (string) ($data['contrasena'] ?? '');

    $modelo = new Usuario();

    // Validar los datos con las reglas del modelo
    $error = $modelo->validarDatos($nombre, $correo, $contrasena);
    if ($error !== null) {
        http_response_code(400);
        echo json_encode(['status' => 'error', 'message' => $error], JSON_UNESCAPED_UNICODE);
        exit();
    }

    // Status 409: el correo ya tiene cuenta
    if ($modelo->existeCorreo($correo)) {
        http_response_code(409);
        echo json_encode(['status' => 'error', 'message' => 'Ese correo ya está registrado.'], JSON_UNESCAPED_UNICODE);
        exit();
    }

    $idUsuario = $modelo->registrar($nombre, $correo, $contrasena);

    http_response_code(201);
    echo json_encode([
        'status' => 'success',
        'message' => 'Cuenta creada correctamente. Ya puedes iniciar sesión.',
        'data' => ['idUsuario' => $idUsuario]
    ], JSON_UNESCAPED_UNICODE);
} catch (Throwable $e) {
    error_log('api_registro: ' . $e->getMessage());
    http_response_code(500);
    echo json_encode(['status' => 'error', 'message' => 'Error interno del servidor.'], JSON_UNESCAPED_UNICODE);
}
?>
