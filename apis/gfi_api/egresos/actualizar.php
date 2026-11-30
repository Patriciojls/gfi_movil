<?php
// actualizar.php - PUT: modifica un egreso existente (recibe JSON con id)
require __DIR__ . "/../conexion.php";
require __DIR__ . "/validar_egreso.php";
exigir_metodo("PUT");

$d = json_decode(file_get_contents("php://input"), true);
if (!is_array($d)) {
    responder(400, ["ok" => false, "mensaje" => "El cuerpo debe ser un JSON válido"]);
}
if (!isset($d["id"]) || !ctype_digit((string)$d["id"])) {
    responder(400, ["ok" => false, "mensaje" => "Falta el campo 'id' o no es válido"]);
}

$error = validar_egreso($d);
if ($error) {
    responder(400, ["ok" => false, "mensaje" => $error]);
}

try {
    // Primero se comprueba que exista (MySQL no cuenta filas si no cambió ningún valor)
    $existe = $pdo->prepare("SELECT id FROM egresos WHERE id = ?");
    $existe->execute([$d["id"]]);
    if (!$existe->fetch()) {
        responder(404, ["ok" => false, "mensaje" => "Egreso no encontrado"]);
    }

    $stmt = $pdo->prepare("UPDATE egresos SET fecha = ?, categoria = ?, descripcion = ?, monto = ? WHERE id = ?");
    $stmt->execute([$d["fecha"], trim($d["categoria"]), trim($d["descripcion"]), $d["monto"], $d["id"]]);

    responder(200, ["ok" => true, "mensaje" => "Egreso actualizado correctamente"]);
} catch (PDOException $e) {
    responder(500, ["ok" => false, "mensaje" => "Error al actualizar el egreso"]);
}
