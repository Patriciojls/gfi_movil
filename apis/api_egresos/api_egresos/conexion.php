<?php
// conexion.php - Conexión a MySQL y configuración común de la API

header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

// Respuesta rápida a las peticiones de verificación (preflight)
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

$host = "localhost";
$bd   = "gfi_egresos";
$user = "root";
$pass = "";

try {
    $pdo = new PDO(
        "mysql:host=$host;dbname=$bd;charset=utf8mb4",
        $user,
        $pass,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );
} catch (PDOException $e) {
    responder(500, ["ok" => false, "mensaje" => "No se pudo conectar a la base de datos"]);
}

// Envía una respuesta JSON con su código de estado HTTP y termina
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

// Valida los campos de un egreso. Devuelve un texto de error o null si todo está bien
function validar_egreso($d) {
    foreach (["fecha", "categoria", "descripcion", "monto"] as $campo) {
        if (!isset($d[$campo]) || trim((string)$d[$campo]) === "") {
            return "El campo '$campo' es obligatorio";
        }
    }
    $f = DateTime::createFromFormat("Y-m-d", $d["fecha"]);
    if (!$f || $f->format("Y-m-d") !== $d["fecha"]) {
        return "La fecha debe tener el formato AAAA-MM-DD";
    }
    if (!is_numeric($d["monto"]) || $d["monto"] <= 0) {
        return "El monto debe ser un número mayor a 0";
    }
    return null;
}
