<?php
// listar.php - GET: devuelve todos los egresos (más recientes primero)
require __DIR__ . "/../conexion.php";
require __DIR__ . "/validar_egreso.php";
exigir_metodo("GET");

try {
    $stmt = $pdo->query("SELECT id, fecha, categoria, descripcion, monto FROM egresos ORDER BY fecha DESC, id DESC");
    responder(200, ["ok" => true, "datos" => $stmt->fetchAll()]);
} catch (PDOException $e) {
    responder(500, ["ok" => false, "mensaje" => "Error al consultar los egresos"]);
}
