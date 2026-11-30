<?php
// Conexion PDO a la base de la app movil (gfi_movil_db)
class ConexionBD {
    private $host = 'localhost';
    private $bd = 'gfi_movil_db';
    private $usuario = 'root';
    private $password = '';

    public function getConexion() {
        $conexion = new PDO(
            "mysql:host={$this->host};dbname={$this->bd};charset=utf8mb4",
            $this->usuario,
            $this->password
        );
        $conexion->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        $conexion->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
        return $conexion;
    }
}
?>
