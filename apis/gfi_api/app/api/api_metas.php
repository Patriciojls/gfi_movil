<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . "/../models/Meta.php";
require_once __DIR__ . "/TokenJWT.php";

class ApiMetas {
    private $modelo;

    public function __construct() {
        $this->modelo = new Meta();
    }

    //Metodo GET (todas)
    public function getAllMetas($idUsuario) {
        $metas = $this->modelo->listarPorUsuario($idUsuario);

        // Sin metas registradas
        if (count($metas) === 0) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "No se encontró ninguna meta registrada para este usuario.",
                "data" => []
            ];
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $metas
        ];
    }

    //Metodo GET (una)
    public function getMeta($idMeta, $idUsuario) {

        // Validar que el identificador sea un entero
        if (!$this->idValido($idMeta)) {
            return $this->idInvalido();
        }

        // Status 404 si no existe o es de otro usuario
        $meta = $this->modelo->obtenerPorId((int) $idMeta, $idUsuario);
        if ($meta === null) {
            return $this->noEncontrada();
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $meta
        ];
    }

    //Metodo POST
    public function registerMeta($data, $idUsuario) {

        // Validar si el arreglo es mandado en formato JSON
        if (!$data || !is_array($data)) {
            return $this->jsonInvalido();
        }

        // Establecer los campos que se van a mandar a la base de datos
        [$titulo, $actual, $total, $fecha] = $this->leerCampos($data);

        // Validar los datos con las reglas del modelo
        $error = $this->modelo->validarDatos($titulo, $actual, $total, $fecha);
        if ($error !== null) {
            http_response_code(400);
            return [
                "status" => "error",
                "message" => $error
            ];
        }

        // Guardar la meta
        $idMeta = $this->modelo->crear($idUsuario, $titulo, $actual, $total, $fecha);

        http_response_code(201);
        return [
            "status" => "success",
            "message" => "Meta creada correctamente.",
            "data" => ["id" => $idMeta]
        ];
    }

    //Metodo PUT
    public function updateMeta($idMeta, $data, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idMeta)) {
            return $this->idInvalido();
        }

        // Validar si el arreglo es mandado en formato JSON
        if (!$data || !is_array($data)) {
            return $this->jsonInvalido();
        }

        [$titulo, $actual, $total, $fecha] = $this->leerCampos($data);

        // Validar los datos con las reglas del modelo
        $error = $this->modelo->validarDatos($titulo, $actual, $total, $fecha);
        if ($error !== null) {
            http_response_code(400);
            return [
                "status" => "error",
                "message" => $error
            ];
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idMeta, $idUsuario)) {
            return $this->noEncontrada();
        }

        // Actualizar la meta
        if ($this->modelo->actualizar((int) $idMeta, $idUsuario, $titulo, $actual, $total, $fecha)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Meta actualizada correctamente."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo actualizar la meta."
        ];
    }

    //Metodo DELETE
    public function deleteMeta($idMeta, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idMeta)) {
            return $this->idInvalido();
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idMeta, $idUsuario)) {
            return $this->noEncontrada();
        }

        // Eliminar la meta
        if ($this->modelo->eliminar((int) $idMeta, $idUsuario)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Meta eliminada correctamente."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo eliminar la meta."
        ];
    }

    private function leerCampos($data) {
        return [
            trim((string) ($data["titulo"] ?? "")),
            $data["actual"] ?? 0,
            $data["total"] ?? null,
            trim((string) ($data["fecha"] ?? ""))
        ];
    }

    private function idValido($id) {
        return filter_var($id, FILTER_VALIDATE_INT) !== false && (int) $id > 0;
    }

    private function idInvalido() {
        http_response_code(400);
        return [
            "status" => "error",
            "message" => "El idMeta es obligatorio y debe ser un número entero."
        ];
    }

    private function jsonInvalido() {
        http_response_code(400);
        return [
            "status" => "error",
            "message" => "La petición debe mandarse en formato JSON."
        ];
    }

    private function noEncontrada() {
        http_response_code(404);
        return [
            "status" => "error",
            "message" => "La meta no existe."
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

    $metas = new ApiMetas();

    $metodo = $_SERVER["REQUEST_METHOD"];
    $idMeta = $_GET["idMeta"] ?? null;

    // Enrutar según el método HTTP
    if ($metodo == "GET") {
        echo json_encode(
            $idMeta === null
                ? $metas->getAllMetas($idUsuario)
                : $metas->getMeta($idMeta, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "POST") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $metas->registerMeta($data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "PUT") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $metas->updateMeta($idMeta, $data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "DELETE") {
        echo json_encode(
            $metas->deleteMeta($idMeta, $idUsuario),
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
    error_log("api_metas: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        "status" => "error",
        "message" => "Error interno del servidor."
    ], JSON_UNESCAPED_UNICODE);
}
?>
