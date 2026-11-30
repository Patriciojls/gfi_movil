<?php
// actualizar.php - PUT: modifica TODOS los datos de una deuda (recibe JSON con idDeuda)
require __DIR__ . "/../conexion.php";
require __DIR__ . "/validar_deuda.php";
exigir_metodo("PUT");

$d = leer_json();
if ($d === null) {
    responder(400, ["mensaje" => "El cuerpo debe ser un JSON válido"]);
}

$id = filter_var($d["idDeuda"] ?? null, FILTER_VALIDATE_INT);
if (!$id || $id <= 0) {
    responder(400, ["mensaje" => "ID de deuda no proporcionado o no válido."]);
}

$error = validar_deuda($d);
if ($error) {
    responder(400, ["mensaje" => $error]);
}

try {
    // Se comprueba que exista (MySQL no cuenta filas si no cambió ningún valor)
    $existe = $pdo->prepare("SELECT idDeuda FROM deudas WHERE idDeuda = ?");
    $existe->execute([$id]);
    if (!$existe->fetch()) {
        responder(404, ["mensaje" => "Deuda no encontrada."]);
    }

    // Antes se usaba bind_param("sdii") y pagoMensual perdía los centavos.
    // Con PDO los decimales se guardan completos.
    $stmt = $pdo->prepare(
        "UPDATE deudas SET nombreDeuda = ?, montoTotal = ?, saldoPendiente = ?, tasaInteresAnual = ?,
                pagoMensual = ?, mesesRestantes = ?, fechaProximoPago = ?
         WHERE idDeuda = ?"
    );
    $stmt->execute([
        trim($d["nombreDeuda"]),
        $d["montoTotal"],
        $d["saldoPendiente"],
        $d["tasaInteresAnual"],
        $d["pagoMensual"],
        (int)$d["mesesRestantes"],
        $d["fechaProximoPago"],
        $id,
    ]);

    responder(200, ["mensaje" => "Deuda actualizada correctamente."]);
} catch (PDOException $e) {
    responder(500, ["mensaje" => "No se pudo actualizar."]);
}
