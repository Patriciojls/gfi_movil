<?php
// eliminar.php?id=1 - DELETE: elimina un egreso por su id
require __DIR__ . "/../conexion.php";
require __DIR__ . "/validar_egreso.php";
exigir_metodo("DELETE");

$id = $_GET["id"] ?? null;
if (!$id || !ctype_digit((string)$id)) {
    responder(400, ["ok" => false, "mensaje" => "Falta el parámetro id o no es válido"]);
}

try {
    $stmt = $pdo->prepare("DELETE FROM egresos WHERE id = ?");
    $stmt->execute([$id]);

    if ($stmt->rowCount() === 0) {
        responder(404, ["ok" => false, "mensaje" => "Egreso no encontrado"]);
    }
    responder(200, ["ok" => true, "mensaje" => "Egreso eliminado correctamente"]);
} catch (PDOException $e) {
    responder(500, ["ok" => false, "mensaje" => "Error al eliminar el egreso"]);
}
