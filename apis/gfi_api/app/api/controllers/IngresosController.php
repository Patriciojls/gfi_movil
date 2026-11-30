<?php
require_once __DIR__ . '/ClienteApi.php';

// Llamadas a la API de ingresos
class IngresosController extends ClienteApi {
    public function index() {
        return $this->enviar('GET', 'api_ingresos.php');
    }

    public function show($id) {
        return $this->enviar('GET', 'api_ingresos.php?idIngreso=' . $id);
    }

    public function create(array $datos) {
        return $this->enviar('POST', 'api_ingresos.php', $datos);
    }

    public function update(array $datos, $id = '') {
        return $this->enviar('PUT', 'api_ingresos.php?idIngreso=' . $id, $datos);
    }

    public function delete($id) {
        return $this->enviar('DELETE', 'api_ingresos.php?idIngreso=' . $id);
    }
}
?>
