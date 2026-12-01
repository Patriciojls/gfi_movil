import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/reporte_model.dart';

class ReporteRepository {
  static const String baseUrl =
      'http://10.0.2.2/api_reportes/reportes.php';

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  static const Duration _timeout = Duration(seconds: 10);

  Future<List<Reporte>> obtenerReportes() async {
    final res =
    await http.get(Uri.parse(baseUrl)).timeout(_timeout);
    if (res.statusCode == 200) {
      final lista = jsonDecode(res.body) as List;
      return lista.map((e) => Reporte.fromJson(e)).toList();
    }
    throw Exception(_mensajeError(res));
  }

  Future<Reporte> crearReporte(Reporte reporte) async {
    final res = await http
        .post(Uri.parse(baseUrl),
        headers: _headers, body: jsonEncode(reporte.toJson()))
        .timeout(_timeout);
    if (res.statusCode == 201) return Reporte.fromJson(jsonDecode(res.body));
    throw Exception(_mensajeError(res));
  }

  Future<Reporte> actualizarReporte(Reporte reporte) async {
    final res = await http
        .put(Uri.parse('$baseUrl?id=${reporte.id}'),
        headers: _headers, body: jsonEncode(reporte.toJson()))
        .timeout(_timeout);
    if (res.statusCode == 200) return Reporte.fromJson(jsonDecode(res.body));
    throw Exception(_mensajeError(res));
  }

  Future<void> eliminarReporte(int id) async {
    final res = await http
        .delete(Uri.parse('$baseUrl?id=$id'))
        .timeout(_timeout);
    if (res.statusCode != 200) throw Exception(_mensajeError(res));
  }

  String _mensajeError(http.Response res) {
    try {
      final body = jsonDecode(res.body);
      if (body is Map && body['error'] != null) return body['error'].toString();
    } catch (_) {}
    if (res.statusCode == 400) return 'Datos incompletos o con formato incorrecto';
    if (res.statusCode == 404) return 'El reporte no existe';
    if (res.statusCode == 500) return 'Error del servidor. Revisa XAMPP y la conexión';
    return 'Error ${res.statusCode}. Revisa tu conexión y vuelve a intentarlo';
  }
}
