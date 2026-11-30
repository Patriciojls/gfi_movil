<?php
// Clase ConexionBD para la conexión a la base de datos usando mysqli.
class ConexionBD {
    // Atributos de configuración para la base de datos
    private $db_host = "localhost";
    private $db_user = "root";
    private $db_password = "";
    private $db_name = "gfi_deudas_bd";
    private $charset = "utf8";

    private $connection;

    public function __construct() {
        $this->connection = new mysqli(
            $this->db_host,
            $this->db_user,
            $this->db_password,
            $this->db_name
        );

        if ($this->connection->connect_errno) {
            http_response_code(500);
            echo json_encode([
                "status" => "error",
                "message" => "Error de conexión a la base de datos: " . $this->connection->connect_error
            ]);
            exit();
        }

        $this->connection->set_charset($this->charset);
    }

    public function getConnection() {
        return $this->connection;
    }
}
?>