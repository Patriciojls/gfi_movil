import 'package:gfi_movil/src/config/api_cliente.dart';
import '../models/deuda.dart';

/// Se comunica con la API de deudas a través de route.php (con token JWT).
///   route.php?controller=deudas&action=index|show|create|update|delete
class DeudasRepository {
  // LEER todas las deudas del usuario (GET)
  Future<List<Deuda>> obtenerDeudas() async {
    final data = await ApiCliente.pedir('GET', 'deudas', 'index');
    final lista = data is List ? data : const [];
    return lista.map((item) => Deuda.fromJson(Map<String, dynamic>.from(item))).toList();
  }

  // CREAR una deuda (POST). El usuario lo toma la API del token.
  Future<String> crearDeuda(Deuda deuda) async {
    await ApiCliente.pedir('POST', 'deudas', 'create', datos: deuda.toJson());
    return 'Deuda registrada correctamente';
  }

  // ACTUALIZAR una deuda (PUT) - el id va en la URL
  Future<String> actualizarDeuda(int id, Deuda deuda) async {
    await ApiCliente.pedir('PUT', 'deudas', 'update', id: id, datos: deuda.toJson());
    return 'Deuda actualizada correctamente';
  }

  // ELIMINAR una deuda (DELETE)
  Future<String> eliminarDeuda(int id) async {
    await ApiCliente.pedir('DELETE', 'deudas', 'delete', id: id);
    return 'Deuda eliminada correctamente';
  }
}
