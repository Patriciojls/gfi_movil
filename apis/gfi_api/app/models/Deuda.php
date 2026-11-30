<?php
require_once __DIR__ . '/../configs/ConexionBD.php';

class Deuda {
    private $db;

    public function __construct() {
        $this->db = (new ConexionBD())->getConexion();
    }

    // Todas las deudas del usuario, de la mas reciente a la mas antigua
    public function listarPorUsuario($idUsuario) {
        $stmt = $this->db->prepare('SELECT * FROM deudas WHERE idUsuario = ? ORDER BY idDeuda DESC');
        $stmt->execute([$idUsuario]);
        return array_map([$this, 'formatear'], $stmt->fetchAll());
    }

    // Una deuda, solo si es del usuario (si no, null)
    public function obtenerPorId($idDeuda, $idUsuario) {
        $stmt = $this->db->prepare('SELECT * FROM deudas WHERE idDeuda = ? AND idUsuario = ? LIMIT 1');
        $stmt->execute([$idDeuda, $idUsuario]);
        $fila = $stmt->fetch();
        return $fila ? $this->formatear($fila) : null;
    }

    public function perteneceAUsuario($idDeuda, $idUsuario) {
        return $this->obtenerPorId($idDeuda, $idUsuario) !== null;
    }

    // Reglas de la deuda. $d trae los campos ya limpios. Devuelve el mensaje de error o null
    public function validarDatos(array $d) {
        if (($d['nombreDeuda'] ?? '') === '') {
            return "El campo 'nombreDeuda' es obligatorio.";
        }
        if (mb_strlen($d['nombreDeuda']) > 100) {
            return 'El nombre de la deuda no puede pasar de 100 caracteres.';
        }
        foreach (['montoTotal', 'saldoPendiente', 'tasaInteresAnual', 'pagoMensual'] as $campo) {
            if (!isset($d[$campo]) || !is_numeric($d[$campo]) || (float) $d[$campo] < 0) {
                return "El campo '$campo' debe ser un número mayor o igual a 0.";
            }
        }
        if (!isset($d['mesesRestantes']) || filter_var($d['mesesRestantes'], FILTER_VALIDATE_INT) === false
            || (int) $d['mesesRestantes'] < 0) {
            return "El campo 'mesesRestantes' debe ser un número entero mayor o igual a 0.";
        }
        $fecha = (string) ($d['fechaProximoPago'] ?? '');
        $f = DateTime::createFromFormat('Y-m-d', $fecha);
        if (!$f || $f->format('Y-m-d') !== $fecha) {
            return "La fecha 'fechaProximoPago' debe tener el formato AAAA-MM-DD.";
        }
        return null;
    }

    public function crear($idUsuario, array $d) {
        $stmt = $this->db->prepare(
            'INSERT INTO deudas (idUsuario, nombreDeuda, montoTotal, saldoPendiente, tasaInteresAnual,
                                 pagoMensual, mesesRestantes, fechaProximoPago)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
        );
        $stmt->execute([
            $idUsuario, $d['nombreDeuda'], $d['montoTotal'], $d['saldoPendiente'],
            $d['tasaInteresAnual'], $d['pagoMensual'], (int) $d['mesesRestantes'], $d['fechaProximoPago']
        ]);
        return (int) $this->db->lastInsertId();
    }

    public function actualizar($idDeuda, $idUsuario, array $d) {
        $stmt = $this->db->prepare(
            'UPDATE deudas SET nombreDeuda = ?, montoTotal = ?, saldoPendiente = ?, tasaInteresAnual = ?,
                               pagoMensual = ?, mesesRestantes = ?, fechaProximoPago = ?
             WHERE idDeuda = ? AND idUsuario = ?'
        );
        return $stmt->execute([
            $d['nombreDeuda'], $d['montoTotal'], $d['saldoPendiente'], $d['tasaInteresAnual'],
            $d['pagoMensual'], (int) $d['mesesRestantes'], $d['fechaProximoPago'], $idDeuda, $idUsuario
        ]);
    }

    public function eliminar($idDeuda, $idUsuario) {
        $stmt = $this->db->prepare('DELETE FROM deudas WHERE idDeuda = ? AND idUsuario = ?');
        $stmt->execute([$idDeuda, $idUsuario]);
        return $stmt->rowCount() > 0;
    }

    // Formato que espera la app (los numeros como numeros, no como texto)
    private function formatear($fila) {
        return [
            'idDeuda' => (int) $fila['idDeuda'],
            'idUsuario' => (int) $fila['idUsuario'],
            'nombreDeuda' => $fila['nombreDeuda'],
            'montoTotal' => (float) $fila['montoTotal'],
            'saldoPendiente' => (float) $fila['saldoPendiente'],
            'tasaInteresAnual' => (float) $fila['tasaInteresAnual'],
            'pagoMensual' => (float) $fila['pagoMensual'],
            'mesesRestantes' => (int) $fila['mesesRestantes'],
            'fechaProximoPago' => $fila['fechaProximoPago']
        ];
    }
}
?>
