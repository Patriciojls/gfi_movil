// Pruebas básicas de los modelos de GFI.
// Ejecutar con: flutter test
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gfi_movil/src/config/sesion.dart';
import 'package:gfi_movil/src/config/api_config.dart';
import 'package:gfi_movil/src/modulos/deudas/models/deuda.dart';
import 'package:gfi_movil/src/modulos/egresos/models/egreso.dart';
import 'package:gfi_movil/src/modulos/ingresos/models/ingreso_model.dart';
import 'package:gfi_movil/src/modulos/metas/models/meta_model.dart';
import 'package:gfi_movil/src/modulos/reportes/models/reporte_model.dart';

void main() {
  test('Deuda: lee el JSON de la API y calcula los meses restantes', () {
    final deuda = Deuda.fromJson({
      'idDeuda': 1,
      'idUsuario': 1,
      'nombreDeuda': 'Proveedor',
      'montoTotal': 5000,
      'saldoPendiente': 1250.5,
      'tasaInteresAnual': 12.5,
      'pagoMensual': 500,
      'mesesRestantes': 3,
      'fechaProximoPago': '2026-12-15',
    });
    expect(deuda.montoTotal, 5000.0);
    expect(deuda.calcularMesesRestantes(), 3);
  });

  test('Ingreso: lee la respuesta de la API (monto como texto)', () {
    final modelo = IngresoModel.fromJson({
      'status': 'success',
      'data': [
        {
          'id_ingreso': 1,
          'fecha': '2026-11-20',
          'categoria': 'Sueldo',
          'descripcion': 'Quincena',
          'monto': '8500.00',
        }
      ],
    });
    expect(modelo.data.length, 1);
    expect(modelo.data.first.idIngreso, 1);
  });

  test('Meta: lee el JSON de la API', () {
    final meta = MetaModel.fromJson({
      'id': 1,
      'titulo': 'Fondo de emergencia',
      'actual': 1500,
      'total': 10000,
      'fecha': '2027-06-30',
    });
    expect(meta.total, 10000.0);
    expect(meta.toJson()['id'], 1);
  });

  test('Egreso: lee el JSON de la API (monto como texto)', () {
    final egreso = Egreso.fromJson({
      'id': 4,
      'fecha': '2026-11-26',
      'categoria': 'Servicios',
      'descripcion': 'Agua y luz',
      'monto': '1200.00',
    });
    expect(egreso.monto, 1200.0);
    expect(egreso.fechaComoDateTime?.month, 11);
    expect(egreso.toJson()['id'], 4);
  });

  test('ApiConfig: arma la URL de route.php con controller, action e id', () {
    final uri = ApiConfig.ruta('egresos', 'update', 5);
    expect(uri.path, endsWith('/gfi_api/app/api/route.php'));
    expect(uri.queryParameters['controller'], 'egresos');
    expect(uri.queryParameters['action'], 'update');
    expect(uri.queryParameters['id'], '5');
    expect(ApiConfig.ruta('metas', 'index').queryParameters.containsKey('id'), isFalse);
  });

  // Arma un token JWT de prueba que vence en [segundos] (negativo = ya vencido)
  String tokenDePrueba(int segundos) {
    String parte(Map<String, dynamic> m) => base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
    final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + segundos;
    return '${parte({'typ': 'JWT', 'alg': 'HS256'})}.${parte({'exp': exp, 'data': {'idUsuario': 1}})}.firma';
  }

  test('Sesion: recupera el token guardado si sigue vigente', () async {
    SharedPreferences.setMockInitialValues({'gfi_token': tokenDePrueba(3600), 'gfi_nombre': 'Demo'});
    expect(await Sesion.restaurar(), isTrue);
    expect(Sesion.nombre, 'Demo');
  });

  test('Sesion: descarta el token guardado si ya venció', () async {
    Sesion.token = null;
    SharedPreferences.setMockInitialValues({'gfi_token': tokenDePrueba(-10)});
    expect(await Sesion.restaurar(), isFalse);
    expect(Sesion.activa, isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('gfi_token'), isNull);
  });

  test('Sesion: sin sesión guardada pide iniciar sesión', () async {
    Sesion.token = null;
    SharedPreferences.setMockInitialValues({});
    expect(await Sesion.restaurar(), isFalse);
  });

  test('Reporte: lee el JSON de la API y lo convierte de vuelta', () {
    final reporte = Reporte.fromJson({
      'id': 1,
      'titulo': 'Balance de noviembre',
      'tipo': 'balance',
      'fecha_inicio': '2026-11-01',
      'fecha_fin': '2026-11-30',
      'tipo_grafica': 'barras',
      'observaciones': '',
      'fecha_creacion': '2026-12-01 08:17:44',
    });
    expect(reporte.fechaFin.day, 30);
    expect(reporte.toJson()['fecha_inicio'], '2026-11-01');
  });

  test('ResumenReporte: lee totales y categorías', () {
    final resumen = ResumenReporte.fromJson({
      'total_ingresos': 12350.5,
      'total_egresos': 9149,
      'balance': 3201.5,
      'categorias': [
        {'categoria': 'Renta', 'total': 5500},
        {'categoria': 'Comida', 'total': '2150.00'},
      ],
    });
    expect(resumen.balance, 3201.5);
    expect(resumen.categorias.length, 2);
    expect(resumen.categorias[1].total, 2150.0);
  });
}
