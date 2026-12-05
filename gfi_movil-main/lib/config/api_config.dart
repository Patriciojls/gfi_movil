import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:quickalert/quickalert.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String ipServidor = '192.168.3.124';

  // Endpoint único de la API (dentro de C:\xampp\htdocs\gfi_api)
  static String get urlApi {
    final host = kIsWeb ? 'localhost' : ipServidor;
    return 'http://$host/gfi_api/app/api/route.php';
  }

  // Arma la URL de una acción. Ejemplo: url('egresos', 'update', 5)
  static Uri url(String controller, String action, [Object? id]) {
    return Uri.parse(urlApi).replace(queryParameters: {
      'controller': controller,
      'action': action,
      if (id != null) 'id': id.toString(),
    });
  }

  // ---------------------------------------------------------------------------
  // Token JWT guardado con shared_preferences
  // ---------------------------------------------------------------------------
  static const String claveToken = 'token';
  static const String claveNombre = 'nombre';

  // Llave del navegador: permite regresar al login desde un repository
  // cuando el token vence (se conecta en MaterialApp, en main.dart)
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Encabezados de cada petición: JSON + "Authorization: Bearer <token>"
  static Future<Map<String, String>> headers() async {
    final preferencias = await SharedPreferences.getInstance();
    final token = preferencias.getString(claveToken);
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Revisa si hay un token guardado y si todavía no vence (se usa en el SplashScreen)
  static Future<bool> haySesionActiva() async {
    final preferencias = await SharedPreferences.getInstance();
    final token = preferencias.getString(claveToken);
    if (token == null) return false;

    try {
      // El token tiene 3 partes: header.payload.firma. La fecha "exp" está en el payload
      final partes = token.split('.');
      final payload = utf8.decode(base64Url.decode(base64Url.normalize(partes[1])));
      final exp = jsonDecode(payload)['exp'] as int;
      final vence = DateTime.fromMillisecondsSinceEpoch(exp * 1000);

      if (DateTime.now().isBefore(vence.subtract(const Duration(minutes: 1)))) {
        return true;
      }
    } catch (e) {
      // Token con formato incorrecto: se trata como sesión vencida
    }
    await cerrarSesion();
    return false;
  }

  // Borra el token y el nombre del usuario (cerrar sesión)
  static Future<void> cerrarSesion() async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.remove(claveToken);
    await preferencias.remove(claveNombre);
  }

  // Cuando la API responde 401 (token vencido o inválido) se cierra la sesión,
  // se avisa con QuickAlert y se regresa al login
  static bool _avisoMostrado = false;

  static Future<void> sesionExpirada() async {
    await cerrarSesion();
    final context = navigatorKey.currentContext;
    // Si dos peticiones fallan al mismo tiempo, el aviso se muestra solo una vez
    if (context == null || !context.mounted || _avisoMostrado) return;
    _avisoMostrado = true;

    await QuickAlert.show(
      context: context,
      type: QuickAlertType.warning,
      title: "Sesión expirada",
      text: "Tu sesión terminó. Vuelve a iniciar sesión.",
      confirmBtnText: "Aceptar",
    );
    _avisoMostrado = false;
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      "/login_screen",
      (Route<dynamic> route) => false,
    );
  }

  // Lee el mensaje de error que manda la API ({"status":"error","message":"..."})
  static String mensaje(String body, String porDefecto) {
    try {
      final datos = jsonDecode(body);
      if (datos is Map && datos['message'] != null) {
        return datos['message'].toString();
      }
    } catch (e) {
      // La respuesta no era JSON
    }
    return porDefecto;
  }
}
