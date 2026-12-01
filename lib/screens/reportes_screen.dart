import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/models/reporte_model.dart';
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
  static const _naranja = Color(0xFFFF8C00);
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
    final d = await showDatePicker(context: context, initialDate: (esDesde ? _desde : _hasta) ?? DateTime(2026, 11, 1), firstDate: DateTime(2020), lastDate: DateTime(2030));
    if (d != null) setState(() => esDesde ? _desde = d : _hasta = d);
  }

  Future<void> _formulario({Reporte? reporte}) async {
    final tituloCtrl = TextEditingController(text: reporte?.titulo ?? '');
    final obsCtrl = TextEditingController(text: reporte?.observaciones ?? '');
    String tipo = reporte?.tipo ?? 'balance';
    String grafica = reporte?.tipoGrafica ?? 'barras';
    DateTime inicio = reporte?.fechaInicio ?? DateTime(2026, 11, 1);
    DateTime fin = reporte?.fechaFin ?? DateTime(2026, 11, 30);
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
                  DropdownButtonFormField<String>(value: tipo, dropdownColor: _tarjeta, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Tipo', labelStyle: TextStyle(color: Colors.white70)), items: const ['ingresos', 'egresos', 'balance'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setDialog(() => tipo = v ?? 'balance')),
                  DropdownButtonFormField<String>(value: grafica, dropdownColor: _tarjeta, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Tipo de gráfica', labelStyle: TextStyle(color: Colors.white70)), items: const ['barras', 'circular'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setDialog(() => grafica = v ?? 'barras')),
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

  @override
  Widget build(BuildContext context) {
    final lista = _filtrados;
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(backgroundColor: _fondo, foregroundColor: Colors.white, title: const Text('Reportes y Resúmenes'), actions: [IconButton(icon: const Icon(Icons.download, color: _naranja), tooltip: 'Exportar CSV', onPressed: _exportarCsv), IconButton(icon: const Icon(Icons.refresh, color: Colors.white), onPressed: _vm.cargarReportes)]),
      body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.fromLTRB(16, 8, 16, 4), child: Text('Generación de reportes financieros', style: TextStyle(color: Colors.white70))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), child: Row(children: [
          Expanded(child: DropdownButtonFormField<String>(value: _filtroTipo, dropdownColor: _tarjeta, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Tipo', labelStyle: TextStyle(color: Colors.white70)), items: const ['todos', 'ingresos', 'egresos', 'balance'].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(), onChanged: (v) => setState(() => _filtroTipo = v ?? 'todos'))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: Colors.white), onPressed: () => _elegirFecha(esDesde: true), child: Text(_desde == null ? 'Desde' : _fecha(_desde!)))),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton(style: OutlinedButton.styleFrom(foregroundColor: Colors.white), onPressed: () => _elegirFecha(esDesde: false), child: Text(_hasta == null ? 'Hasta' : _fecha(_hasta!)))),
        ])),
        Expanded(child: _vm.cargando ? const Center(child: CircularProgressIndicator(color: _naranja)) : _vm.error != null && _vm.reportes.isEmpty ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(_vm.error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white)), const SizedBox(height: 12), ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: _naranja), onPressed: _vm.cargarReportes, child: const Text('Reintentar'))])) : lista.isEmpty ? const Center(child: Text('Sin reportes para este filtro', style: TextStyle(color: Colors.white70))) : ListView.builder(itemCount: lista.length, itemBuilder: (ctx, i) { final r = lista[i]; return Card(color: _tarjeta, margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), child: ListTile(title: Text(r.titulo, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), subtitle: Text('${r.tipo} • ${r.tipoGrafica}\n${_fecha(r.fechaInicio)} - ${_fecha(r.fechaFin)}${r.observaciones.isNotEmpty ? '\n${r.observaciones}' : ''}', style: const TextStyle(color: Colors.white70)), trailing: Row(mainAxisSize: MainAxisSize.min, children: [IconButton(icon: const Icon(Icons.edit, color: Colors.white), onPressed: () => _formulario(reporte: r)), IconButton(icon: const Icon(Icons.delete, color: Colors.white), onPressed: () => _confirmarEliminar(r))]))); })),
      ]),
      floatingActionButton: FloatingActionButton(backgroundColor: _naranja, onPressed: () => _formulario(), child: const Icon(Icons.add, color: Colors.black)),
    );
  }
}
