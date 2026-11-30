<?php
require_once __DIR__ . '/ClienteApi.php';

// Llamadas a la API de egresos
class EgresosController extends ClienteApi {
    public function index() {
        return $this->enviar('GET', 'api_egresos.php');
    }

    public function show($id) {
        return $this->enviar('GET', 'api_egresos.php?idEgreso=' . $id);
    }

    public function create(array $datos) {
        return $this->enviar('POST', 'api_egresos.php', $datos);
    }

    public function update(array $datos, $id = '') {
        return $this->enviar('PUT', 'api_egresos.php?idEgreso=' . $id, $datos);
    }

    public function delete($id) {
        return $this->enviar('DELETE', 'api_egresos.php?idEgreso=' . $id);
    }
}
?>
