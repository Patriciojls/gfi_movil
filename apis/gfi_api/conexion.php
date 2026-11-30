<?php
// =====================================================================
//  conexion.php - Conexión ÚNICA para todos los módulos de GFI
//  La usan: ingresos/, egresos/, deudas/ y metas/
// =====================================================================

// Encabezados comunes (JSON + CORS para Flutter Web y Postman)
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With");

// Respuesta rápida a las peticiones de verificación (preflight)
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Datos de la base (XAMPP / Laragon por defecto)
$host = "localhost";
$bd   = "gfi_movil_db";
$user = "root";
$pass = "";

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$bd;charset=utf8mb4",
        $user,
        $pass,
        [
            PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );
} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "ok" => false,
        "mensaje" => "No se pudo conectar a la base de datos gfi_movil_db"
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

// Envía una respuesta JSON con su código HTTP y termina
function responder($codigo, $datos) {
    http_response_code($codigo);
    echo json_encode($datos, JSON_UNESCAPED_UNICODE);
    exit;
}

// Verifica que la petición use el método esperado
function exigir_metodo($metodo) {
    if ($_SERVER['REQUEST_METHOD'] !== $metodo) {
        responder(405, ["ok" => false, "mensaje" => "Método no permitido, se esperaba $metodo"]);
    }
}

// Lee el cuerpo JSON de la petición. Devuelve un arreglo o null
function leer_json() {
    $datos = json_decode(file_get_contents("php://input"), true);
    return is_array($datos) ? $datos : null;
}

// Valida que una fecha tenga formato AAAA-MM-DD
function fecha_valida($fecha) {
    $f = DateTime::createFromFormat("Y-m-d", (string)$fecha);
    return $f && $f->format("Y-m-d") === $fecha;
}
