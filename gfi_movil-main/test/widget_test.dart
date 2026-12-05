// Pruebas básicas de los modelos y de la configuración de la API de GFI.
// Ejecutar dentro de gfi_movil-main con: flutter test
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gfi_movil/config/api_config.dart';
import 'package:gfi_movil/data/models/deuda_model/deuda_model.dart' as deuda;
import 'package:gfi_movil/data/models/egreso_model/egreso_model.dart' as egreso;
import 'package:gfi_movil/data/models/ingreso_model/ingreso_model.dart' as ingreso;
import 'package:gfi_movil/data/models/meta_model/meta_model.dart' as meta;
import 'package:gfi_movil/data/models/reporte_model/reporte_model.dart' as reporte;
import 'package:gfi_movil/data/models/usuario_model/usuario_model.dart';

void main() {
  test('IngresoModel: lee la respuesta de la API (monto como texto o número)', () {
    final modelo = ingreso.ingresoModelFromJson(jsonEncode({
      'status': 'success',
      'data': [
        {'id_ingreso': 1, 'fecha': '2026-11-20', 'categoria': 'Sueldo', 'descripcion': 'Quincena', 'monto': '8500.00'},
        {'id_ingreso': 2, 'fecha': '2026-11-22', 'categoria': 'Ventas', 'descripcion': 'Venta', 'monto': 650},
      ],
    }));
    expect(modelo.status, 'success');
    expect(modelo.data.length, 2);
    expect(modelo.data.first.idIngreso, 1);
    expect(modelo.data.first.monto, 8500.0);
    expect(modelo.data.last.monto, 650.0);
    // El id no se manda en el body: va en la URL
    expect(modelo.data.first.toJson().containsKey('id_ingreso'), isFalse);
  });

  test('EgresoModel: lista vacía cuando el usuario no tiene egresos', () {
    final modelo = egreso.EgresoModel.fromJson({'status': 'success', 'message': 'Sin egresos', 'data': []});
    expect(modelo.data, isEmpty);
  });

  test('DeudaModel: lee la deuda y calcula el porcentaje pagado', () {
    final modelo = deuda.DeudaModel.fromJson({
      'status': 'success',
      'data': [
        {
          'idDeuda': 1,
          'idUsuario': 1,
          'nombreDeuda': 'Proveedor',
          'montoTotal': 5000,
          'saldoPendiente': 1250,
          'tasaInteresAnual': 12.5,
          'pagoMensual': 500,
          'mesesRestantes': 3,
          'fechaProximoPago': '2026-12-15',
        }
      ],
    });
    final d = modelo.data.first;
    expect(d.idDeuda, 1);
    expect(d.porcentajePagado, 0.75);
    // El idUsuario no se manda: la API lo toma del token
    expect(d.toJson().containsKey('idUsuario'), isFalse);
  });

  test('MetaModel: lee la meta y calcula el progreso', () {
    final modelo = meta.MetaModel.fromJson({
      'status': 'success',
      'data': [
        {'id': 1, 'titulo': 'Fondo de emergencia', 'actual': 1500, 'total': 10000, 'fecha': '2027-06-30'}
      ],
    });
    expect(modelo.data.first.idMeta, 1);
    expect(modelo.data.first.progreso, 0.15);
  });

  test('ReporteModel: lee el reporte con su resumen', () {
    final datos = reporte.Datum.fromJson({
      'id': 1,
      'titulo': 'Balance de noviembre',
      'tipo': 'balance',
      'fecha_inicio': '2026-11-01',
      'fecha_fin': '2026-11-30',
      'tipo_grafica': 'barras',
      'observaciones': '',
      'resumen': {
        'total_ingresos': 12350.5,
        'total_egresos': 9149,
        'balance': 3201.5,
        'categorias': [
          {'categoria': 'Ingresos', 'total': 12350.5},
          {'categoria': 'Egresos', 'total': 9149},
        ],
      },
    });
    expect(datos.idReporte, 1);
    expect(datos.resumen!.balance, 3201.5);
    expect(datos.resumen!.categorias.length, 2);
    expect(datos.toJson()['fecha_inicio'], '2026-11-01');
  });

  test('UsuarioModel: arma el JSON que espera la API de registro', () {
    final usuario = UsuarioModel(nombre: 'Ana', correo: 'ana@gfi.com', contrasena: 'secreta1');
    expect(usuario.toJson(), {'nombre': 'Ana', 'correo': 'ana@gfi.com', 'contrasena': 'secreta1'});
  });

  test('ApiConfig: arma la URL de route.php con controller, action e id', () {
    final uri = ApiConfig.url('egresos', 'update', 5);
    expect(uri.path, endsWith('/gfi_api/app/api/route.php'));
    expect(uri.queryParameters['controller'], 'egresos');
    expect(uri.queryParameters['action'], 'update');
    expect(uri.queryParameters['id'], '5');
    expect(ApiConfig.url('metas', 'index').queryParameters.containsKey('id'), isFalse);
  });

  // Arma un token JWT de prueba que vence en [segundos] (negativo = ya vencido)
  String tokenDePrueba(int segundos) {
    String parte(Map<String, dynamic> m) => base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
    final exp = DateTime.now().millisecondsSinceEpoch ~/ 1000 + segundos;
    return '${parte({'typ': 'JWT', 'alg': 'HS256'})}.${parte({'exp': exp, 'data': {'idUsuario': 1}})}.firma';
  }

  test('ApiConfig: hay sesión si el token guardado sigue vigente', () async {
    SharedPreferences.setMockInitialValues({'token': tokenDePrueba(3600), 'nombre': 'Demo'});
    expect(await ApiConfig.haySesionActiva(), isTrue);
  });

  test('ApiConfig: borra el token guardado si ya venció', () async {
    SharedPreferences.setMockInitialValues({'token': tokenDePrueba(-10)});
    expect(await ApiConfig.haySesionActiva(), isFalse);
    final preferencias = await SharedPreferences.getInstance();
    expect(preferencias.getString('token'), isNull);
  });

  test('ApiConfig: sin token guardado pide iniciar sesión', () async {
    SharedPreferences.setMockInitialValues({});
    expect(await ApiConfig.haySesionActiva(), isFalse);
  });

  test('ApiConfig: los headers llevan el token como Bearer', () async {
    SharedPreferences.setMockInitialValues({'token': 'abc.def.ghi'});
    final headers = await ApiConfig.headers();
    expect(headers['Authorization'], 'Bearer abc.def.ghi');
    expect(headers['Content-Type'], 'application/json');
  });
}
