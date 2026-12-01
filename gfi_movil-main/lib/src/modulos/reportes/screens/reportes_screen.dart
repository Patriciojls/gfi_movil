import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import '../models/reporte_model.dart';
import '../viewmodels/reporte_viewmodel.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});
  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  final _vm = ReporteViewModel();
  String _filtroTipo = 'todos';
  DateTime? _desde;
  DateTime? _hasta;
  static const _naranja = Color(0xFFFF9800);
  static const _fondo = Colors.black;
  static const _tarjeta = Color(0xFF2A2A2A);

  @override
  void initState() {
    super.initState();
    _vm.addListener(_alCambiar);
    _vm.cargarReportes();
  }

  void _alCambiar() { if (mounted) setState(() {}); }

  @override
  void dispose() {
    _vm.removeListener(_alCambiar);
    _vm.dispose();
    super.dispose();
  }

  List<Reporte> get _filtrados {
    return _vm.reportes.where((r) {
      if (_filtroTipo != 'todos' && r.tipo != _filtroTipo) return false;
      if (_desde != null && r.fechaFin.isBefore(_desde!)) return false;
      if (_hasta != null && r.fechaInicio.isAfter(_hasta!)) return false;
      return true;
    }).toList();
  }

  String _fecha(DateTime f) => '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year}';
  String _fechaCsv(DateTime f) => '${f.year}-${f.month.toString().padLeft(2, '0')}-${f.day.toString().padLeft(2, '0')}';

  void _exportarCsv() {
    final lista = _filtrados;
    final buf = StringBuffer('id,titulo,tipo,fecha_inicio,fecha_fin,tipo_grafica,observaciones\n');
    for (final r in lista) {
      buf.writeln('${r.id ?? ''},"${r.titulo}",${r.tipo},${_fechaCsv(r.fechaInicio)},${_fechaCsv(r.fechaFin)},${r.tipoGrafica},"${r.observaciones}"');
    }
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _tarjeta,
        title: const Text('Exportar CSV', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(child: SelectableText(buf.toString(), style: const TextStyle(color: Colors.white70, fontSize: 12))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar', style: TextStyle(color: _naranja))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _naranja),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: buf.toString()));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV copiado al portapapeles')));
            },
            child: const Text('Copiar CSV'),
          ),
        ],
      ),
    );
  }

  Future<void> _elegirFecha({required bool esDesde}) async {
    final d = await showDatePicker(context: context, initialDate: (esDesde ? _desde : _hasta) ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2030));
    if (d != null) setState(() => esDesde ? _desde = d : _hasta = d);
  }

  Future<void> _formulario({Reporte? reporte}) async {
    final tituloCtrl = TextEditingController(text: reporte?.titulo ?? '');
    final obsCtrl = TextEditingController(text: reporte?.observaciones ?? '');
    String tipo = reporte?.tipo ?? 'balance';
    String grafica = reporte?.tipoGrafica ?? 'barras';
    // Por defecto: el mes actual completo
    final hoy = DateTime.now();
    DateTime inicio = reporte?.fechaInicio ?? DateTime(hoy.year, hoy.month, 1);
    DateTime fin = reporte?.fechaFin ?? DateTime(hoy.year, hoy.month + 1, 0);
    final guardado = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialog) {
            return AlertDialog(
              backgroundColor: _tarjeta,
              title: Text(reporte == null ? 'Nuevo reporte' : 'Editar reporte', style: const TextStyle(color: Colors.white)),
              content: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(controller: tituloCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Título *', labelStyle: TextStyle(color: Colors.white70))),
                  DropdownButtonFormField<String>(initialValue: tipo, dropdownColor: _tarjeta, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Tipo', labelStyle: TextStyle(color: Colors.white70)), items: const ['ingresos', 'egresos', 'balance'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setDialog(() => tipo = v ?? 'balance')),
                  DropdownButtonFormField<String>(initialValue: grafica, dropdownColor: _tarjeta, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Tipo de gráfica', labelStyle: TextStyle(color: Colors.white70)), items: const ['barras', 'circular'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setDialog(() => grafica = v ?? 'barras')),
                  ListTile(title: Text('Inicio: ${_fecha(inicio)}', style: const TextStyle(color: Colors.white)), trailing: const Icon(Icons.calendar_today, color: _naranja), onTap: () async { final d = await showDatePicker(context: ctx, initialDate: inicio, firstDate: DateTime(2020), lastDate: DateTime(2030)); if (d != null) setDialog(() => inicio = d); }),
                  ListTile(title: Text('Fin: ${_fecha(fin)}', style: const TextStyle(color: Colors.white)), trailing: const Icon(Icons.calendar_today, color: _naranja), onTap: () async { final d = await showDatePicker(context: ctx, initialDate: fin, firstDate: DateTime(2020), lastDate: DateTime(2030)); if (d != null) setDialog(() => fin = d); }),
                  TextField(controller: obsCtrl, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Observaciones', labelStyle: TextStyle(color: Colors.white70))),
                ]),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar', style: TextStyle(color: _naranja))),
                ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _naranja), onPressed: () async {
                  if (tituloCtrl.text.trim().isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El título es obligatorio'))); return; }
                  final nuevo = Reporte(id: reporte?.id, titulo: tituloCtrl.text.trim(), tipo: tipo, fechaInicio: inicio, fechaFin: fin, tipoGrafica: grafica, observaciones: obsCtrl.text.trim());
                  final ok = reporte == null ? await _vm.crearReporte(nuevo) : await _vm.actualizarReporte(nuevo);
                  if (ctx.mounted) Navigator.pop(ctx, ok);
                }, child: const Text('Guardar')),
              ],
            );
          },
        );
      },
    );
    if (guardado == false && mounted && _vm.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_vm.error!)));
    }
  }

  Future<void> _confirmarEliminar(Reporte r) async {
    final si = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(backgroundColor: _tarjeta, title: const Text('Eliminar reporte', style: TextStyle(color: Colors.white)), content: Text('¿Eliminar "${r.titulo}"?', style: const TextStyle(color: Colors.white70)), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar', style: TextStyle(color: _naranja))), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _naranja), onPressed: () => Navigator.pop(ctx, true), child: const Text('Eliminar'))]),
    );
    if (si == true) {
      final ok = await _vm.eliminarReporte(r.id!);
      if (!ok && mounted && _vm.error != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_vm.error!)));
    }
  }

  // Muestra el resumen que calcula la API (totales del rango de fechas) con su gráfica
  void _verResumen(Reporte r) {
    if (r.id == null) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: _tarjeta,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.85),
          child: FutureBuilder<ResumenReporte>(
            future: _vm.obtenerResumen(r.id!),
            builder: (ctx, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const SizedBox(height: 200, child: Center(child: CircularProgressIndicator(color: _naranja)));
              }
              if (snap.hasError) {
                return SizedBox(height: 200, child: Center(child: Text(snap.error.toString(), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white))));
              }
              final resumen = snap.data!;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(r.titulo, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('${r.tipo} • ${_fecha(r.fechaInicio)} - ${_fecha(r.fechaFin)}', style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 16),
                  Row(children: [
                    _totalResumen('Ingresos', resumen.totalIngresos, Colors.greenAccent),
                    const SizedBox(width: 8),
                    _totalResumen('Egresos', resumen.totalEgresos, Colors.redAccent),
                    const SizedBox(width: 8),
                    _totalResumen('Balance', resumen.balance, resumen.balance >= 0 ? _naranja : Colors.redAccent),
                  ]),
                  const SizedBox(height: 20),
                  if (resumen.categorias.every((c) => c.total <= 0))
                    const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Center(child: Text('No hay movimientos en este rango de fechas', style: TextStyle(color: Colors.white70))))
                  else if (r.tipoGrafica == 'circular')
                    _GraficaCircular(categorias: resumen.categorias, dinero: _dinero)
                  else
                    _GraficaBarras(categorias: resumen.categorias, dinero: _dinero),
                ]),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _totalResumen(String titulo, double valor, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: _fondo, borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(titulo, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(_dinero(valor), style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 16))),
        ]),
      ),
    );
  }

  // 5500 -> "$5,500.00"   |   -120.5 -> "-$120.50"
  static String _dinero(double valor) {
    final texto = valor.abs().toStringAsFixed(2);
    final partes = texto.split('.');
    final enteros = partes[0].replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
    return '${valor < 0 ? '-' : ''}\$$enteros.${partes[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final lista = _filtrados;
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(backgroundColor: _naranja, foregroundColor: Colors.white, title: const Text('Reportes y Resúmenes'), actions: [IconButton(icon: const Icon(Icons.download, color: Colors.white), tooltip: 'Exportar CSV', onPressed: _exportarCsv), IconButton(icon: const Icon(Icons.refresh, color: Colors.white), onPressed: _vm.cargarReportes)]),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 4), child: Text('Generación de reportes financieros · toca un reporte para ver su resumen', style: TextStyle(color: Colors.white70))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Row(children: [
          Expanded(child: DropdownButtonFormField<String>(initialValue: _filtroTipo, dropdownColor: _tarjeta, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Tipo', labelStyle: TextStyle(color: Colors.white70)), items: const ['todos', 'ingresos', 'egresos', 'balance'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setState(() => _filtroTipo = v ?? 'todos'))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: Colors.white), onPressed: () => _elegirFecha(esDesde: true), child: Text(_desde == null ? 'Desde' : _fecha(_desde!)))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: Colors.white), onPressed: () => _elegirFecha(esDesde: false), child: Text(_hasta == null ? 'Hasta' : _fecha(_hasta!)))),
        ])),
        Expanded(child: _vm.cargando ? const Center(child: CircularProgressIndicator(color: _naranja)) : _vm.error != null && _vm.reportes.isEmpty ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_vm.error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)), const SizedBox(height: 12), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _naranja), onPressed: _vm.cargarReportes, child: const Text('Reintentar'))])) : lista.isEmpty ? const Center(child: Text('Sin reportes para este filtro', style: TextStyle(color: Colors.white70))) : ListView.builder(itemCount: lista.length, itemBuilder: (ctx, i) { final r = lista[i]; return Card(color: _tarjeta, margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: ListTile(onTap: () => _verResumen(r), title: Text(r.titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), subtitle: Text('${r.tipo} • ${r.tipoGrafica}\n${_fecha(r.fechaInicio)} - ${_fecha(r.fechaFin)}${r.observaciones.isNotEmpty ? '\n${r.observaciones}' : ''}', style: const TextStyle(color: Colors.white70)), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.edit, color: Colors.white), onPressed: () => _formulario(reporte: r)), IconButton(icon: const Icon(Icons.delete, color: Colors.white), onPressed: () => _confirmarEliminar(r))]))); })),
      ]),
      floatingActionButton: FloatingActionButton(backgroundColor: _naranja, onPressed: () => _formulario(), child: const Icon(Icons.add, color: Colors.black)),
    );
  }
}

