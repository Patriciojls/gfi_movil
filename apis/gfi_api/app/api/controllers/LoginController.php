<?php
require_once __DIR__ . '/ClienteApi.php';

class LoginController extends ClienteApi {
    // Manda correo y contrasena al endpoint de login
    public function login(array $datos) {
        return $this->enviar('POST', 'api_login.php', $datos);
    }
}
?>
