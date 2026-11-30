<?php
require_once __DIR__ . '/../configs/ConexionBD.php';

class Meta {
    private $db;

    public function __construct() {
        $this->db = (new ConexionBD())->getConexion();
    }

    // Todas las metas del usuario, de la mas reciente a la mas antigua
    public function listarPorUsuario($idUsuario) {
        $stmt = $this->db->prepare(
            'SELECT id, titulo, actual, total, fecha FROM metas_ahorro WHERE id_usuario = ? ORDER BY id DESC'
        );
        $stmt->execute([$idUsuario]);
        return array_map([$this, 'formatear'], $stmt->fetchAll());
    }

    // Una meta, solo si es del usuario (si no, null)
    public function obtenerPorId($idMeta, $idUsuario) {
        $stmt = $this->db->prepare(
            'SELECT id, titulo, actual, total, fecha FROM metas_ahorro WHERE id = ? AND id_usuario = ? LIMIT 1'
        );
        $stmt->execute([$idMeta, $idUsuario]);
        $fila = $stmt->fetch();
        return $fila ? $this->formatear($fila) : null;
    }

    public function perteneceAUsuario($idMeta, $idUsuario) {
        return $this->obtenerPorId($idMeta, $idUsuario) !== null;
    }

    // Reglas de la meta. Devuelve el mensaje de error o null si todo esta bien
    public function validarDatos($titulo, $actual, $total, $fecha) {
        if ($titulo === '') {
            return "El campo 'titulo' es obligatorio.";
        }
        if (mb_strlen($titulo) > 100) {
            return 'El título no puede pasar de 100 caracteres.';
        }
        if (!is_numeric($total) || (float) $total <= 0) {
            return "El campo 'total' debe ser un número mayor a 0.";
        }
        if (!is_numeric($actual) || (float) $actual < 0) {
            return "El campo 'actual' debe ser un número mayor o igual a 0.";
        }
        if ($fecha === '') {
            return "El campo 'fecha' es obligatorio.";
        }
        if (mb_strlen($fecha) > 20) {
            return 'La fecha no puede pasar de 20 caracteres.';
        }
        return null;
    }

    public function crear($idUsuario, $titulo, $actual, $total, $fecha) {
        $stmt = $this->db->prepare(
            'INSERT INTO metas_ahorro (id_usuario, titulo, actual, total, fecha) VALUES (?, ?, ?, ?, ?)'
        );
        $stmt->execute([$idUsuario, $titulo, $actual, $total, $fecha]);
        return (int) $this->db->lastInsertId();
    }

    public function actualizar($idMeta, $idUsuario, $titulo, $actual, $total, $fecha) {
        $stmt = $this->db->prepare(
            'UPDATE metas_ahorro SET titulo = ?, actual = ?, total = ?, fecha = ? WHERE id = ? AND id_usuario = ?'
        );
        return $stmt->execute([$titulo, $actual, $total, $fecha, $idMeta, $idUsuario]);
    }

    public function eliminar($idMeta, $idUsuario) {
        $stmt = $this->db->prepare('DELETE FROM metas_ahorro WHERE id = ? AND id_usuario = ?');
        $stmt->execute([$idMeta, $idUsuario]);
        return $stmt->rowCount() > 0;
    }

    private function formatear($fila) {
        return [
            'id' => (int) $fila['id'],
            'titulo' => $fila['titulo'],
            'actual' => (float) $fila['actual'],
            'total' => (float) $fila['total'],
            'fecha' => $fila['fecha']
        ];
    }
}
?>
