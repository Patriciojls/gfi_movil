import 'package:gfi_movil/src/config/api_cliente.dart';
import '../models/meta_model.dart';

/// Se comunica con la API de metas a través de route.php (con token JWT).
///   route.php?controller=metas&action=index|show|create|update|delete
class MetaRepository {
  Future<List<MetaModel>> obtenerMetas() async {
    final data = await ApiCliente.pedir('GET', 'metas', 'index');
    final lista = data is List ? data : const [];
    return lista.map((item) => MetaModel.fromJson(Map<String, dynamic>.from(item))).toList();
  }

  Future<bool> crearMeta(MetaModel meta) async {
    final r = await ApiCliente.enviar('POST', 'metas', 'create', datos: meta.toJson());
    return r.codigo == 201;
  }

  Future<bool> actualizarMeta(MetaModel meta) async {
    final r = await ApiCliente.enviar('PUT', 'metas', 'update', id: meta.id, datos: meta.toJson());
    return r.ok;
  }

  Future<bool> eliminarMeta(int id) async {
    final r = await ApiCliente.enviar('DELETE', 'metas', 'delete', id: id);
    return r.ok;
  }
}
