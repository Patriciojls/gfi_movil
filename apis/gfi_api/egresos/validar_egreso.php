<?php
// validar_egreso.php - Valida los campos de un egreso.
// Devuelve un texto de error o null si todo está bien
function validar_egreso($d) {
    foreach (["fecha", "categoria", "descripcion", "monto"] as $campo) {
        if (!isset($d[$campo]) || trim((string)$d[$campo]) === "") {
            return "El campo '$campo' es obligatorio";
        }
    }
    if (!fecha_valida($d["fecha"])) {
        return "La fecha debe tener el formato AAAA-MM-DD";
    }
    if (!is_numeric($d["monto"]) || $d["monto"] <= 0) {
        return "El monto debe ser un número mayor a 0";
    }
    return null;
}
