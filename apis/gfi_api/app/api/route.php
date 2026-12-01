<?php
// Entrada unica: ?controller=...&action=...
// El token no se valida aqui, eso lo hace el endpoint
header('Content-Type: application/json; charset=UTF-8');

// CORS: necesario para probar la app en Chrome (Flutter Web)
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

// Peticion de verificacion (preflight) del navegador: se responde sin procesar nada
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit();
}

require_once __DIR__ . '/controllers/LoginController.php';
require_once __DIR__ . '/controllers/RegistroController.php';
require_once __DIR__ . '/controllers/IngresosController.php';
require_once __DIR__ . '/controllers/EgresosController.php';
require_once __DIR__ . '/controllers/DeudasController.php';
require_once __DIR__ . '/controllers/MetasController.php';
require_once __DIR__ . '/controllers/ReportesController.php';

function responder($codigo, $datos) {
    http_response_code($codigo);
    echo json_encode($datos, JSON_UNESCAPED_UNICODE);
    exit();
}

function responderError($codigo, $mensaje) {
    responder($codigo, ['status' => 'error', 'message' => $mensaje]);
}

$controller = $_GET['controller'] ?? '';
$action = $_GET['action'] ?? '';

// Obtiene el token
$headers = array_change_key_case(getallheaders(), CASE_LOWER);
$authHeader = $headers['authorization'] ?? null;
$token = null;
if ($authHeader && preg_match('/Bearer\s(\S+)/i', $authHeader, $matches)) {
    $token = $matches[1];
}

// Datos del body y id
$data = json_decode(file_get_contents('php://input'), true);
if (!is_array($data)) {
    $data = [];
}
$id = $_GET['id'] ?? '';

$controladores = [
    'login' => LoginController::class,
    'registro' => RegistroController::class,
    'ingresos' => IngresosController::class,
    'egresos' => EgresosController::class,
    'deudas' => DeudasController::class,
    'metas' => MetasController::class,
    'reportes' => ReportesController::class
];

// Acciones permitidas y su metodo HTTP
$acciones = [
    'login' => ['login' => 'POST'],
    'registro' => ['create' => 'POST'],
    'ingresos' => ['index' => 'GET', 'show' => 'GET', 'create' => 'POST', 'update' => 'PUT', 'delete' => 'DELETE'],
    'egresos' => ['index' => 'GET', 'show' => 'GET', 'create' => 'POST', 'update' => 'PUT', 'delete' => 'DELETE'],
    'deudas' => ['index' => 'GET', 'show' => 'GET', 'create' => 'POST', 'update' => 'PUT', 'delete' => 'DELETE'],
    'metas' => ['index' => 'GET', 'show' => 'GET', 'create' => 'POST', 'update' => 'PUT', 'delete' => 'DELETE'],
    'reportes' => ['index' => 'GET', 'show' => 'GET', 'create' => 'POST', 'update' => 'PUT', 'delete' => 'DELETE']
];

// Acciones que piden id en la URL
$accionesConId = [
    'login' => [],
    'registro' => [],
    'ingresos' => ['show', 'update', 'delete'],
    'egresos' => ['show', 'update', 'delete'],
    'deudas' => ['show', 'update', 'delete'],
    'metas' => ['show', 'update', 'delete'],
    'reportes' => ['show', 'update', 'delete']
];

if (!is_string($controller) || !is_string($action) || !isset($acciones[$controller][$action])) {
    responderError(404, 'Ruta no encontrada.');
}

if ($_SERVER['REQUEST_METHOD'] !== $acciones[$controller][$action]) {
    header('Allow: ' . $acciones[$controller][$action]);
    responderError(405, 'Método no permitido.');
}

if (in_array($action, $accionesConId[$controller], true) && (!is_string($id) || $id === '')) {
    responderError(400, 'El id es obligatorio.');
}

try {
    $api = new $controladores[$controller]($token);

    switch ($action) {
        case 'login':
            $resultado = $api->login($data);
            break;
        case 'index':
            $resultado = $api->index();
            break;
        case 'show':
            $resultado = $api->show(urlencode($id));
            break;
        case 'create':
            $resultado = $api->create($data);
            break;
        case 'update':
            $resultado = $api->update($data, urlencode($id));
            break;
        case 'delete':
            $resultado = $api->delete(urlencode($id));
            break;
    }

    // El codigo de la API llega intacto al movil
    responder($resultado['codigo'], $resultado['datos']);
} catch (Throwable $e) {
    error_log('route: ' . $e->getMessage());
    responderError(500, 'Error interno del servidor.');
}
?>
