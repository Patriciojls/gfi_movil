<?php
// crear.php - POST: registra una nueva deuda (recibe JSON)
require __DIR__ . "/../conexion.php";
require __DIR__ . "/validar_deuda.php";
exigir_metodo("POST");

$d = leer_json();
if ($d === null) {
    responder(400, ["mensaje" => "El cuerpo debe ser un JSON válido"]);
}

$error = validar_deuda($d);
if ($error) {
    responder(400, ["mensaje" => $error]);
}

try {
    $stmt = $pdo->prepare(
        "INSERT INTO deudas (idUsuario, nombreDeuda, montoTotal, saldoPendiente, tasaInteresAnual, pagoMensual, mesesRestantes, fechaProximoPago)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
    );
    $stmt->execute([
        (int)($d["idUsuario"] ?? 1),
        trim($d["nombreDeuda"]),
        $d["montoTotal"],
        $d["saldoPendiente"],
        $d["tasaInteresAnual"],
        $d["pagoMensual"],
        (int)$d["mesesRestantes"],
        $d["fechaProximoPago"],
    ]);

    responder(201, [
        "mensaje" => "Deuda registrada correctamente.",
        "idDeuda" => (int)$pdo->lastInsertId()
    ]);
} catch (PDOException $e) {
    responder(500, ["mensaje" => "No se pudo registrar la deuda."]);
}
