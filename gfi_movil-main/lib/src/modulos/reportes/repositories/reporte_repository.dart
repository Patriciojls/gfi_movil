import 'package:gfi_movil/src/config/api_cliente.dart';
import '../models/reporte_model.dart';

/// Se comunica con la API de reportes a través de route.php (con token JWT).
///   route.php?controller=reportes&action=index|show|create|update|delete
class ReporteRepository {
  Future<List<Reporte>> obtenerReportes() async {
    final data = await ApiCliente.pedir('GET', 'reportes', 'index');
    final lista = data is List ? data : const [];
    return lista.map((e) => Reporte.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  /// Trae el reporte con su resumen (totales y categorías del rango de fechas)
  Future<ResumenReporte> obtenerResumen(int id) async {
    final data = await ApiCliente.pedir('GET', 'reportes', 'show', id: id);
    final mapa = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
    final resumen = mapa['resumen'] is Map ? Map<String, dynamic>.from(mapa['resumen']) : <String, dynamic>{};
    return ResumenReporte.fromJson(resumen);
  }

  Future<Reporte> crearReporte(Reporte reporte) async {
    final data = await ApiCliente.pedir('POST', 'reportes', 'create', datos: reporte.toJson());
    return Reporte.fromJson(Map<String, dynamic>.from(data));
  }

  Future<Reporte> actualizarReporte(Reporte reporte) async {
    final data = await ApiCliente.pedir('PUT', 'reportes', 'update', id: reporte.id, datos: reporte.toJson());
    return Reporte.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> eliminarReporte(int id) async {
    await ApiCliente.pedir('DELETE', 'reportes', 'delete', id: id);
  }
}
