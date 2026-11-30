<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: PUT");

include 'conexion.php';

$conexion = new ConexionBD();
$conn = $conexion->getConnection();

$data = json_decode(file_get_contents("php://input"));

if(!empty($data->idDeuda)) {
    $query = "UPDATE deudas SET nombreDeuda=?, saldoPendiente=?, pagoMensual=? WHERE idDeuda=?";
    $stmt = $conn->prepare($query);
    
    $stmt->bind_param("sdii", 
        $data->nombreDeuda, 
        $data->saldoPendiente, 
        $data->pagoMensual, 
        $data->idDeuda
    );
    
    if($stmt->execute()) {
        http_response_code(200);
        echo json_encode(["mensaje" => "Deuda actualizada correctamente."]);
    } else {
        http_response_code(503);
        echo json_encode(["mensaje" => "No se pudo actualizar."]);
    }
    $stmt->close();
} else {
    http_response_code(400);
    echo json_encode(["mensaje" => "ID de deuda no proporcionado."]);
}
?>