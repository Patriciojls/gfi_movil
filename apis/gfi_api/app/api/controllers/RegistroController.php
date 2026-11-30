<?php
require_once __DIR__ . '/ClienteApi.php';

class RegistroController extends ClienteApi {
    // Manda nombre, correo y contrasena al endpoint de registro (no lleva token)
    public function create(array $datos) {
        return $this->enviar('POST', 'api_registro.php', $datos);
    }
}
?>
