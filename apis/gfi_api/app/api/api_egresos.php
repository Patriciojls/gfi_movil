<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . "/../models/Egreso.php";
require_once __DIR__ . "/TokenJWT.php";

class ApiEgresos {
    private $modelo;

    public function __construct() {
        $this->modelo = new Egreso();
    }

    //Metodo GET (todos)
    public function getAllEgresos($idUsuario) {
        $egresos = $this->modelo->listarPorUsuario($idUsuario);

        // Sin egresos registrados
        if (count($egresos) === 0) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "No se encontró ningún egreso registrado para este usuario.",
                "data" => []
            ];
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $egresos
        ];
    }

    //Metodo GET (uno)
    public function getEgreso($idEgreso, $idUsuario) {

        // Validar que el identificador sea un entero
        if (!$this->idValido($idEgreso)) {
            return $this->idInvalido();
        }

        // Status 404 si no existe o es de otro usuario
        $egreso = $this->modelo->obtenerPorId((int) $idEgreso, $idUsuario);
        if ($egreso === null) {
            return $this->noEncontrado();
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $egreso
        ];
    }

    //Metodo POST
    public function registerEgreso($data, $idUsuario) {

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

        // Guardar el egreso
        $idEgreso = $this->modelo->crear($idUsuario, $fecha, $categoria, $descripcion, $monto);

        http_response_code(201);
        return [
            "status" => "success",
            "message" => "Egreso registrado correctamente en el sistema.",
            "data" => ["id" => $idEgreso]
        ];
    }

    //Metodo PUT
    public function updateEgreso($idEgreso, $data, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idEgreso)) {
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
        if (!$this->modelo->perteneceAUsuario((int) $idEgreso, $idUsuario)) {
            return $this->noEncontrado();
        }

        // Actualizar el egreso
        if ($this->modelo->actualizar((int) $idEgreso, $idUsuario, $fecha, $categoria, $descripcion, $monto)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Egreso actualizado correctamente en el sistema."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo actualizar el egreso."
        ];
    }

    //Metodo DELETE
    public function deleteEgreso($idEgreso, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idEgreso)) {
            return $this->idInvalido();
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idEgreso, $idUsuario)) {
            return $this->noEncontrado();
        }

        // Eliminar el egreso
        if ($this->modelo->eliminar((int) $idEgreso, $idUsuario)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Egreso eliminado correctamente del sistema."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo eliminar el egreso."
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
            "message" => "El idEgreso es obligatorio y debe ser un número entero."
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
            "message" => "El egreso no existe."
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

    $egresos = new ApiEgresos();

    $metodo = $_SERVER["REQUEST_METHOD"];
    $idEgreso = $_GET["idEgreso"] ?? null;

    // Enrutar según el método HTTP
    if ($metodo == "GET") {
        echo json_encode(
            $idEgreso === null
                ? $egresos->getAllEgresos($idUsuario)
                : $egresos->getEgreso($idEgreso, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "POST") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $egresos->registerEgreso($data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "PUT") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $egresos->updateEgreso($idEgreso, $data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "DELETE") {
        echo json_encode(
            $egresos->deleteEgreso($idEgreso, $idUsuario),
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
    error_log("api_egresos: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        "status" => "error",
        "message" => "Error interno del servidor."
    ], JSON_UNESCAPED_UNICODE);
}
?>
