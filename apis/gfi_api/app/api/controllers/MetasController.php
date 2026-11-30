<?php
require_once __DIR__ . '/ClienteApi.php';

// Llamadas a la API de metas de ahorro
class MetasController extends ClienteApi {
    public function index() {
        return $this->enviar('GET', 'api_metas.php');
    }

    public function show($id) {
        return $this->enviar('GET', 'api_metas.php?idMeta=' . $id);
    }

    public function create(array $datos) {
        return $this->enviar('POST', 'api_metas.php', $datos);
    }

    public function update(array $datos, $id = '') {
        return $this->enviar('PUT', 'api_metas.php?idMeta=' . $id, $datos);
    }

    public function delete($id) {
        return $this->enviar('DELETE', 'api_metas.php?idMeta=' . $id);
    }
}
?>
