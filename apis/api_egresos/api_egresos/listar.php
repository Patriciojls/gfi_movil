<?php
// listar.php - GET: devuelve todos los egresos (más recientes primero)
require "conexion.php";
exigir_metodo("GET");

try {
    $stmt = $pdo->query("SELECT id, fecha, categoria, descripcion, monto FROM egresos ORDER BY fecha DESC, id DESC");
    responder(200, ["ok" => true, "datos" => $stmt->fetchAll()]);
} catch (PDOException $e) {
    responder(500, ["ok" => false, "mensaje" => "Error al consultar los egresos"]);
}
