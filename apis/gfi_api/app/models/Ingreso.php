<?php
require_once __DIR__ . '/../configs/ConexionBD.php';

class Ingreso {
    private $db;

    public function __construct() {
        $this->db = (new ConexionBD())->getConexion();
    }

    // Todos los ingresos del usuario, del mas reciente al mas antiguo
    public function listarPorUsuario($idUsuario) {
        $stmt = $this->db->prepare(
            'SELECT id_ingreso, fecha, categoria, descripcion, monto
             FROM ingresos WHERE id_usuario = ?
             ORDER BY fecha DESC, id_ingreso DESC'
        );
        $stmt->execute([$idUsuario]);
        return array_map([$this, 'formatear'], $stmt->fetchAll());
    }

    // Un ingreso, solo si es del usuario (si no, null)
    public function obtenerPorId($idIngreso, $idUsuario) {
        $stmt = $this->db->prepare(
            'SELECT id_ingreso, fecha, categoria, descripcion, monto
             FROM ingresos WHERE id_ingreso = ? AND id_usuario = ? LIMIT 1'
        );
        $stmt->execute([$idIngreso, $idUsuario]);
        $fila = $stmt->fetch();
        return $fila ? $this->formatear($fila) : null;
    }

    public function perteneceAUsuario($idIngreso, $idUsuario) {
        return $this->obtenerPorId($idIngreso, $idUsuario) !== null;
    }

    // Reglas del ingreso. Devuelve el mensaje de error o null si todo esta bien
    public function validarDatos($fecha, $categoria, $descripcion, $monto) {
        if ($fecha === '' || $categoria === '' || $monto === '' || $monto === null) {
            return "Los campos 'fecha', 'categoria' y 'monto' son obligatorios.";
        }
        $f = DateTime::createFromFormat('Y-m-d', $fecha);
        if (!$f || $f->format('Y-m-d') !== $fecha) {
            return 'La fecha debe tener el formato AAAA-MM-DD.';
        }
        if (mb_strlen($categoria) > 50) {
            return 'La categoría no puede pasar de 50 caracteres.';
        }
        if (mb_strlen($descripcion) > 255) {
            return 'La descripción no puede pasar de 255 caracteres.';
        }
        if (!is_numeric($monto) || (float) $monto < 0) {
            return "El campo 'monto' debe ser un valor numérico positivo.";
        }
        return null;
    }

    public function crear($idUsuario, $fecha, $categoria, $descripcion, $monto) {
        $stmt = $this->db->prepare(
            'INSERT INTO ingresos (id_usuario, fecha, categoria, descripcion, monto) VALUES (?, ?, ?, ?, ?)'
        );
        $stmt->execute([$idUsuario, $fecha, $categoria, $descripcion === '' ? null : $descripcion, $monto]);
        return (int) $this->db->lastInsertId();
    }

    public function actualizar($idIngreso, $idUsuario, $fecha, $categoria, $descripcion, $monto) {
        $stmt = $this->db->prepare(
            'UPDATE ingresos SET fecha = ?, categoria = ?, descripcion = ?, monto = ?
             WHERE id_ingreso = ? AND id_usuario = ?'
        );
        return $stmt->execute([$fecha, $categoria, $descripcion === '' ? null : $descripcion, $monto, $idIngreso, $idUsuario]);
    }

    public function eliminar($idIngreso, $idUsuario) {
        $stmt = $this->db->prepare('DELETE FROM ingresos WHERE id_ingreso = ? AND id_usuario = ?');
        $stmt->execute([$idIngreso, $idUsuario]);
        return $stmt->rowCount() > 0;
    }

    private function formatear($fila) {
        return [
            'id_ingreso' => (int) $fila['id_ingreso'],
            'fecha' => $fila['fecha'],
            'categoria' => $fila['categoria'],
            'descripcion' => $fila['descripcion'],
            'monto' => (float) $fila['monto']
        ];
    }
}
?>