// Colores de las barras / rebanadas
const List<Color> _coloresGrafica = [
  Color(0xFFFF9800), Color(0xFF4FC3F7), Color(0xFF81C784), Color(0xFFE57373),
  Color(0xFFBA68C8), Color(0xFFFFD54F), Color(0xFF4DB6AC), Color(0xFFA1887F),
];

/// Gráfica de barras horizontales (una por categoría)
class _GraficaBarras extends StatelessWidget {
  final List<CategoriaResumen> categorias;
  final String Function(double) dinero;

  const _GraficaBarras({required this.categorias, required this.dinero});

  @override
  Widget build(BuildContext context) {
    final maximo = categorias.map((c) => c.total).fold<double>(0, math.max);
    return Column(
      children: [
        for (var i = 0; i < categorias.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(categorias[i].categoria, style: const TextStyle(color: Colors.white))),
                Text(dinero(categorias[i].total), style: const TextStyle(color: Colors.white70)),
              ]),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: maximo > 0 ? categorias[i].total / maximo : 0,
                  minHeight: 12,
                  backgroundColor: Colors.white12,
                  valueColor: AlwaysStoppedAnimation(_coloresGrafica[i % _coloresGrafica.length]),
                ),
              ),
            ]),
          ),
      ],
    );
  }
}

