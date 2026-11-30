import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gfi_movil/src/config/api_config.dart';
import '../models/egreso.dart';

/// Se comunica con la API de egresos (gfi_api/egresos).
/// Todas las respuestas de la API tienen la forma: { "ok": true/false, "mensaje": "...", "datos": ... }
class EgresosRepository {
  static const _encabezados = {'Content-Type': 'application/json'};

  // LEER todos los egresos (GET)
  Future<List<Egreso>> obtenerEgresos() async {
    final respuesta = await http.get(Uri.parse(ApiConfig.egresosListar));
    final cuerpo = _leerCuerpo(respuesta);

    if (respuesta.statusCode == 200 && cuerpo['ok'] == true) {
      final List<dynamic> datos = cuerpo['datos'] ?? [];
      return datos.map((item) => Egreso.fromJson(item)).toList();
    }
    throw Exception(cuerpo['mensaje'] ?? 'Error al cargar los egresos');
  }

  // CREAR un egreso (POST)
  Future<String> crearEgreso(Egreso egreso) async {
    final respuesta = await http.post(
      Uri.parse(ApiConfig.egresosCrear),
      headers: _encabezados,
      body: jsonEncode(egreso.toJson()),
    );
    return _resultado(respuesta, 201, 'Error al registrar el egreso');
  }

  // ACTUALIZAR un egreso (PUT) - el id va dentro del JSON
  Future<String> actualizarEgreso(Egreso egreso) async {
    final respuesta = await http.put(
      Uri.parse(ApiConfig.egresosActualizar),
      headers: _encabezados,
      body: jsonEncode(egreso.toJson()),
    );
    return _resultado(respuesta, 200, 'Error al actualizar el egreso');
  }

  // ELIMINAR un egreso (DELETE) - el id va en la URL
  Future<String> eliminarEgreso(int id) async {
    final respuesta =
        await http.delete(Uri.parse('${ApiConfig.egresosEliminar}?id=$id'));
    return _resultado(respuesta, 200, 'Error al eliminar el egreso');
  }

  // Devuelve el mensaje de éxito de la API o lanza una excepción con su mensaje de error
  String _resultado(http.Response respuesta, int codigoEsperado, String errorPorDefecto) {
    final cuerpo = _leerCuerpo(respuesta);
    if (respuesta.statusCode == codigoEsperado && cuerpo['ok'] == true) {
      return cuerpo['mensaje']?.toString() ?? 'Operación realizada';
    }
    throw Exception(cuerpo['mensaje'] ?? errorPorDefecto);
  }

  // Convierte el texto de la respuesta en un Map (si no es JSON válido, devuelve un Map vacío)
  Map<String, dynamic> _leerCuerpo(http.Response respuesta) {
    try {
      final datos = jsonDecode(respuesta.body);
      return datos is Map<String, dynamic> ? datos : {};
    } catch (_) {
      return {};
    }
  }
}
