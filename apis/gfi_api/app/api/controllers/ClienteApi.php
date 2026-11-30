<?php
require_once __DIR__ . '/../../../vendor/autoload.php';

use GuzzleHttp\Client;
use GuzzleHttp\Exception\ConnectException;

// Clase base para llamar a los endpoints con Guzzle
class ClienteApi {
    private $token;
    private $cliente;

    public function __construct($token = null) {
        $this->token = $token;
        $this->cliente = new Client([
            'base_uri' => 'http://localhost/gfi_api/app/api/',
            'timeout' => 5
        ]);
    }

    // Devuelve siempre un arreglo con codigo y datos
    protected function enviar($metodo, $endpoint, $json = null) {
        $opciones = [
            'headers' => ['Accept' => 'application/json'],
            'http_errors' => false
        ];

        if ($this->token) {
            $opciones['headers']['Authorization'] = 'Bearer ' . $this->token;
        }

        if ($json !== null) {
            $opciones['json'] = $json;
        }

        try {
            $respuesta = $this->cliente->request($metodo, $endpoint, $opciones);
        } catch (ConnectException $e) {
            return [
                'codigo' => 502,
                'datos' => ['status' => 'error', 'message' => 'No se pudo conectar con la API.']
            ];
        }

        $datos = json_decode((string) $respuesta->getBody(), true);

        if (!is_array($datos)) {
            return [
                'codigo' => 500,
                'datos' => ['status' => 'error', 'message' => 'Respuesta invalida de la API.']
            ];
        }

        return ['codigo' => $respuesta->getStatusCode(), 'datos' => $datos];
    }
}
?>
