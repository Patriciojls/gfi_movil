<?php
require_once __DIR__ . '/../configs/ConexionBD.php';

class Egreso {
    private $db;

    public function __construct() {
        $this->db = (new ConexionBD())->getConexion();
    }

    // Todos los egresos del usuario, del mas reciente al mas antiguo
    public function listarPorUsuario($idUsuario) {
        $stmt = $this->db->prepare(
            'SELECT id, fecha, categoria, descripcion, monto
             FROM egresos WHERE id_usuario = ?
             ORDER BY fecha DESC, id DESC'
        );
        $stmt->execute([$idUsuario]);
        return array_map([$this, 'formatear'], $stmt->fetchAll());
    }

    // Un egreso, solo si es del usuario (si no, null)
    public function obtenerPorId($idEgreso, $idUsuario) {
        $stmt = $this->db->prepare(
            'SELECT id, fecha, categoria, descripcion, monto
             FROM egresos WHERE id = ? AND id_usuario = ? LIMIT 1'
        );
        $stmt->execute([$idEgreso, $idUsuario]);
        $fila = $stmt->fetch();
        return $fila ? $this->formatear($fila) : null;
    }

    public function perteneceAUsuario($idEgreso, $idUsuario) {
        return $this->obtenerPorId($idEgreso, $idUsuario) !== null;
    }

    // Reglas del egreso. Devuelve el mensaje de error o null si todo esta bien
    public function validarDatos($fecha, $categoria, $descripcion, $monto) {
        $campos = ['fecha' => $fecha, 'categoria' => $categoria, 'descripcion' => $descripcion, 'monto' => $monto];
        foreach ($campos as $campo => $valor) {
            if ($valor === null || trim((string) $valor) === '') {
                return "El campo '$campo' es obligatorio.";
            }
        }
        $f = DateTime::createFromFormat('Y-m-d', $fecha);
        if (!$f || $f->format('Y-m-d') !== $fecha) {
            return 'La fecha debe tener el formato AAAA-MM-DD.';
        }
        if (mb_strlen($categoria) > 50) {
            return 'La categoría no puede pasar de 50 caracteres.';
        }
        if (mb_strlen($descripcion) > 150) {
            return 'La descripción no puede pasar de 150 caracteres.';
        }
        if (!is_numeric($monto) || (float) $monto <= 0) {
            return 'El monto debe ser un número mayor a 0.';
        }
        return null;
    }

    public function crear($idUsuario, $fecha, $categoria, $descripcion, $monto) {
        $stmt = $this->db->prepare(
            'INSERT INTO egresos (id_usuario, fecha, categoria, descripcion, monto) VALUES (?, ?, ?, ?, ?)'
        );
        $stmt->execute([$idUsuario, $fecha, $categoria, $descripcion, $monto]);
        return (int) $this->db->lastInsertId();
    }

    public function actualizar($idEgreso, $idUsuario, $fecha, $categoria, $descripcion, $monto) {
        $stmt = $this->db->prepare(
            'UPDATE egresos SET fecha = ?, categoria = ?, descripcion = ?, monto = ?
             WHERE id = ? AND id_usuario = ?'
        );
        return $stmt->execute([$fecha, $categoria, $descripcion, $monto, $idEgreso, $idUsuario]);
    }

    public function eliminar($idEgreso, $idUsuario) {
        $stmt = $this->db->prepare('DELETE FROM egresos WHERE id = ? AND id_usuario = ?');
        $stmt->execute([$idEgreso, $idUsuario]);
        return $stmt->rowCount() > 0;
    }

    private function formatear($fila) {
        return [
            'id' => (int) $fila['id'],
            'fecha' => $fila['fecha'],
            'categoria' => $fila['categoria'],
            'descripcion' => $fila['descripcion'],
            'monto' => (float) $fila['monto']
        ];
    }
}
?>
