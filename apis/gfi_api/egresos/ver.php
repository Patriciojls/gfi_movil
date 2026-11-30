<?php
// ver.php?id=1 - GET: devuelve un egreso por su id
require __DIR__ . "/../conexion.php";
require __DIR__ . "/validar_egreso.php";
exigir_metodo("GET");

$id = $_GET["id"] ?? null;
if (!$id || !ctype_digit((string)$id)) {
    responder(400, ["ok" => false, "mensaje" => "Falta el parámetro id o no es válido"]);
}

try {
    $stmt = $pdo->prepare("SELECT id, fecha, categoria, descripcion, monto FROM egresos WHERE id = ?");
    $stmt->execute([$id]);
    $egreso = $stmt->fetch();

    if (!$egreso) {
        responder(404, ["ok" => false, "mensaje" => "Egreso no encontrado"]);
    }
    responder(200, ["ok" => true, "datos" => $egreso]);
} catch (PDOException $e) {
    responder(500, ["ok" => false, "mensaje" => "Error al consultar el egreso"]);
}
