import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/reporte_model/reporte_model.dart';
import 'package:gfi_movil/data/repositories/reporte_repository/reporte_repository.dart';
import 'package:gfi_movil/screens/reporte_screen/reporte_detalle.dart';
import 'package:gfi_movil/screens/reporte_screen/reporte_form.dart';

class ReporteScreen extends StatefulWidget {
  const ReporteScreen({super.key});

  @override
  State<ReporteScreen> createState() => _ReporteScreenState();
}

class _ReporteScreenState extends State<ReporteScreen> {
  // Definir instancias del modelo y repository
  final ReporteRepository datosReportes = ReporteRepository();
  late Future<ReporteModel> _futureReportes;

  // Filtro por tipo de reporte (se aplica sobre la lista que llega de la API)
  String filtroTipo = "todos";

  // Aquí inicia el manejo de estados
  @override
  void initState() {
    super.initState();
    _refrescarListaReportes();
  }

  void _refrescarListaReportes() {
    setState(() {
      _futureReportes = datosReportes.getAllReportes();
    });
  }

  // Método que abrirá el formulario para insertar y/o modificar un reporte
  Future<void> _abrirReporteForm({Datum? reporte}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReporteForm(reporte: reporte),
      ),
    );

    // Actualizar la lista si se creó o modificó un registro
    if (result == true && mounted) {
      _refrescarListaReportes();
    }
  }

  // Abre el resumen del reporte (totales y gráfica)
  void _verResumen(Datum reporte) {
    if (reporte.idReporte == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReporteDetalle(reporte: reporte),
      ),
    );
  }

  // Método que realizará la eliminación del reporte
  void _eliminarReporte(Datum reporte) async {
    if (reporte.idReporte == null) return;
    bool resultado = await datosReportes.deleteReporte(context, reporte.idReporte!);
    if (resultado && mounted) {
      _refrescarListaReportes();
    }
  }

  IconData _iconoTipo(String tipo) {
    switch (tipo) {
      case "ingresos":
        return Icons.trending_up;
      case "egresos":
        return Icons.trending_down;
      default:
        return Icons.account_balance;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reportes"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Lista desplegable para filtrar por tipo
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: DropdownButtonFormField<String>(
              initialValue: filtroTipo,
              decoration: const InputDecoration(
                labelText: "Filtrar por tipo",
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: "todos", child: Text("Todos")),
                DropdownMenuItem(value: "ingresos", child: Text("Ingresos")),
                DropdownMenuItem(value: "egresos", child: Text("Egresos")),
                DropdownMenuItem(value: "balance", child: Text("Balance")),
              ],
              onChanged: (value) {
                setState(() {
                  filtroTipo = value ?? "todos";
                });
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<ReporteModel>(
              future: _futureReportes,
              builder: (context, snapshot) {
                // Cuando se carguen los datos del snapshot
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: SpinKitDualRing(color: Color(0xFFFF9800), size: 50),
                  );
                }

                // Cuando surja un error durante la carga de datos
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error_outline, color: Colors.red, size: 48),
                          const SizedBox(height: 12),
                          Text(
                            "Error en la carga de datos:\n${snapshot.error}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _refrescarListaReportes,
                            icon: const Icon(Icons.refresh),
                            label: const Text("Reintentar"),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Variable que controla el contenido de la API, ya filtrado
                final dataReportes = (snapshot.data?.data ?? [])
                    .where((r) => filtroTipo == "todos" || r.tipo == filtroTipo)
                    .toList();

                if (dataReportes.isEmpty) {
                  return Center(
                    child: Text(
                      "No hay reportes para mostrar",
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                    ),
                  );
                }

                // Diseño de la interfaz que consume los datos de la API
                return RefreshIndicator(
                  color: const Color(0xFFFF9800),
                  onRefresh: () async {
                    _refrescarListaReportes();
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: dataReportes.length,
                    itemBuilder: (BuildContext context, int index) {
                      final datos = dataReportes[index];

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        child: ListTile(
                          onTap: () => _verResumen(datos),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                          leading: CircleAvatar(
                            radius: 24,
                            backgroundColor: const Color(0xFFFF9800).withValues(alpha: 0.15),
                            child: Icon(_iconoTipo(datos.tipo), color: const Color(0xFFFF9800)),
                          ),
                          title: Text(
                            datos.titulo,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Text(
                            "${datos.tipo} · gráfica de ${datos.tipoGrafica}\n${datos.fechaInicio} a ${datos.fechaFin}",
                          ),
                          isThreeLine: true,
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert),
                            onSelected: (value) {
                              switch (value) {
                                case 'Ver':
                                  _verResumen(datos);
                                  break;
                                case 'Editar':
                                  _abrirReporteForm(reporte: datos);
                                  break;
                                case 'Eliminar':
                                  _eliminarReporte(datos);
                                  break;
                              }
                            },
                            itemBuilder: (BuildContext context) => [
                              const PopupMenuItem(
                                value: 'Ver',
                                child: Row(
                                  children: [
                                    Icon(Icons.bar_chart, color: Colors.green),
                                    SizedBox(width: 10),
                                    Text("Ver resumen"),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'Editar',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit, color: Colors.orange),
                                    SizedBox(width: 10),
                                    Text("Editar"),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'Eliminar',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 10),
                                    Text("Eliminar"),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
        onPressed: () {
          _abrirReporteForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
