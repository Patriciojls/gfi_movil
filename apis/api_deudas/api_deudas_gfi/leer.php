<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include 'conexion.php';

$conexion = new ConexionBD();
$conn = $conexion->getConnection();

$query = "SELECT * FROM deudas ORDER BY idDeuda DESC";
$result = $conn->query($query);

$deudas = array();

if ($result->num_rows > 0) {
    while($row = $result->fetch_assoc()) {
        $deuda_item = array(
            "idDeuda" => (int)$row["idDeuda"],
            "idUsuario" => (int)$row["idUsuario"],
            "nombreDeuda" => $row["nombreDeuda"],
            "montoTotal" => (float)$row["montoTotal"],
            "saldoPendiente" => (float)$row["saldoPendiente"],
            "tasaInteresAnual" => (float)$row["tasaInteresAnual"],
            "pagoMensual" => (float)$row["pagoMensual"],
            "mesesRestantes" => (int)$row["mesesRestantes"],
            "fechaProximoPago" => $row["fechaProximoPago"]
        );
        array_push($deudas, $deuda_item);
    }
}

http_response_code(200);
echo json_encode($deudas);
?>