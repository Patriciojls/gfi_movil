<?php
// crear.php - POST: registra un nuevo egreso (recibe JSON)
require __DIR__ . "/../conexion.php";
require __DIR__ . "/validar_egreso.php";
exigir_metodo("POST");

$d = json_decode(file_get_contents("php://input"), true);
if (!is_array($d)) {
    responder(400, ["ok" => false, "mensaje" => "El cuerpo debe ser un JSON válido"]);
}

$error = validar_egreso($d);
if ($error) {
    responder(400, ["ok" => false, "mensaje" => $error]);
}

try {
    $stmt = $pdo->prepare("INSERT INTO egresos (fecha, categoria, descripcion, monto) VALUES (?, ?, ?, ?)");
    $stmt->execute([$d["fecha"], trim($d["categoria"]), trim($d["descripcion"]), $d["monto"]]);

    responder(201, [
        "ok" => true,
        "mensaje" => "Egreso registrado correctamente",
        "id" => (int)$pdo->lastInsertId()
    ]);
} catch (PDOException $e) {
    responder(500, ["ok" => false, "mensaje" => "Error al registrar el egreso"]);
}
