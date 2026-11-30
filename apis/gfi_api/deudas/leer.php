<?php
// leer.php - GET: devuelve todas las deudas (más recientes primero)
require __DIR__ . "/../conexion.php";
require __DIR__ . "/validar_deuda.php";
exigir_metodo("GET");

try {
    $filas = $pdo->query("SELECT * FROM deudas ORDER BY idDeuda DESC")->fetchAll();
    // La app espera una lista directa: [ {...}, {...} ]
    responder(200, array_map("formatear_deuda", $filas));
} catch (PDOException $e) {
    responder(500, ["mensaje" => "Error al consultar las deudas"]);
}
