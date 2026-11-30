class Config {
  // URL de la API REST
  // Si es prueba en emulador de Android, se usa 10.0.2.2 en lugar de localhost
  // Si es prueba en dispositivo físico, se usa la IP de la computadora
  static const String baseUrl = 'http://192.168.3.107/api_deudas_gfi/';

  // Endpoints
  static const String leerDeudas = '${baseUrl}leer.php';
  static const String crearDeuda = '${baseUrl}crear.php';
  static const String actualizarDeuda = '${baseUrl}actualizar.php';
  static const String eliminarDeuda = '${baseUrl}eliminar.php';
}