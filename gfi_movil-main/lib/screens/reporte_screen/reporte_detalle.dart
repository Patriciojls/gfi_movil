import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/reporte_model/reporte_model.dart';
import 'package:gfi_movil/data/repositories/reporte_repository/reporte_repository.dart';

// Muestra el resumen que calcula la API (totales del rango de fechas) con su gráfica
class ReporteDetalle extends StatefulWidget {
  final Datum reporte;

  const ReporteDetalle({super.key, required this.reporte});

  @override
  State<ReporteDetalle> createState() => _ReporteDetalleState();
}

class _ReporteDetalleState extends State<ReporteDetalle> {
  final ReporteRepository reporteRepo = ReporteRepository();
  late Future<Datum> _futureReporte;

  @override
  void initState() {
    super.initState();
    // route.php?controller=reportes&action=show&id=... regresa el reporte con su "resumen"
    _futureReporte = reporteRepo.getReporte(widget.reporte.idReporte!);
  }

  // 5500 -> "$5,500.00"   |   -120.5 -> "-$120.50"
  static String dinero(double valor) {
    final texto = valor.abs().toStringAsFixed(2);
    final partes = texto.split('.');
    final enteros = partes[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
    return '${valor < 0 ? '-' : ''}\$$enteros.${partes[1]}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Resumen del reporte"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Datum>(
        future: _futureReporte,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: SpinKitDualRing(color: Color(0xFFFF9800), size: 50));
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  "Error en la carga de datos:\n${snapshot.error}",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          final reporte = snapshot.data!;
          final resumen = reporte.resumen;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reporte.titulo, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text("${reporte.tipo} · ${reporte.fechaInicio} a ${reporte.fechaFin}",
                    style: TextStyle(color: Colors.grey.shade500)),
                if (reporte.observaciones.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(reporte.observaciones),
                ],
                const SizedBox(height: 20),
                if (resumen == null)
                  const Text("La API no envió el resumen de este reporte.")
                else ...[
                  Row(
                    children: [
                      _total("Ingresos", resumen.totalIngresos, Colors.greenAccent),
                      const SizedBox(width: 8),
                      _total("Egresos", resumen.totalEgresos, Colors.redAccent),
                      const SizedBox(width: 8),
                      _total("Balance", resumen.balance,
                          resumen.balance >= 0 ? const Color(0xFFFF9800) : Colors.redAccent),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (resumen.categorias.every((c) => c.total <= 0))
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text("No hay movimientos en este rango de fechas")),
                    )
                  else if (reporte.tipoGrafica == "circular")
                    GraficaCircular(categorias: resumen.categorias)
                  else
                    GraficaBarras(categorias: resumen.categorias),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _total(String titulo, double valor, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titulo, style: const TextStyle(color: Colors.white70, fontSize: 12)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(dinero(valor),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

// Colores de las barras / rebanadas
const List<Color> coloresGrafica = [
  Color(0xFFFF9800), Color(0xFF4FC3F7), Color(0xFF81C784), Color(0xFFE57373),
  Color(0xFFBA68C8), Color(0xFFFFD54F), Color(0xFF4DB6AC), Color(0xFFA1887F),
];

// Gráfica de barras horizontales (una por categoría)
class GraficaBarras extends StatelessWidget {
  final List<Categoria> categorias;

  const GraficaBarras({super.key, required this.categorias});

  @override
  Widget build(BuildContext context) {
    final maximo = categorias.map((c) => c.total).fold<double>(0, math.max);
    return Column(
      children: [
        for (var i = 0; i < categorias.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(categorias[i].categoria)),
                    Text(_ReporteDetalleState.dinero(categorias[i].total),
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: maximo > 0 ? categorias[i].total / maximo : 0,
                    minHeight: 12,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation(coloresGrafica[i % coloresGrafica.length]),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// Gráfica circular (dona) con su leyenda y porcentajes
class GraficaCircular extends StatelessWidget {
  final List<Categoria> categorias;

  const GraficaCircular({super.key, required this.categorias});

  @override
  Widget build(BuildContext context) {
    final total = categorias.fold<double>(0, (suma, c) => suma + c.total);
    return Column(
      children: [
        Center(
          child: SizedBox(
            width: 180,
            height: 180,
            child: CustomPaint(painter: PintorDona(categorias.map((c) => c.total).toList())),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < categorias.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: coloresGrafica[i % coloresGrafica.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(categorias[i].categoria)),
                Text(
                  "${total > 0 ? (categorias[i].total / total * 100).toStringAsFixed(1) : '0'}%  ·  ${_ReporteDetalleState.dinero(categorias[i].total)}",
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// Dibuja la dona con CustomPainter: un arco por categoría
class PintorDona extends CustomPainter {
  final List<double> valores;

  PintorDona(this.valores);

  @override
  void paint(Canvas canvas, Size size) {
    final total = valores.fold<double>(0, (suma, v) => suma + v);
    if (total <= 0) return;

    const grosor = 34.0;
    final rect = Rect.fromLTWH(grosor / 2, grosor / 2, size.width - grosor, size.height - grosor);
    var inicio = -math.pi / 2; // empieza arriba

    for (var i = 0; i < valores.length; i++) {
      final angulo = valores[i] / total * 2 * math.pi;
      final pincel = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = grosor
        ..color = coloresGrafica[i % coloresGrafica.length];
      canvas.drawArc(rect, inicio, angulo, false, pincel);
      inicio += angulo;
    }
  }

  @override
  bool shouldRepaint(covariant PintorDona oldDelegate) => oldDelegate.valores != valores;
}