/// Gráfica circular (dona) con su leyenda y porcentajes
class _GraficaCircular extends StatelessWidget {
  final List<CategoriaResumen> categorias;
  final String Function(double) dinero;

  const _GraficaCircular({required this.categorias, required this.dinero});

  @override
  Widget build(BuildContext context) {
    final total = categorias.fold<double>(0, (suma, c) => suma + c.total);
    return Column(
      children: [
        Center(
          child: SizedBox(
            width: 180,
            height: 180,
            child: CustomPaint(painter: _PintorDona(categorias.map((c) => c.total).toList())),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < categorias.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Container(width: 12, height: 12, decoration: BoxDecoration(color: _coloresGrafica[i % _coloresGrafica.length], shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(categorias[i].categoria, style: const TextStyle(color: Colors.white))),
              Text('${total > 0 ? (categorias[i].total / total * 100).toStringAsFixed(1) : '0'}%  ·  ${dinero(categorias[i].total)}',
                  style: const TextStyle(color: Colors.white70)),
            ]),
          ),
      ],
    );
  }
}

class _PintorDona extends CustomPainter {
  final List<double> valores;

  _PintorDona(this.valores);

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
        ..color = _coloresGrafica[i % _coloresGrafica.length];
      canvas.drawArc(rect, inicio, angulo, false, pincel);
      inicio += angulo;
    }
  }

  @override
  bool shouldRepaint(covariant _PintorDona anterior) => anterior.valores != valores;
}

