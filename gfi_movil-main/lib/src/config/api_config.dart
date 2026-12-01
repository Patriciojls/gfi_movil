import 'package:flutter/foundation.dart' show kIsWeb;

/// Configuración ÚNICA de la dirección de la API de GFI.
///
/// Solo hay que cambiar [ipServidor] según dónde se pruebe la app:
///   - Emulador de Android ........ '10.0.2.2'
///   - Celular físico ............. la IPv4 de tu PC (ej. '192.168.1.70')
///                                  (en la PC: ejecuta `ipconfig` en la terminal)
///   - Chrome (Flutter Web) ....... se usa 'localhost' automáticamente
///
/// Todas las peticiones entran por un solo archivo: route.php
///   route.php?controller=<modulo>&action=<accion>&id=<id>
class ApiConfig {
  static const String ipServidor = '192.168.69.143';

  /// Carpeta de la API dentro de C:\xampp\htdocs
  static const String carpetaApi = 'gfi_api';

  static String get baseUrl {
    final host = kIsWeb ? 'localhost' : ipServidor;
    return 'http://$host/$carpetaApi';
  }

  /// Entrada única de la API
  static String get route => '$baseUrl/app/api/route.php';

  /// Arma la URL de una acción. Ejemplo: ruta('egresos', 'update', 5)
  static Uri ruta(String controller, String action, [Object? id]) {
    return Uri.parse(route).replace(queryParameters: {
      'controller': controller,
      'action': action,
      if (id != null) 'id': id.toString(),
    });
  }
}
