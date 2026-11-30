<?php
// eliminar.php - DELETE: elimina una deuda (acepta JSON {"idDeuda": X} o ?idDeuda=X)
require __DIR__ . "/../conexion.php";
exigir_metodo("DELETE");

$d = leer_json() ?? [];
$id = filter_var($_GET["idDeuda"] ?? $d["idDeuda"] ?? null, FILTER_VALIDATE_INT);
if (!$id || $id <= 0) {
    responder(400, ["mensaje" => "ID de deuda no proporcionado o no válido."]);
}

try {
    $stmt = $pdo->prepare("DELETE FROM deudas WHERE idDeuda = ?");
    $stmt->execute([$id]);

    if ($stmt->rowCount() === 0) {
        responder(404, ["mensaje" => "Deuda no encontrada."]);
    }
    responder(200, ["mensaje" => "Deuda eliminada correctamente."]);
} catch (PDOException $e) {
    responder(500, ["mensaje" => "No se pudo eliminar."]);
}
