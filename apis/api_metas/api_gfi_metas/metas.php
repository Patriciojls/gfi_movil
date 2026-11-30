<?php
require_once 'conexion.php';

$metodo = $_SERVER['REQUEST_METHOD'];
$datos = json_decode(file_get_contents("php://input"), true);
if (!is_array($datos)) {
    $datos = $_POST;
}

if ($metodo === 'GET') {
    $resultado = $conexion->query("SELECT * FROM metas_ahorro ORDER BY id DESC");
    $metas = [];
    while ($fila = $resultado->fetch_assoc()) {
        $fila['id'] = (int)$fila['id'];
        $fila['actual'] = (float)$fila['actual'];
        $fila['total'] = (float)$fila['total'];
        $metas[] = $fila;
    }
    echo json_encode($metas);
} elseif ($metodo === 'POST') {
    $titulo = $conexion->real_escape_string($datos['titulo'] ?? '');
    $actual = (float)($datos['actual'] ?? 0);
    $total = (float)($datos['total'] ?? 0);
    $fecha = $conexion->real_escape_string($datos['fecha'] ?? '');

    $sql = "INSERT INTO metas_ahorro (titulo, actual, total, fecha) VALUES ('$titulo', $actual, $total, '$fecha')";
    if ($conexion->query($sql)) {
        http_response_code(201);
        echo json_encode(["mensaje" => "Meta creada", "id" => $conexion->insert_id]);
    } else {
        http_response_code(500);
        echo json_encode(["error" => $conexion->error]);
    }
} elseif ($metodo === 'PUT') {
    $id = (int)($_GET['id'] ?? $datos['id'] ?? 0);
    $titulo = $conexion->real_escape_string($datos['titulo'] ?? '');
    $actual = (float)($datos['actual'] ?? 0);
    $total = (float)($datos['total'] ?? 0);
    $fecha = $conexion->real_escape_string($datos['fecha'] ?? '');

    $sql = "UPDATE metas_ahorro SET titulo='$titulo', actual=$actual, total=$total, fecha='$fecha' WHERE id=$id";
    if ($conexion->query($sql)) {
        echo json_encode(["mensaje" => "Meta actualizada"]);
    } else {
        http_response_code(500);
        echo json_encode(["error" => $conexion->error]);
    }
} elseif ($metodo === 'DELETE') {
    $id = (int)($_GET['id'] ?? $datos['id'] ?? 0);
    if ($conexion->query("DELETE FROM metas_ahorro WHERE id=$id")) {
        echo json_encode(["mensaje" => "Meta eliminada"]);
    } else {
        http_response_code(500);
        echo json_encode(["error" => $conexion->error]);
    }
}

?>