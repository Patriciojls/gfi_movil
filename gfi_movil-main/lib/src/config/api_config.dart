import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuración ÚNICA de las direcciones de la API de GFI.
///
/// Solo hay que cambiar [ipServidor] según dónde se pruebe la app:
///   - Emulador de Android ........ '10.0.2.2'
///   - Celular físico ............. la IPv4 de tu PC (ej. '192.168.1.70')
///                                  (en la PC: ejecuta `ipconfig` en la terminal)
///   - Chrome (Flutter Web) ....... se usa 'localhost' automáticamente
class ApiConfig {
  static const String ipServidor = '10.0.2.2';

  /// Carpeta de las APIs dentro de C:\xampp\htdocs
  static const String carpetaApi = 'gfi_api';

  static String get baseUrl {
    final host = kIsWeb ? 'localhost' : ipServidor;
    return 'http://$host/$carpetaApi';
  }

  // ---------------- INGRESOS ----------------
  static String get ingresos => '$baseUrl/ingresos/api_ingresos.php';

  // ---------------- EGRESOS -----------------
  static String get egresosListar => '$baseUrl/egresos/listar.php';
  static String get egresosVer => '$baseUrl/egresos/ver.php';
  static String get egresosCrear => '$baseUrl/egresos/crear.php';
  static String get egresosActualizar => '$baseUrl/egresos/actualizar.php';
  static String get egresosEliminar => '$baseUrl/egresos/eliminar.php';

  // ---------------- DEUDAS ------------------
  static String get deudasLeer => '$baseUrl/deudas/leer.php';
  static String get deudasCrear => '$baseUrl/deudas/crear.php';
  static String get deudasActualizar => '$baseUrl/deudas/actualizar.php';
  static String get deudasEliminar => '$baseUrl/deudas/eliminar.php';

  // ---------------- METAS -------------------
  static String get metas => '$baseUrl/metas/metas.php';
}
