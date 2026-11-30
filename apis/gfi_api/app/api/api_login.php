<?php
header('Content-Type: application/json; charset=UTF-8');

require_once __DIR__ . '/../models/Usuario.php';
require_once __DIR__ . '/TokenJWT.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['status' => 'error', 'message' => 'Método no permitido.'], JSON_UNESCAPED_UNICODE);
    exit();
}

// Datos enviados como JSON
$data = json_decode(file_get_contents('php://input'), true);
$correo = $data['correo'] ?? null;
$contrasena = $data['contrasena'] ?? null;

if (!$correo || !$contrasena) {
    http_response_code(400);
    echo json_encode(['status' => 'error', 'message' => 'Faltan credenciales.'], JSON_UNESCAPED_UNICODE);
    exit();
}

$modelo = new Usuario();
$usuario = $modelo->login($correo, $contrasena);

if (!$usuario) {
    http_response_code(401);
    echo json_encode(['status' => 'error', 'message' => 'Correo o contraseña incorrectos.'], JSON_UNESCAPED_UNICODE);
    exit();
}

if (!$usuario['estado']) {
    http_response_code(403);
    echo json_encode(['status' => 'error', 'message' => 'Cuenta desactivada.'], JSON_UNESCAPED_UNICODE);
    exit();
}

$jwt = new TokenJWT();
$token = $jwt->generar($usuario['idUsuario'], $usuario['rol']);

echo json_encode([
    'status' => 'success',
    'token' => $token,
    'expires_in' => 3600,
    'nombre' => $usuario['nombre']
], JSON_UNESCAPED_UNICODE);
?>
