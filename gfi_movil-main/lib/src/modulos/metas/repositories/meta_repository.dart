import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/meta_model.dart';
import 'package:gfi_movil/src/config/api_config.dart';

class MetaRepository {
  // La dirección se toma de ApiConfig (lib/src/config/api_config.dart)
  final String baseUrl = ApiConfig.metas;

  Future<List<MetaModel>> obtenerMetas() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) => MetaModel.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar las metas de ahorro');
    }
  }

  Future<bool> crearMeta(MetaModel meta) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(meta.toJson()),
    );
    return response.statusCode == 201;
  }

  Future<bool> actualizarMeta(MetaModel meta) async {
    final response = await http.put(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(meta.toJson()),
    );
    return response.statusCode == 200;
  }

  Future<bool> eliminarMeta(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl?id=$id'));
    return response.statusCode == 200;
  }
}