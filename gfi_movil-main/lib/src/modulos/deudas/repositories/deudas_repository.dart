import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:gfi_movil/src/config/api_config.dart';
import '../models/deuda.dart';

class DeudasRepository {
  // LEER todas las deudas (GET)
  Future<List<Deuda>> obtenerDeudas() async {
    final respuesta = await http.get(Uri.parse(ApiConfig.deudasLeer));

    if (respuesta.statusCode == 200) {
      List<dynamic> datos = jsonDecode(respuesta.body);
      return datos.map((item) => Deuda.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar las deudas');
    }
  }

  // CREAR una deuda (POST)
  Future<String> crearDeuda(Deuda deuda) async {
    final respuesta = await http.post(
      Uri.parse(ApiConfig.deudasCrear),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(deuda.toJson()),
    );

    if (respuesta.statusCode == 201) {
      return 'Deuda registrada correctamente';
    } else {
      throw Exception('Error al registrar la deuda');
    }
  }

  // ACTUALIZAR una deuda (PUT)
  Future<String> actualizarDeuda(int id, Deuda deuda) async {
    final data = deuda.toJson();
    data['idDeuda'] = id;

    final respuesta = await http.put(
      Uri.parse(ApiConfig.deudasActualizar),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (respuesta.statusCode == 200) {
      return 'Deuda actualizada correctamente';
    } else {
      throw Exception('Error al actualizar la deuda');
    }
  }

  // ELIMINAR una deuda (DELETE)
  Future<String> eliminarDeuda(int id) async {
    final respuesta = await http.delete(
      Uri.parse(ApiConfig.deudasEliminar),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idDeuda': id}),
    );

    if (respuesta.statusCode == 200) {
      return 'Deuda eliminada correctamente';
    } else {
      throw Exception('Error al eliminar la deuda');
    }
  }
}