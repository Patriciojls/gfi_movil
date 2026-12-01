<?php
require_once __DIR__ . '/ClienteApi.php';

// Llamadas a la API de reportes
class ReportesController extends ClienteApi {
    public function index() {
        return $this->enviar('GET', 'api_reportes.php');
    }

    public function show($id) {
        return $this->enviar('GET', 'api_reportes.php?idReporte=' . $id);
    }

    public function create(array $datos) {
        return $this->enviar('POST', 'api_reportes.php', $datos);
    }

    public function update(array $datos, $id = '') {
        return $this->enviar('PUT', 'api_reportes.php?idReporte=' . $id, $datos);
    }

    public function delete($id) {
        return $this->enviar('DELETE', 'api_reportes.php?idReporte=' . $id);
    }
}
?>
