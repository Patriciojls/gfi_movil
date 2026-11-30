<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . "/../models/Ingreso.php";
require_once __DIR__ . "/TokenJWT.php";

class ApiIngresos {
    private $modelo;

    public function __construct() {
        $this->modelo = new Ingreso();
    }

    //Metodo GET (todos)
    public function getAllIngresos($idUsuario) {
        $ingresos = $this->modelo->listarPorUsuario($idUsuario);

        // Sin ingresos registrados
        if (count($ingresos) === 0) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "No se encontró ningún ingreso registrado para este usuario.",
                "data" => []
            ];
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $ingresos
        ];
    }

    //Metodo GET (uno)
    public function getIngreso($idIngreso, $idUsuario) {

        // Validar que el identificador sea un entero
        if (!$this->idValido($idIngreso)) {
            return $this->idInvalido();
        }

        // Status 404 si no existe o es de otro usuario
        $ingreso = $this->modelo->obtenerPorId((int) $idIngreso, $idUsuario);
        if ($ingreso === null) {
            return $this->noEncontrado();
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $ingreso
        ];
    }

    //Metodo POST
    public function registerIngreso($data, $idUsuario) {

        // Validar si el arreglo es mandado en formato JSON
        if (!$data || !is_array($data)) {
            return $this->jsonInvalido();
        }

        // Establecer los campos que se van a mandar a la base de datos
        [$fecha, $categoria, $descripcion, $monto] = $this->leerCampos($data);

        // Validar los datos con las reglas del modelo
        $error = $this->modelo->validarDatos($fecha, $categoria, $descripcion, $monto);
        if ($error !== null) {
            http_response_code(400);
            return [
                "status" => "error",
                "message" => $error
            ];
        }

        // Guardar el ingreso
        $idIngreso = $this->modelo->crear($idUsuario, $fecha, $categoria, $descripcion, $monto);

        http_response_code(201);
        return [
            "status" => "success",
            "message" => "Ingreso registrado correctamente en el sistema.",
            "data" => ["id_ingreso" => $idIngreso]
        ];
    }

    //Metodo PUT
    public function updateIngreso($idIngreso, $data, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idIngreso)) {
            return $this->idInvalido();
        }

        // Validar si el arreglo es mandado en formato JSON
        if (!$data || !is_array($data)) {
            return $this->jsonInvalido();
        }

        [$fecha, $categoria, $descripcion, $monto] = $this->leerCampos($data);

        // Validar los datos con las reglas del modelo
        $error = $this->modelo->validarDatos($fecha, $categoria, $descripcion, $monto);
        if ($error !== null) {
            http_response_code(400);
            return [
                "status" => "error",
                "message" => $error
            ];
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idIngreso, $idUsuario)) {
            return $this->noEncontrado();
        }

        // Actualizar el ingreso
        if ($this->modelo->actualizar((int) $idIngreso, $idUsuario, $fecha, $categoria, $descripcion, $monto)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Ingreso actualizado correctamente en el sistema."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo actualizar el ingreso."
        ];
    }

    //Metodo DELETE
    public function deleteIngreso($idIngreso, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idIngreso)) {
            return $this->idInvalido();
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idIngreso, $idUsuario)) {
            return $this->noEncontrado();
        }

        // Eliminar el ingreso
        if ($this->modelo->eliminar((int) $idIngreso, $idUsuario)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Ingreso eliminado correctamente del sistema."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo eliminar el ingreso."
        ];
    }

    private function leerCampos($data) {
        return [
            trim((string) ($data["fecha"] ?? "")),
            trim((string) ($data["categoria"] ?? "")),
            trim((string) ($data["descripcion"] ?? "")),
            isset($data["monto"]) ? trim((string) $data["monto"]) : ""
        ];
    }

    private function idValido($id) {
        return filter_var($id, FILTER_VALIDATE_INT) !== false && (int) $id > 0;
    }

    private function idInvalido() {
        http_response_code(400);
        return [
            "status" => "error",
            "message" => "El idIngreso es obligatorio y debe ser un número entero."
        ];
    }

    private function jsonInvalido() {
        http_response_code(400);
        return [
            "status" => "error",
            "message" => "La petición debe mandarse en formato JSON."
        ];
    }

    private function noEncontrado() {
        http_response_code(404);
        return [
            "status" => "error",
            "message" => "El ingreso no existe."
        ];
    }
}


try {
    // Validar el token
    $headers = array_change_key_case(getallheaders(), CASE_LOWER);
    $authHeader = $headers["authorization"] ?? null;

    $jwt = new TokenJWT();
    $validacion = $jwt->validar($authHeader);

    if (!$validacion["status"]) {
        http_response_code($validacion["codigo"]);
        echo json_encode([
            "status" => "error",
            "message" => $validacion["error"]
        ], JSON_UNESCAPED_UNICODE);
        exit();
    }

    // El usuario siempre sale del token
    $idUsuario = (int) $validacion["datos"]->idUsuario;

    $ingresos = new ApiIngresos();

    $metodo = $_SERVER["REQUEST_METHOD"];
    $idIngreso = $_GET["idIngreso"] ?? null;

    // Enrutar según el método HTTP
    if ($metodo == "GET") {
        echo json_encode(
            $idIngreso === null
                ? $ingresos->getAllIngresos($idUsuario)
                : $ingresos->getIngreso($idIngreso, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "POST") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $ingresos->registerIngreso($data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "PUT") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $ingresos->updateIngreso($idIngreso, $data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "DELETE") {
        echo json_encode(
            $ingresos->deleteIngreso($idIngreso, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else {
        http_response_code(405);
        echo json_encode([
            "status" => "error",
            "message" => "Método HTTP no permitido."
        ], JSON_UNESCAPED_UNICODE);
    }
} catch (Throwable $e) {
    error_log("api_ingresos: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        "status" => "error",
        "message" => "Error interno del servidor."
    ], JSON_UNESCAPED_UNICODE);
}
?>
