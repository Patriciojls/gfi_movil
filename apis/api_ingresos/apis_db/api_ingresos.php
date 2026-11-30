<?php
/**
 * api_ingresos.php
 * Etapa 2: Endpoints CRUD de la tabla `ingresos`.
 *
 * Atiende las operaciones del aplicativo móvil y Postman:
 *  - GET    -> Consultar todos o uno por ?id_ingreso=X
 *  - POST   -> Registrar nuevo ingreso
 *  - PUT    -> Actualizar ingreso por ?id_ingreso=X
 *  - DELETE -> Eliminar ingreso por ?id_ingreso=X
 */

// Encabezados HTTP y CORS
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization, X-Requested-With');
header('Content-Type: application/json; charset=UTF-8');

// Responder inmediatamente si es una petición OPTIONS (Preflight de navegadores/Flutter)
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

// Conexión a la base de datos MySQL (PDO)
require_once 'conexion.php';

$metodo = $_SERVER['REQUEST_METHOD'];

try {
    switch ($metodo) {

        // 1. LEER (GET): Obtiene todos los ingresos o uno específico
        
        case 'GET':
            $id = isset($_GET['id_ingreso']) ? filter_var($_GET['id_ingreso'], FILTER_VALIDATE_INT) : null;

            if ($id !== null && $id !== false) {
                // Consultar un solo registro por ID
                $stmt = $conexion->prepare("SELECT * FROM ingresos WHERE id_ingreso = :id");
                $stmt->execute([':id' => $id]);
                $ingreso = $stmt->fetch();

                if (!$ingreso) {
                    http_response_code(404);
                    echo json_encode([
                        "status" => "not found",
                        "message" => "No se encontró ningún ingreso con el ID {$id}."
                    ], JSON_UNESCAPED_UNICODE);
                    exit;
                }

                http_response_code(200);
                echo json_encode([
                    "status" => "success",
                    "data" => $ingreso
                ], JSON_UNESCAPED_UNICODE);

            } else {
                // Consultar todos los registros (ordenados del más reciente al más antiguo)
                $stmt = $conexion->prepare("SELECT * FROM ingresos ORDER BY fecha DESC, id_ingreso DESC");
                $stmt->execute();
                $ingresos = $stmt->fetchAll();

                http_response_code(200);
                echo json_encode([
                    "status" => "success",
                    "total" => count($ingresos),
                    "data" => $ingresos
                ], JSON_UNESCAPED_UNICODE);
            }
            break;

        // 2. CREAR (POST): Inserta un nuevo registro
        case 'POST':
            $cuerpo = file_get_contents('php://input');
            $datos = json_decode($cuerpo, true);

            // Validar que el cuerpo sea un JSON válido
            if (!$datos || !is_array($datos)) {
                http_response_code(400);
                echo json_encode([
                    "status" => "error",
                    "message" => "La petición debe enviarse en formato JSON válido."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            // Validar campos obligatorios
            $fecha = trim($datos['fecha'] ?? '');
            $categoria = trim($datos['categoria'] ?? '');
            $descripcion = trim($datos['descripcion'] ?? '');
            $monto = $datos['monto'] ?? null;

            if (empty($fecha) || empty($categoria) || $monto === null || $monto === '') {
                http_response_code(400);
                echo json_encode([
                    "status" => "error",
                    "message" => "Los campos 'fecha', 'categoria' y 'monto' son obligatorios."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            if (!is_numeric($monto) || (float)$monto < 0) {
                http_response_code(400);
                echo json_encode([
                    "status" => "error",
                    "message" => "El campo 'monto' debe ser un valor numérico positivo."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            // Inserción con sentencia preparada
            $sql = "INSERT INTO ingresos (fecha, categoria, descripcion, monto) 
                    VALUES (:fecha, :categoria, :descripcion, :monto)";
            $stmt = $conexion->prepare($sql);
            $stmt->execute([
                ':fecha' => $fecha,
                ':categoria' => $categoria,
                ':descripcion' => $descripcion,
                ':monto' => $monto
            ]);

            $idGenerado = (int)$conexion->lastInsertId();

            http_response_code(201);
            echo json_encode([
                "status" => "success",
                "message" => "Ingreso registrado correctamente en el sistema.",
                "id_ingreso" => $idGenerado
            ], JSON_UNESCAPED_UNICODE);
            break;

        // 3. ACTUALIZAR (PUT): Modifica un registro existente
        case 'PUT':
            
            $id = isset($_GET['id_ingreso']) ? filter_var($_GET['id_ingreso'], FILTER_VALIDATE_INT) : null;

            $cuerpo = file_get_contents('php://input');
            $datos = json_decode($cuerpo, true);

            if (!$datos || !is_array($datos)) {
                http_response_code(400);
                echo json_encode([
                    "status" => "error",
                    "message" => "La petición debe enviarse en formato JSON válido."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            if (!$id && isset($datos['id_ingreso'])) {
                $id = filter_var($datos['id_ingreso'], FILTER_VALIDATE_INT);
            }

            if (!$id || $id <= 0) {
                http_response_code(400);
                echo json_encode([
                    "status" => "error",
                    "message" => "El identificador 'id_ingreso' es obligatorio y debe ser un número entero válido."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            // Verificar si el registro existe en la base de datos
            $checkStmt = $conexion->prepare("SELECT id_ingreso FROM ingresos WHERE id_ingreso = :id");
            $checkStmt->execute([':id' => $id]);
            if ($checkStmt->rowCount() === 0) {
                http_response_code(404);
                echo json_encode([
                    "status" => "not found",
                    "message" => "No se encontró ningún ingreso con el ID {$id} para actualizar."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            // Validar campos a actualizar
            $fecha = trim($datos['fecha'] ?? '');
            $categoria = trim($datos['categoria'] ?? '');
            $descripcion = trim($datos['descripcion'] ?? '');
            $monto = $datos['monto'] ?? null;

            if (empty($fecha) || empty($categoria) || $monto === null || $monto === '') {
                http_response_code(400);
                echo json_encode([
                    "status" => "error",
                    "message" => "Los campos 'fecha', 'categoria' y 'monto' son obligatorios para actualizar."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            if (!is_numeric($monto) || (float)$monto < 0) {
                http_response_code(400);
                echo json_encode([
                    "status" => "error",
                    "message" => "El campo 'monto' debe ser un valor numérico positivo."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            // Actualización con sentencia preparada
            $sql = "UPDATE ingresos 
                    SET fecha = :fecha, categoria = :categoria, descripcion = :descripcion, monto = :monto 
                    WHERE id_ingreso = :id";
            $stmt = $conexion->prepare($sql);
            $stmt->execute([
                ':fecha' => $fecha,
                ':categoria' => $categoria,
                ':descripcion' => $descripcion,
                ':monto' => $monto,
                ':id' => $id
            ]);

            http_response_code(200);
            echo json_encode([
                "status" => "success",
                "message" => "Ingreso actualizado correctamente en el sistema."
            ], JSON_UNESCAPED_UNICODE);
            break;

        // 4. ELIMINAR (DELETE): Borra un registro por su ID     
        case 'DELETE':
            
            $id = isset($_GET['id_ingreso']) ? filter_var($_GET['id_ingreso'], FILTER_VALIDATE_INT) : null;

            if (!$id) {
                $cuerpo = file_get_contents('php://input');
                $datos = json_decode($cuerpo, true);
                if ($datos && isset($datos['id_ingreso'])) {
                    $id = filter_var($datos['id_ingreso'], FILTER_VALIDATE_INT);
                }
            }

            if (!$id || $id <= 0) {
                http_response_code(400);
                echo json_encode([
                    "status" => "error",
                    "message" => "El identificador 'id_ingreso' es obligatorio para eliminar."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            // Verificar si el registro existe
            $checkStmt = $conexion->prepare("SELECT id_ingreso FROM ingresos WHERE id_ingreso = :id");
            $checkStmt->execute([':id' => $id]);
            if ($checkStmt->rowCount() === 0) {
                http_response_code(404);
                echo json_encode([
                    "status" => "not found",
                    "message" => "No se encontró ningún ingreso con el ID {$id} para eliminar."
                ], JSON_UNESCAPED_UNICODE);
                exit;
            }

            // Eliminar con sentencia preparada
            $stmt = $conexion->prepare("DELETE FROM ingresos WHERE id_ingreso = :id");
            $stmt->execute([':id' => $id]);

            http_response_code(200);
            echo json_encode([
                "status" => "success",
                "message" => "Ingreso eliminado correctamente del sistema."
            ], JSON_UNESCAPED_UNICODE);
            break;

        // Método no permitido

        default:
            http_response_code(405);
            echo json_encode([
                "status" => "error",
                "message" => "Método HTTP no permitido. Use GET, POST, PUT o DELETE."
            ], JSON_UNESCAPED_UNICODE);
            break;
    }

} catch (PDOException $e) {
    http_response_code(500);
    echo json_encode([
        "status" => "error",
        "message" => "Error interno en el servidor: " . $e->getMessage()
    ], JSON_UNESCAPED_UNICODE);
}
