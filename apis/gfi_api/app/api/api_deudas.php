<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . "/../models/Deuda.php";
require_once __DIR__ . "/TokenJWT.php";

class ApiDeudas {
    private $modelo;

    public function __construct() {
        $this->modelo = new Deuda();
    }

    //Metodo GET (todas)
    public function getAllDeudas($idUsuario) {
        $deudas = $this->modelo->listarPorUsuario($idUsuario);

        // Sin deudas registradas
        if (count($deudas) === 0) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "No se encontró ninguna deuda registrada para este usuario.",
                "data" => []
            ];
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $deudas
        ];
    }

    //Metodo GET (una)
    public function getDeuda($idDeuda, $idUsuario) {

        // Validar que el identificador sea un entero
        if (!$this->idValido($idDeuda)) {
            return $this->idInvalido();
        }

        // Status 404 si no existe o es de otro usuario
        $deuda = $this->modelo->obtenerPorId((int) $idDeuda, $idUsuario);
        if ($deuda === null) {
            return $this->noEncontrada();
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $deuda
        ];
    }

    //Metodo POST
    public function registerDeuda($data, $idUsuario) {

        // Validar si el arreglo es mandado en formato JSON
        if (!$data || !is_array($data)) {
            return $this->jsonInvalido();
        }

        // Campos que se mandan a la base de datos (idUsuario NO se toma del body)
        $campos = $this->leerCampos($data);

        // Validar los datos con las reglas del modelo
        $error = $this->modelo->validarDatos($campos);
        if ($error !== null) {
            http_response_code(400);
            return [
                "status" => "error",
                "message" => $error
            ];
        }

        // Guardar la deuda
        $idDeuda = $this->modelo->crear($idUsuario, $campos);

        http_response_code(201);
        return [
            "status" => "success",
            "message" => "Deuda registrada correctamente.",
            "data" => ["idDeuda" => $idDeuda]
        ];
    }

    //Metodo PUT
    public function updateDeuda($idDeuda, $data, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idDeuda)) {
            return $this->idInvalido();
        }

        // Validar si el arreglo es mandado en formato JSON
        if (!$data || !is_array($data)) {
            return $this->jsonInvalido();
        }

        $campos = $this->leerCampos($data);

        // Validar los datos con las reglas del modelo
        $error = $this->modelo->validarDatos($campos);
        if ($error !== null) {
            http_response_code(400);
            return [
                "status" => "error",
                "message" => $error
            ];
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idDeuda, $idUsuario)) {
            return $this->noEncontrada();
        }

        // Actualizar la deuda
        if ($this->modelo->actualizar((int) $idDeuda, $idUsuario, $campos)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Deuda actualizada correctamente."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo actualizar la deuda."
        ];
    }

    //Metodo DELETE
    public function deleteDeuda($idDeuda, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idDeuda)) {
            return $this->idInvalido();
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idDeuda, $idUsuario)) {
            return $this->noEncontrada();
        }

        // Eliminar la deuda
        if ($this->modelo->eliminar((int) $idDeuda, $idUsuario)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Deuda eliminada correctamente."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo eliminar la deuda."
        ];
    }

    private function leerCampos($data) {
        return [
            "nombreDeuda" => trim((string) ($data["nombreDeuda"] ?? "")),
            "montoTotal" => $data["montoTotal"] ?? null,
            "saldoPendiente" => $data["saldoPendiente"] ?? null,
            "tasaInteresAnual" => $data["tasaInteresAnual"] ?? null,
            "pagoMensual" => $data["pagoMensual"] ?? null,
            "mesesRestantes" => $data["mesesRestantes"] ?? null,
            "fechaProximoPago" => trim((string) ($data["fechaProximoPago"] ?? ""))
        ];
    }

    private function idValido($id) {
        return filter_var($id, FILTER_VALIDATE_INT) !== false && (int) $id > 0;
    }

    private function idInvalido() {
        http_response_code(400);
        return [
            "status" => "error",
            "message" => "El idDeuda es obligatorio y debe ser un número entero."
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
            "message" => "La deuda no existe."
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

    $deudas = new ApiDeudas();

    $metodo = $_SERVER["REQUEST_METHOD"];
    $idDeuda = $_GET["idDeuda"] ?? null;

    // Enrutar según el método HTTP
    if ($metodo == "GET") {
        echo json_encode(
            $idDeuda === null
                ? $deudas->getAllDeudas($idUsuario)
                : $deudas->getDeuda($idDeuda, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "POST") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $deudas->registerDeuda($data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "PUT") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $deudas->updateDeuda($idDeuda, $data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "DELETE") {
        echo json_encode(
            $deudas->deleteDeuda($idDeuda, $idUsuario),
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
    error_log("api_deudas: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        "status" => "error",
        "message" => "Error interno del servidor."
    ], JSON_UNESCAPED_UNICODE);
}
?>
