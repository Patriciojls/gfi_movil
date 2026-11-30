<?php
// metas.php - CRUD de metas de ahorro en un solo archivo
//   GET              -> lista todas las metas
//   POST   (JSON)    -> crea una meta
//   PUT    (JSON)    -> actualiza una meta (id en el JSON o ?id=X)
//   DELETE ?id=X     -> elimina una meta
require __DIR__ . "/../conexion.php";

// Valida los datos de una meta. Devuelve un texto de error o null
function validar_meta($d) {
    if (!isset($d["titulo"]) || trim((string)$d["titulo"]) === "") {
        return "El campo 'titulo' es obligatorio";
    }
    if (!isset($d["total"]) || !is_numeric($d["total"]) || $d["total"] <= 0) {
        return "El campo 'total' debe ser un número mayor a 0";
    }
    if (isset($d["actual"]) && (!is_numeric($d["actual"]) || $d["actual"] < 0)) {
        return "El campo 'actual' debe ser un número mayor o igual a 0";
    }
    if (!isset($d["fecha"]) || trim((string)$d["fecha"]) === "") {
        return "El campo 'fecha' es obligatorio";
    }
    return null;
}

$metodo = $_SERVER["REQUEST_METHOD"];
$datos  = leer_json() ?? $_POST;

try {
    if ($metodo === "GET") {
        $metas = [];
        foreach ($pdo->query("SELECT * FROM metas_ahorro ORDER BY id DESC") as $fila) {
            $fila["id"]     = (int)$fila["id"];
            $fila["actual"] = (float)$fila["actual"];
            $fila["total"]  = (float)$fila["total"];
            $metas[] = $fila;
        }
        // La app espera una lista directa: [ {...}, {...} ]
        responder(200, $metas);

    } elseif ($metodo === "POST") {
        $error = validar_meta($datos);
        if ($error) responder(400, ["error" => $error]);

        $stmt = $pdo->prepare("INSERT INTO metas_ahorro (titulo, actual, total, fecha) VALUES (?, ?, ?, ?)");
        $stmt->execute([trim($datos["titulo"]), $datos["actual"] ?? 0, $datos["total"], trim($datos["fecha"])]);
        responder(201, ["mensaje" => "Meta creada", "id" => (int)$pdo->lastInsertId()]);

    } elseif ($metodo === "PUT") {
        $id = filter_var($_GET["id"] ?? $datos["id"] ?? null, FILTER_VALIDATE_INT);
        if (!$id || $id <= 0) responder(400, ["error" => "Falta el 'id' de la meta o no es válido"]);

        $error = validar_meta($datos);
        if ($error) responder(400, ["error" => $error]);

        $existe = $pdo->prepare("SELECT id FROM metas_ahorro WHERE id = ?");
        $existe->execute([$id]);
        if (!$existe->fetch()) responder(404, ["error" => "Meta no encontrada"]);

        $stmt = $pdo->prepare("UPDATE metas_ahorro SET titulo = ?, actual = ?, total = ?, fecha = ? WHERE id = ?");
        $stmt->execute([trim($datos["titulo"]), $datos["actual"] ?? 0, $datos["total"], trim($datos["fecha"]), $id]);
        responder(200, ["mensaje" => "Meta actualizada"]);

    } elseif ($metodo === "DELETE") {
        $id = filter_var($_GET["id"] ?? $datos["id"] ?? null, FILTER_VALIDATE_INT);
        if (!$id || $id <= 0) responder(400, ["error" => "Falta el 'id' de la meta o no es válido"]);

        $stmt = $pdo->prepare("DELETE FROM metas_ahorro WHERE id = ?");
        $stmt->execute([$id]);
        if ($stmt->rowCount() === 0) responder(404, ["error" => "Meta no encontrada"]);
        responder(200, ["mensaje" => "Meta eliminada"]);

    } else {
        responder(405, ["error" => "Método no permitido"]);
    }
} catch (PDOException $e) {
    responder(500, ["error" => "Error en la base de datos"]);
}
