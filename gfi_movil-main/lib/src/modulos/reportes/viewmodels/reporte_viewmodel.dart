import 'package:flutter/foundation.dart';
import '../models/reporte_model.dart';
import '../repositories/reporte_repository.dart';

class ReporteViewModel extends ChangeNotifier {
  final _repo = ReporteRepository();

  List<Reporte> reportes = [];
  bool cargando = false;
  String? error;

  Future<void> cargarReportes() async {
    cargando = true;
    error = null;
    notifyListeners();
    try {
      reportes = await _repo.obtenerReportes();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    }
    cargando = false;
    notifyListeners();
  }

  /// Resumen calculado por la API para un reporte (lanza error si falla)
  Future<ResumenReporte> obtenerResumen(int id) => _repo.obtenerResumen(id);

  Future<bool> crearReporte(Reporte reporte) async {
    try {
      await _repo.crearReporte(reporte);
      await cargarReportes(); // La lista se actualiza sola (Etapa 7).
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarReporte(Reporte reporte) async {
    try {
      await _repo.actualizarReporte(reporte);
      await cargarReportes();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminarReporte(int id) async {
    try {
      await _repo.eliminarReporte(id);
      await cargarReportes();
      return true;
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }
}
