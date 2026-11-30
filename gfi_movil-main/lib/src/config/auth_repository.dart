import 'api_cliente.dart';
import 'sesion.dart';

/// Inicio de sesión y registro de cuentas contra route.php
class AuthRepository {
  /// Si el correo y la contraseña son correctos, guarda el token en [Sesion].
  /// Si no, lanza [ApiException] con el mensaje de la API.
  Future<void> login(String correo, String contrasena) async {
    final r = await ApiCliente.enviar(
      'POST',
      'login',
      'login',
      datos: {'correo': correo.trim(), 'contrasena': contrasena},
    );

    final token = r.cuerpo['token'];
    if (!r.ok || token is! String) {
      throw ApiException(r.codigo, r.mensaje.isEmpty ? 'No se pudo iniciar sesión.' : r.mensaje);
    }
    Sesion.iniciar(token, r.cuerpo['nombre']?.toString());
  }

  /// Crea una cuenta nueva (route.php?controller=registro&action=create).
  /// Devuelve el mensaje de éxito o lanza [ApiException] con el error de la API.
  Future<String> registrar(String nombre, String correo, String contrasena) async {
    final r = await ApiCliente.enviar(
      'POST',
      'registro',
      'create',
      datos: {'nombre': nombre.trim(), 'correo': correo.trim(), 'contrasena': contrasena},
    );
    if (!r.ok) {
      throw ApiException(r.codigo, r.mensaje.isEmpty ? 'No se pudo crear la cuenta.' : r.mensaje);
    }
    return r.mensaje;
  }
}
