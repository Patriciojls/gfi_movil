<?php
// validar_deuda.php - Valida los datos de una deuda.
// Devuelve un texto de error o null si todo está bien
function validar_deuda($d) {
    if (!isset($d["nombreDeuda"]) || trim((string)$d["nombreDeuda"]) === "") {
        return "El campo 'nombreDeuda' es obligatorio";
    }
    foreach (["montoTotal", "saldoPendiente", "tasaInteresAnual", "pagoMensual"] as $campo) {
        if (!isset($d[$campo]) || !is_numeric($d[$campo]) || $d[$campo] < 0) {
            return "El campo '$campo' debe ser un número mayor o igual a 0";
        }
    }
    if (!isset($d["mesesRestantes"]) || filter_var($d["mesesRestantes"], FILTER_VALIDATE_INT) === false) {
        return "El campo 'mesesRestantes' debe ser un número entero";
    }
    if (!isset($d["fechaProximoPago"]) || !fecha_valida($d["fechaProximoPago"])) {
        return "La fecha 'fechaProximoPago' debe tener el formato AAAA-MM-DD";
    }
    return null;
}

// Convierte una fila de la base en el formato que espera la app
function formatear_deuda($fila) {
    return [
        "idDeuda"          => (int)$fila["idDeuda"],
        "idUsuario"        => (int)$fila["idUsuario"],
        "nombreDeuda"      => $fila["nombreDeuda"],
        "montoTotal"       => (float)$fila["montoTotal"],
        "saldoPendiente"   => (float)$fila["saldoPendiente"],
        "tasaInteresAnual" => (float)$fila["tasaInteresAnual"],
        "pagoMensual"      => (float)$fila["pagoMensual"],
        "mesesRestantes"   => (int)$fila["mesesRestantes"],
        "fechaProximoPago" => $fila["fechaProximoPago"],
    ];
}
