<?php
require_once __DIR__ . '/../../vendor/autoload.php';

use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Firebase\JWT\ExpiredException;
use Firebase\JWT\SignatureInvalidException;
use Firebase\JWT\BeforeValidException;

class TokenJWT {
    private $claveSecreta = 'GFI-UTCH-2026_clave-jwt-app-movil_9f3c7a1e5b';
    private $algoritmo = 'HS256';

    // Crea un token valido por 1 hora
    public function generar($idUsuario, $rol) {
        $ahora = time();
        $payload = [
            'iat' => $ahora,
            'exp' => $ahora + 3600,
            'data' => [
                'idUsuario' => $idUsuario,
                'rol' => $rol
            ]
        ];

        return JWT::encode($payload, $this->claveSecreta, $this->algoritmo);
    }

    public function validar($authHeader) {
        if (!$authHeader || !preg_match('/Bearer\s(\S+)/i', $authHeader, $matches)) {
            return ['status' => false, 'codigo' => 401, 'error' => 'Acceso denegado, token no proporcionado.'];
        }

        try {
            $decoded = JWT::decode($matches[1], new Key($this->claveSecreta, $this->algoritmo));
            return ['status' => true, 'codigo' => 200, 'datos' => $decoded->data];
        } catch (ExpiredException $e) {
            return ['status' => false, 'codigo' => 401, 'error' => 'El token ha expirado.'];
        } catch (SignatureInvalidException $e) {
            return ['status' => false, 'codigo' => 401, 'error' => 'Firma del token inválida.'];
        } catch (BeforeValidException $e) {
            return ['status' => false, 'codigo' => 401, 'error' => 'El token aún no es válido.'];
        } catch (\Exception $e) {
            return ['status' => false, 'codigo' => 400, 'error' => 'Token inválido.'];
        }
    }
}
?>
