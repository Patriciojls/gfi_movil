<?php

header("Content-Type: application/json; charset=UTF-8");

require_once __DIR__ . "/../models/Reporte.php";
require_once __DIR__ . "/TokenJWT.php";

class ApiReportes {
    private $modelo;

    public function __construct() {
        $this->modelo = new Reporte();
    }

    //Metodo GET (todos)
    public function getAllReportes($idUsuario) {
        $reportes = $this->modelo->listarPorUsuario($idUsuario);

        // Sin reportes registrados
        if (count($reportes) === 0) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "No se encontró ningún reporte registrado para este usuario.",
                "data" => []
            ];
        }

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $reportes
        ];
    }

    //Metodo GET (uno) - incluye el resumen calculado con ingresos y egresos
    public function getReporte($idReporte, $idUsuario) {

        // Validar que el identificador sea un entero
        if (!$this->idValido($idReporte)) {
            return $this->idInvalido();
        }

        // Status 404 si no existe o es de otro usuario
        $reporte = $this->modelo->obtenerPorId((int) $idReporte, $idUsuario);
        if ($reporte === null) {
            return $this->noEncontrado();
        }

        $reporte["resumen"] = $this->modelo->calcularResumen(
            $idUsuario,
            $reporte["tipo"],
            $reporte["fecha_inicio"],
            $reporte["fecha_fin"]
        );

        http_response_code(200);
        return [
            "status" => "success",
            "data" => $reporte
        ];
    }

    //Metodo POST
    public function registerReporte($data, $idUsuario) {

        // Validar si el arreglo es mandado en formato JSON
        if (!$data || !is_array($data)) {
            return $this->jsonInvalido();
        }

        // Establecer los campos que se van a mandar a la base de datos
        [$titulo, $tipo, $inicio, $fin, $grafica, $observaciones] = $this->leerCampos($data);

        // Validar los datos con las reglas del modelo
        $error = $this->modelo->validarDatos($titulo, $tipo, $inicio, $fin, $grafica, $observaciones);
        if ($error !== null) {
            http_response_code(400);
            return [
                "status" => "error",
                "message" => $error
            ];
        }

        // Guardar el reporte
        $idReporte = $this->modelo->crear($idUsuario, $titulo, $tipo, $inicio, $fin, $grafica, $observaciones);

        http_response_code(201);
        return [
            "status" => "success",
            "message" => "Reporte creado correctamente.",
            "data" => $this->modelo->obtenerPorId($idReporte, $idUsuario)
        ];
    }

    //Metodo PUT
    public function updateReporte($idReporte, $data, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idReporte)) {
            return $this->idInvalido();
        }

        // Validar si el arreglo es mandado en formato JSON
        if (!$data || !is_array($data)) {
            return $this->jsonInvalido();
        }

        [$titulo, $tipo, $inicio, $fin, $grafica, $observaciones] = $this->leerCampos($data);

        // Validar los datos con las reglas del modelo
        $error = $this->modelo->validarDatos($titulo, $tipo, $inicio, $fin, $grafica, $observaciones);
        if ($error !== null) {
            http_response_code(400);
            return [
                "status" => "error",
                "message" => $error
            ];
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idReporte, $idUsuario)) {
            return $this->noEncontrado();
        }

        // Actualizar el reporte
        if ($this->modelo->actualizar((int) $idReporte, $idUsuario, $titulo, $tipo, $inicio, $fin, $grafica, $observaciones)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Reporte actualizado correctamente.",
                "data" => $this->modelo->obtenerPorId((int) $idReporte, $idUsuario)
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo actualizar el reporte."
        ];
    }

    //Metodo DELETE
    public function deleteReporte($idReporte, $idUsuario) {

        // Validar que el identificador sea obligatorio
        if (!$this->idValido($idReporte)) {
            return $this->idInvalido();
        }

        // Status 404 (no existe o es de otro usuario)
        if (!$this->modelo->perteneceAUsuario((int) $idReporte, $idUsuario)) {
            return $this->noEncontrado();
        }

        // Eliminar el reporte
        if ($this->modelo->eliminar((int) $idReporte, $idUsuario)) {
            http_response_code(200);
            return [
                "status" => "success",
                "message" => "Reporte eliminado correctamente."
            ];
        }

        http_response_code(500);
        return [
            "status" => "error",
            "message" => "No se pudo eliminar el reporte."
        ];
    }

    private function leerCampos($data) {
        return [
            trim((string) ($data["titulo"] ?? "")),
            trim((string) ($data["tipo"] ?? "")),
            trim((string) ($data["fecha_inicio"] ?? "")),
            trim((string) ($data["fecha_fin"] ?? "")),
            trim((string) ($data["tipo_grafica"] ?? "barras")),
            trim((string) ($data["observaciones"] ?? ""))
        ];
    }

    private function idValido($id) {
        return filter_var($id, FILTER_VALIDATE_INT) !== false && (int) $id > 0;
    }

    private function idInvalido() {
        http_response_code(400);
        return [
            "status" => "error",
            "message" => "El idReporte es obligatorio y debe ser un número entero."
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
            "message" => "El reporte no existe."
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

    $reportes = new ApiReportes();

    $metodo = $_SERVER["REQUEST_METHOD"];
    $idReporte = $_GET["idReporte"] ?? null;

    // Enrutar según el método HTTP
    if ($metodo == "GET") {
        echo json_encode(
            $idReporte === null
                ? $reportes->getAllReportes($idUsuario)
                : $reportes->getReporte($idReporte, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "POST") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $reportes->registerReporte($data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "PUT") {
        $data = json_decode(file_get_contents("php://input"), true);

        echo json_encode(
            $reportes->updateReporte($idReporte, $data, $idUsuario),
            JSON_UNESCAPED_UNICODE
        );
    } else if ($metodo == "DELETE") {
        echo json_encode(
            $reportes->deleteReporte($idReporte, $idUsuario),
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
    error_log("api_reportes: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        "status" => "error",
        "message" => "Error interno del servidor."
    ], JSON_UNESCAPED_UNICODE);
}
?>
