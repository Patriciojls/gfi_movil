<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");

include 'conexion.php';

$conexion = new ConexionBD();
$conn = $conexion->getConnection();

$data = json_decode(file_get_contents("php://input"));

if(!empty($data->nombreDeuda)) {
    $query = "INSERT INTO deudas (idUsuario, nombreDeuda, montoTotal, saldoPendiente, tasaInteresAnual, pagoMensual, mesesRestantes, fechaProximoPago) 
              VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
    
    $stmt = $conn->prepare($query);
    
    // "isddddis" indica el tipo de dato: i=integer, s=string, d=double/decimal
    $stmt->bind_param("isddddis", 
        $data->idUsuario, 
        $data->nombreDeuda, 
        $data->montoTotal, 
        $data->saldoPendiente, 
        $data->tasaInteresAnual, 
        $data->pagoMensual, 
        $data->mesesRestantes, 
        $data->fechaProximoPago
    );
    
    if($stmt->execute()) {
        http_response_code(201);
        echo json_encode(["mensaje" => "Deuda registrada correctamente."]);
    } else {
        http_response_code(503);
        echo json_encode(["mensaje" => "No se pudo registrar la deuda."]);
    }
    $stmt->close();
} else {
    http_response_code(400);
    echo json_encode(["mensaje" => "Datos incompletos."]);
}
?>