import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Datos de la sesión del usuario.
///
/// El token JWT se guarda en el dispositivo (shared_preferences), así que al
/// volver a abrir la app no hay que iniciar sesión otra vez mientras el token
/// siga vigente (dura 1 hora). Solo se borra al usar "Cerrar sesión" o cuando
/// el token vence.
class Sesion {
  static const _claveToken = 'gfi_token';
  static const _claveNombre = 'gfi_nombre';

  static String? token;
  static String? nombre;

  static bool get activa => token != null;

  /// Guarda el token después de un login correcto
  static void iniciar(String nuevoToken, String? nombreUsuario) {
    token = nuevoToken;
    nombre = nombreUsuario;
    _guardar();
  }

  /// Borra el token (cerrar sesión o token vencido)
  static void cerrar() {
    token = null;
    nombre = null;
    _borrar();
  }

  /// Se llama al abrir la app (en el splash).
  /// Devuelve true si había una sesión guardada y su token sigue vigente.
  static Future<bool> restaurar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final guardado = prefs.getString(_claveToken);

      if (guardado == null || !_tokenVigente(guardado)) {
        await prefs.remove(_claveToken);
        await prefs.remove(_claveNombre);
        return false;
      }

      token = guardado;
      nombre = prefs.getString(_claveNombre);
      return true;
    } catch (_) {
      return false; // Si algo falla, simplemente se pide iniciar sesión
    }
  }

  /// Lee la fecha de vencimiento ("exp") que viene dentro del token JWT.
  /// Se deja 1 minuto de margen para que no venza a la mitad de una petición.
  static bool _tokenVigente(String jwt) {
    try {
      final partes = jwt.split('.');
      if (partes.length != 3) return false;

      final contenido = utf8.decode(base64Url.decode(base64Url.normalize(partes[1])));
      final exp = jsonDecode(contenido)['exp'];
      if (exp is! int) return false;

      final vence = DateTime.fromMillisecondsSinceEpoch(exp * 1000);
      return DateTime.now().isBefore(vence.subtract(const Duration(minutes: 1)));
    } catch (_) {
      return false;
    }
  }

  static Future<void> _guardar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_claveToken, token!);
      if (nombre != null) {
        await prefs.setString(_claveNombre, nombre!);
      } else {
        await prefs.remove(_claveNombre);
      }
    } catch (_) {
      // Si no se pudo guardar, la sesión sigue funcionando mientras la app esté abierta
    }
  }

  static Future<void> _borrar() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_claveToken);
      await prefs.remove(_claveNombre);
    } catch (_) {}
  }
}
