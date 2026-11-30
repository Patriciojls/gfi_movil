import 'package:gfi_movil/src/config/api_cliente.dart';
import '../models/egreso.dart';

/// Se comunica con la API de egresos a través de route.php (con token JWT).
///   route.php?controller=egresos&action=index|show|create|update|delete
class EgresosRepository {
  // LEER todos los egresos del usuario (GET)
  Future<List<Egreso>> obtenerEgresos() async {
    final data = await ApiCliente.pedir('GET', 'egresos', 'index');
    final lista = data is List ? data : const [];
    return lista.map((item) => Egreso.fromJson(Map<String, dynamic>.from(item))).toList();
  }

  // CREAR un egreso (POST)
  Future<String> crearEgreso(Egreso egreso) async {
    final r = await ApiCliente.enviar('POST', 'egresos', 'create', datos: egreso.toJson());
    return _resultado(r, 'Error al registrar el egreso');
  }

  // ACTUALIZAR un egreso (PUT) - el id va en la URL
  Future<String> actualizarEgreso(Egreso egreso) async {
    final r = await ApiCliente.enviar('PUT', 'egresos', 'update', id: egreso.id, datos: egreso.toJson());
    return _resultado(r, 'Error al actualizar el egreso');
  }

  // ELIMINAR un egreso (DELETE)
  Future<String> eliminarEgreso(int id) async {
    final r = await ApiCliente.enviar('DELETE', 'egresos', 'delete', id: id);
    return _resultado(r, 'Error al eliminar el egreso');
  }

  // Devuelve el mensaje de éxito de la API o lanza una excepción con su mensaje de error
  String _resultado(RespuestaApi r, String errorPorDefecto) {
    if (r.ok) {
      return r.mensaje.isEmpty ? 'Operación realizada' : r.mensaje;
    }
    throw ApiException(r.codigo, r.mensaje.isEmpty ? errorPorDefecto : r.mensaje);
  }
}
