import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sesion.dart';

/// Respuesta de la API. Todas tienen la forma:
///   { "status": "success" | "error", "message": "...", "data": ... }
class RespuestaApi {
  final int codigo;
  final Map<String, dynamic> cuerpo;

  RespuestaApi(this.codigo, this.cuerpo);

  bool get ok => codigo >= 200 && codigo < 300;
  String get mensaje => cuerpo['message']?.toString() ?? '';
  dynamic get data => cuerpo['data'];
}

/// Error que devuelve la API (se muestra su mensaje tal cual)
class ApiException implements Exception {
  final int codigo;
  final String mensaje;

  ApiException(this.codigo, this.mensaje);

  @override
  String toString() => mensaje;
}

/// Cliente único para hablar con route.php.
/// Agrega el token (Authorization: Bearer ...) a todas las peticiones.
class ApiCliente {
  /// Se conectan en MaterialApp (main.dart) para poder volver al login
  /// y mostrar un aviso cuando el token expira.
  static final navigatorKey = GlobalKey<NavigatorState>();
  static final mensajeroKey = GlobalKey<ScaffoldMessengerState>();

  static bool _redirigiendo = false;

  /// Hace la petición y devuelve la respuesta (sin lanzar error por el código HTTP)
  static Future<RespuestaApi> enviar(
    String metodo,
    String controller,
    String action, {
    Object? id,
    Map<String, dynamic>? datos,
  }) async {
    final uri = ApiConfig.ruta(controller, action, id);
    final encabezados = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (Sesion.token != null) 'Authorization': 'Bearer ${Sesion.token}',
    };
    final cuerpo = datos == null ? null : jsonEncode(datos);

    final http.Response respuesta;
    switch (metodo) {
      case 'POST':
        respuesta = await http.post(uri, headers: encabezados, body: cuerpo);
        break;
      case 'PUT':
        respuesta = await http.put(uri, headers: encabezados, body: cuerpo);
        break;
      case 'DELETE':
        respuesta = await http.delete(uri, headers: encabezados, body: cuerpo);
        break;
      default:
        respuesta = await http.get(uri, headers: encabezados);
    }

    final resultado = RespuestaApi(respuesta.statusCode, _leerCuerpo(respuesta.body));

    // Token vencido o inválido: se cierra la sesión y se regresa al login
    if (controller != 'login' && (resultado.codigo == 401 || resultado.mensaje == 'Token inválido.')) {
      _sesionExpirada(resultado.mensaje);
    }
    return resultado;
  }

  /// Igual que [enviar], pero lanza [ApiException] si la API responde con error.
  /// Devuelve el campo "data" de la respuesta.
  static Future<dynamic> pedir(
    String metodo,
    String controller,
    String action, {
    Object? id,
    Map<String, dynamic>? datos,
  }) async {
    final r = await enviar(metodo, controller, action, id: id, datos: datos);
    if (!r.ok) {
      throw ApiException(r.codigo, r.mensaje.isEmpty ? 'Error ${r.codigo} en la API' : r.mensaje);
    }
    return r.data;
  }

  static Map<String, dynamic> _leerCuerpo(String texto) {
    try {
      final datos = jsonDecode(texto);
      return datos is Map<String, dynamic> ? datos : {};
    } catch (_) {
      return {};
    }
  }

  static void _sesionExpirada(String mensaje) {
    Sesion.cerrar();
    if (_redirigiendo) return;
    _redirigiendo = true;

    navigatorKey.currentState?.pushNamedAndRemoveUntil('/login_screen', (ruta) => false);
    mensajeroKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(mensaje.isEmpty ? 'Tu sesión expiró. Inicia sesión de nuevo.' : '$mensaje Inicia sesión de nuevo.'),
        backgroundColor: Colors.red,
      ),
    );
    Future.delayed(const Duration(seconds: 1), () => _redirigiendo = false);
  }
}
