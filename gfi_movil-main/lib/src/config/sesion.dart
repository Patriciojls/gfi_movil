/// Datos de la sesión del usuario mientras la app está abierta.
/// El token JWT dura 1 hora; al cerrar la app hay que iniciar sesión de nuevo.
class Sesion {
  static String? token;
  static String? nombre;

  static bool get activa => token != null;

  static void iniciar(String nuevoToken, String? nombreUsuario) {
    token = nuevoToken;
    nombre = nombreUsuario;
  }

  static void cerrar() {
    token = null;
    nombre = null;
  }
}
