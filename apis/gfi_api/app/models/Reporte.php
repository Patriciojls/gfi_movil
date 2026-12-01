<?php
require_once __DIR__ . '/../configs/ConexionBD.php';

class Reporte {
    private $db;

    const TIPOS = ['ingresos', 'egresos', 'balance'];
    const GRAFICAS = ['barras', 'circular'];

    public function __construct() {
        $this->db = (new ConexionBD())->getConexion();
    }

    // Todos los reportes del usuario, del mas reciente al mas antiguo
    public function listarPorUsuario($idUsuario) {
        $stmt = $this->db->prepare(
            'SELECT id, titulo, tipo, fecha_inicio, fecha_fin, tipo_grafica, observaciones, fecha_creacion
             FROM reportes WHERE id_usuario = ? ORDER BY id DESC'
        );
        $stmt->execute([$idUsuario]);
        return array_map([$this, 'formatear'], $stmt->fetchAll());
    }

    // Un reporte, solo si es del usuario (si no, null)
    public function obtenerPorId($idReporte, $idUsuario) {
        $stmt = $this->db->prepare(
            'SELECT id, titulo, tipo, fecha_inicio, fecha_fin, tipo_grafica, observaciones, fecha_creacion
             FROM reportes WHERE id = ? AND id_usuario = ? LIMIT 1'
        );
        $stmt->execute([$idReporte, $idUsuario]);
        $fila = $stmt->fetch();
        return $fila ? $this->formatear($fila) : null;
    }

    public function perteneceAUsuario($idReporte, $idUsuario) {
        return $this->obtenerPorId($idReporte, $idUsuario) !== null;
    }

    // Reglas del reporte. Devuelve el mensaje de error o null si todo esta bien
    public function validarDatos($titulo, $tipo, $fechaInicio, $fechaFin, $tipoGrafica, $observaciones) {
        if ($titulo === '') {
            return "El campo 'titulo' es obligatorio.";
        }
        if (mb_strlen($titulo) > 100) {
            return 'El título no puede pasar de 100 caracteres.';
        }
        if (!in_array($tipo, self::TIPOS, true)) {
            return "El campo 'tipo' debe ser: ingresos, egresos o balance.";
        }
        if (!$this->fechaValida($fechaInicio) || !$this->fechaValida($fechaFin)) {
            return 'Las fechas deben tener el formato AAAA-MM-DD.';
        }
        if ($fechaInicio > $fechaFin) {
            return 'La fecha de inicio no puede ser posterior a la fecha de fin.';
        }
        if (!in_array($tipoGrafica, self::GRAFICAS, true)) {
            return "El campo 'tipo_grafica' debe ser: barras o circular.";
        }
        if (mb_strlen($observaciones) > 255) {
            return 'Las observaciones no pueden pasar de 255 caracteres.';
        }
        return null;
    }

    public function crear($idUsuario, $titulo, $tipo, $fechaInicio, $fechaFin, $tipoGrafica, $observaciones) {
        $stmt = $this->db->prepare(
            'INSERT INTO reportes (id_usuario, titulo, tipo, fecha_inicio, fecha_fin, tipo_grafica, observaciones)
             VALUES (?, ?, ?, ?, ?, ?, ?)'
        );
        $stmt->execute([$idUsuario, $titulo, $tipo, $fechaInicio, $fechaFin, $tipoGrafica, $observaciones]);
        return (int) $this->db->lastInsertId();
    }

    public function actualizar($idReporte, $idUsuario, $titulo, $tipo, $fechaInicio, $fechaFin, $tipoGrafica, $observaciones) {
        $stmt = $this->db->prepare(
            'UPDATE reportes SET titulo = ?, tipo = ?, fecha_inicio = ?, fecha_fin = ?, tipo_grafica = ?, observaciones = ?
             WHERE id = ? AND id_usuario = ?'
        );
        return $stmt->execute([$titulo, $tipo, $fechaInicio, $fechaFin, $tipoGrafica, $observaciones, $idReporte, $idUsuario]);
    }

    public function eliminar($idReporte, $idUsuario) {
        $stmt = $this->db->prepare('DELETE FROM reportes WHERE id = ? AND id_usuario = ?');
        $stmt->execute([$idReporte, $idUsuario]);
        return $stmt->rowCount() > 0;
    }

    // Calcula el resumen del reporte con los ingresos y egresos del usuario en el rango de fechas.
    // "categorias" depende del tipo: ingresos -> categorias de ingresos, egresos -> de egresos,
    // balance -> dos barras (Ingresos y Egresos).
    public function calcularResumen($idUsuario, $tipo, $fechaInicio, $fechaFin) {
        $totalIngresos = $this->sumar('ingresos', $idUsuario, $fechaInicio, $fechaFin);
        $totalEgresos = $this->sumar('egresos', $idUsuario, $fechaInicio, $fechaFin);

        if ($tipo === 'ingresos') {
            $categorias = $this->porCategoria('ingresos', $idUsuario, $fechaInicio, $fechaFin);
        } else if ($tipo === 'egresos') {
            $categorias = $this->porCategoria('egresos', $idUsuario, $fechaInicio, $fechaFin);
        } else {
            $categorias = [
                ['categoria' => 'Ingresos', 'total' => $totalIngresos],
                ['categoria' => 'Egresos', 'total' => $totalEgresos]
            ];
        }

        return [
            'total_ingresos' => $totalIngresos,
            'total_egresos' => $totalEgresos,
            'balance' => round($totalIngresos - $totalEgresos, 2),
            'categorias' => $categorias
        ];
    }

    // $tabla solo puede ser 'ingresos' o 'egresos' (se fija en el codigo, nunca viene del usuario)
    private function sumar($tabla, $idUsuario, $fechaInicio, $fechaFin) {
        $stmt = $this->db->prepare(
            "SELECT COALESCE(SUM(monto), 0) FROM $tabla WHERE id_usuario = ? AND fecha BETWEEN ? AND ?"
        );
        $stmt->execute([$idUsuario, $fechaInicio, $fechaFin]);
        return round((float) $stmt->fetchColumn(), 2);
    }

    private function porCategoria($tabla, $idUsuario, $fechaInicio, $fechaFin) {
        $stmt = $this->db->prepare(
            "SELECT categoria, SUM(monto) AS total FROM $tabla
             WHERE id_usuario = ? AND fecha BETWEEN ? AND ?
             GROUP BY categoria ORDER BY total DESC"
        );
        $stmt->execute([$idUsuario, $fechaInicio, $fechaFin]);
        return array_map(function ($fila) {
            return ['categoria' => $fila['categoria'], 'total' => round((float) $fila['total'], 2)];
        }, $stmt->fetchAll());
    }

    private function fechaValida($fecha) {
        $f = DateTime::createFromFormat('Y-m-d', (string) $fecha);
        return $f && $f->format('Y-m-d') === $fecha;
    }

    private function formatear($fila) {
        return [
            'id' => (int) $fila['id'],
            'titulo' => $fila['titulo'],
            'tipo' => $fila['tipo'],
            'fecha_inicio' => $fila['fecha_inicio'],
            'fecha_fin' => $fila['fecha_fin'],
            'tipo_grafica' => $fila['tipo_grafica'],
            'observaciones' => $fila['observaciones'] ?? '',
            'fecha_creacion' => $fila['fecha_creacion']
        ];
    }
}
?>
