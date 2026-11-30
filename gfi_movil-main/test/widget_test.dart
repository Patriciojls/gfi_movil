// Pruebas básicas de los modelos de GFI.
// Ejecutar con: flutter test
import 'package:flutter_test/flutter_test.dart';
import 'package:gfi_movil/src/config/api_config.dart';
import 'package:gfi_movil/src/modulos/deudas/models/deuda.dart';
import 'package:gfi_movil/src/modulos/egresos/models/egreso.dart';
import 'package:gfi_movil/src/modulos/ingresos/models/ingreso_model.dart';
import 'package:gfi_movil/src/modulos/metas/models/meta_model.dart';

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
}
