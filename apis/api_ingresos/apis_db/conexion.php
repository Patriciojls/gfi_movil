<?php
/**
 * conexion.php
 * Punto 2 de la Etapa 2: Conexión con la base de datos MySQL usando PDO.
 *
 * Configuración para Laragon / XAMPP (host: localhost, usuario: root, contraseña: "")
 */

$host = 'localhost';
$dbname = 'ingreso_db';
$usuario = 'root';
$password = '';

try {
    // 1 y 2. Creación del objeto PDO con charset utf8mb4
    $dsn = "mysql:host={$host};dbname={$dbname};charset=utf8mb4";
    $conexion = new PDO($dsn, $usuario, $password);

    // 3. Configuración para lanzar excepciones en errores y fetch asociativo
    $conexion->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    $conexion->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);

} catch (PDOException $e) {
    // 4. Si la conexión falla, responde código HTTP 500 y JSON explicativo
    http_response_code(500);
    header('Content-Type: application/json; charset=utf-8');
    echo json_encode([
        "status" => "error",
        "message" => "Error de conexión a la base de datos: " . $e->getMessage()
    ], JSON_UNESCAPED_UNICODE);
    exit;
}
