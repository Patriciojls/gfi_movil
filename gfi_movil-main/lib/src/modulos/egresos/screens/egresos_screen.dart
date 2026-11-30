import 'package:flutter/material.dart';
import '../models/egreso.dart';
import '../repositories/egresos_repository.dart';
import 'egreso_form_screen.dart';

// Colores del tema GFI
const Color _fondo = Color(0xFF121212);
const Color _tarjeta = Color(0xFF1E1E1E);
const Color _borde = Color(0xFF2A2A2D);
const Color _gris = Color(0xFF9E9E9E);
const Color _acento = Color(0xFFFF9800);

/// Pantalla principal del módulo de egresos:
/// resumen (este mes, promedio, total del año) + historial conectado a la API.
class EgresosScreen extends StatefulWidget {
  const EgresosScreen({super.key});

  @override
  State<EgresosScreen> createState() => _EgresosScreenState();
}

class _EgresosScreenState extends State<EgresosScreen> {
  final _repositorio = EgresosRepository();
  late Future<List<Egreso>> _egresos;

  @override
  void initState() {
    super.initState();
    _egresos = _repositorio.obtenerEgresos();
  }

  // Vuelve a pedir los datos a la API
  Future<void> _recargar() async {
    setState(() {
      _egresos = _repositorio.obtenerEgresos();
    });
    await _egresos.catchError((_) => <Egreso>[]);
  }

