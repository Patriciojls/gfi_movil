<?php
require_once __DIR__ . '/ClienteApi.php';

// Llamadas a la API de deudas
class DeudasController extends ClienteApi {
    public function index() {
        return $this->enviar('GET', 'api_deudas.php');
    }

    public function show($id) {
        return $this->enviar('GET', 'api_deudas.php?idDeuda=' . $id);
    }

    public function create(array $datos) {
        return $this->enviar('POST', 'api_deudas.php', $datos);
    }

    public function update(array $datos, $id = '') {
        return $this->enviar('PUT', 'api_deudas.php?idDeuda=' . $id, $datos);
    }

    public function delete($id) {
        return $this->enviar('DELETE', 'api_deudas.php?idDeuda=' . $id);
    }
}
?>
