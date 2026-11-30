<?php
require_once __DIR__ . '/../configs/ConexionBD.php';

class Usuario {
    private $db;

    public function __construct() {
        $this->db = (new ConexionBD())->getConexion();
    }

    // Devuelve idUsuario, nombre, rol y estado si el correo y la contrasena son correctos; si no, false
    public function login($correo, $contrasena) {
        $stmt = $this->db->prepare(
            'SELECT id_usuario, nombre, password_hash, rol, estado FROM usuario WHERE correo = ? LIMIT 1'
        );
        $stmt->execute([trim((string) $correo)]);
        $fila = $stmt->fetch();

        if (!$fila || !password_verify((string) $contrasena, $fila['password_hash'])) {
            return false;
        }

        return [
            'idUsuario' => (int) $fila['id_usuario'],
            'nombre' => $fila['nombre'],
            'rol' => $fila['rol'],
            'estado' => $fila['estado'] === 'Activo'
        ];
    }

    // Reglas del registro. Devuelve el mensaje de error o null si todo esta bien
    public function validarDatos($nombre, $correo, $contrasena) {
        if ($nombre === '' || $correo === '' || $contrasena === '') {
            return "Los campos 'nombre', 'correo' y 'contrasena' son obligatorios.";
        }
        if (mb_strlen($nombre) > 100) {
            return 'El nombre no puede pasar de 100 caracteres.';
        }
        if (!filter_var($correo, FILTER_VALIDATE_EMAIL) || mb_strlen($correo) > 150) {
            return 'Escribe un correo electrónico válido.';
        }
        if (mb_strlen($contrasena) < 6) {
            return 'La contraseña debe tener al menos 6 caracteres.';
        }
        return null;
    }

    public function existeCorreo($correo) {
        $stmt = $this->db->prepare('SELECT 1 FROM usuario WHERE correo = ? LIMIT 1');
        $stmt->execute([$correo]);
        return (bool) $stmt->fetchColumn();
    }

    // Crea la cuenta con la contrasena cifrada. Devuelve el id nuevo
    public function registrar($nombre, $correo, $contrasena) {
        $stmt = $this->db->prepare('INSERT INTO usuario (nombre, correo, password_hash) VALUES (?, ?, ?)');
        $stmt->execute([$nombre, $correo, password_hash($contrasena, PASSWORD_BCRYPT)]);
        return (int) $this->db->lastInsertId();
    }
}
?>