  // Abre el formulario (nuevo o edición) y recarga si se guardó algo
  Future<void> _abrirFormulario([Egreso? egreso]) async {
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EgresoFormScreen(egreso: egreso)),
    );
    if (guardado == true) _recargar();
  }

  Future<void> _eliminar(Egreso egreso) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contexto) => AlertDialog(
        title: const Text('Eliminar egreso'),
        content: Text('¿Seguro que quieres eliminar "${egreso.descripcion}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexto, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(contexto, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmar != true || egreso.id == null) return;

    try {
      final mensaje = await _repositorio.eliminarEgreso(egreso.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
      _recargar();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Menú que aparece al tocar un egreso de la tabla
  void _mostrarOpciones(Egreso egreso) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _tarjeta,
      builder: (contexto) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: _acento),
              title: const Text('Editar'),
              onTap: () {
                Navigator.pop(contexto);
                _abrirFormulario(egreso);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Eliminar'),
              onTap: () {
                Navigator.pop(contexto);
                _eliminar(egreso);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        backgroundColor: _acento,
        foregroundColor: Colors.white,
        title: const Text('Registro de Egresos', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), tooltip: 'Recargar', onPressed: _recargar),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _acento,
        foregroundColor: Colors.white,
        tooltip: 'Nuevo egreso',
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Egreso>>(
        future: _egresos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: _acento));
          }
          if (snapshot.hasError) {
            return _crearError(snapshot.error.toString());
          }
          return RefreshIndicator(
            color: _acento,
            onRefresh: _recargar,
            child: _crearContenido(snapshot.data ?? []),
          );
        },
      ),
    );
  }

  Widget _crearContenido(List<Egreso> egresos) {
    // Cálculos del resumen
    final hoy = DateTime.now();
    double esteMes = 0;
    double totalAnio = 0;
    double total = 0;
    for (final e in egresos) {
      total += e.monto;
      final fecha = e.fechaComoDateTime;
      if (fecha != null && fecha.year == hoy.year) {
        totalAnio += e.monto;
        if (fecha.month == hoy.month) esteMes += e.monto;
      }
    }
    final promedio = egresos.isEmpty ? 0.0 : total / egresos.length;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Administra el dinero que sale de tu cuenta.',
              style: TextStyle(color: _gris, fontSize: 14)),
          const SizedBox(height: 20),
          // Tarjetas de resumen
          Row(children: [
            _crearResumen(Icons.event_note, 'ESTE MES', _dinero(esteMes)),
            const SizedBox(width: 10),
            _crearResumen(Icons.show_chart, 'PROMEDIO', _dinero(promedio)),
            const SizedBox(width: 10),
            _crearResumen(Icons.account_balance, 'TOTAL AÑO', _dinero(totalAnio)),
          ]),
          const SizedBox(height: 24),
          const Text('Historial de Salidas',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          const Text('Toca un egreso para editarlo o eliminarlo.',
              style: TextStyle(color: _gris, fontSize: 12)),
          const SizedBox(height: 12),
          if (egresos.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                  color: _tarjeta,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _borde)),
              child: const Text('Aún no hay egresos registrados.\nPresiona + para agregar uno.',
                  textAlign: TextAlign.center, style: TextStyle(color: _gris)),
            )
          else
            // Tabla con scroll horizontal (ocupa todo el ancho si hay espacio)
            LayoutBuilder(
              builder: (context, restricciones) {
                final ancho = restricciones.maxWidth > 550 ? restricciones.maxWidth : 550.0;
                return Container(
                  decoration: BoxDecoration(
                      color: _tarjeta,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _borde)),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: ancho,
                      child: Column(children: [
                        _crearFila('FECHA', 'CATEGORÍA', Icons.category, 'DESCRIPCIÓN', 'MONTO',
                            esEncabezado: true),
                        for (final e in egresos)
                          InkWell(
                            onTap: () => _mostrarOpciones(e),
                            child: _crearFila(
                              _fechaCorta(e.fecha),
                              e.categoria,
                              _iconoCategoria(e.categoria),
                              e.descripcion,
                              '-${_dinero(e.monto)}',
                            ),
                          ),
                      ]),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _crearError(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text('Error al cargar los egresos:\n${error.replaceFirst('Exception: ', '')}',
                textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _recargar,
              icon: const Icon(Icons.refresh, color: _acento),
              label: const Text('Reintentar', style: TextStyle(color: _acento)),
            ),
          ],
        ),
      ),
    );
  }

  // Tarjetas de arriba
  Widget _crearResumen(IconData icono, String titulo, String valor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: _tarjeta,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borde)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icono, color: _acento, size: 24),
          const SizedBox(height: 8),
          Text(titulo, style: const TextStyle(color: _gris, fontSize: 11)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(valor,
                style: const TextStyle(color: _acento, fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
    );
  }

  // Filas y encabezado de la tabla
  Widget _crearFila(String c1, String c2, IconData icono, String c3, String c4,
      {bool esEncabezado = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: _borde))),
      child: Row(
        children: [
          SizedBox(
              width: 60,
              child: Text(c1,
                  style: TextStyle(
                      color: esEncabezado ? _gris : Colors.white,
                      fontSize: 13,
                      fontWeight: esEncabezado ? FontWeight.bold : FontWeight.normal))),
          SizedBox(
              width: 150,
              child: Row(children: [
                Icon(icono, color: _acento, size: 18),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(c2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: esEncabezado ? _gris : _acento,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ),
              ])),
          Expanded(
              child: Text(c3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: esEncabezado ? _gris : Colors.white, fontSize: 13))),
          SizedBox(
              width: 110,
              child: Text(c4,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                      color: esEncabezado ? _gris : _acento,
                      fontSize: 13,
                      fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  // "2026-07-09" -> "09/07"
  String _fechaCorta(String fecha) {
    final partes = fecha.split('-');
    return partes.length == 3 ? '${partes[2]}/${partes[1]}' : fecha;
  }

  // 5500 -> "$5,500"   |   2150.5 -> "$2,150.50"
  String _dinero(double valor) {
    final tieneCentavos = (valor * 100).round() % 100 != 0;
    final texto = valor.toStringAsFixed(tieneCentavos ? 2 : 0);
    final partes = texto.split('.');
    final enteros = partes[0].replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
    return '\$$enteros${partes.length > 1 ? '.${partes[1]}' : ''}';
  }

  IconData _iconoCategoria(String categoria) {
    switch (categoria) {
      case 'Renta':
        return Icons.home;
      case 'Comida':
        return Icons.shopping_cart;
      case 'Transporte':
        return Icons.directions_car;
      case 'Servicios':
        return Icons.bolt;
      case 'Entretenimiento':
        return Icons.movie;
      case 'Salud':
        return Icons.local_hospital;
      case 'Educación':
        return Icons.school;
      default:
        return Icons.category;
    }
  }
}
