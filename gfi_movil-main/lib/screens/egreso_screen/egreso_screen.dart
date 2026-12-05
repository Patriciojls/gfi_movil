import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/egreso_model/egreso_model.dart';
import 'package:gfi_movil/data/repositories/egreso_repository/egreso_repository.dart';
import 'package:gfi_movil/screens/egreso_screen/egreso_detalle.dart';
import 'package:gfi_movil/screens/egreso_screen/egreso_form.dart';

class EgresoScreen extends StatefulWidget {
  const EgresoScreen({super.key});

  @override
  State<EgresoScreen> createState() => _EgresoScreenState();
}

class _EgresoScreenState extends State<EgresoScreen> {
  final EgresoRepository datosEgresos = EgresoRepository();
  late Future<EgresoModel> _futureEgresos;

  @override
  void initState() {
    super.initState();
    _refrescarListaEgresos();
  }

  void _refrescarListaEgresos() {
    setState(() {
      _futureEgresos = datosEgresos.getAllEgresos();
    });
  }

  Future<void> _abrirEgresoForm({Datum? egreso}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EgresoForm(egreso: egreso),
      ),
    );

    if (result == true && mounted) {
      _refrescarListaEgresos();
    }
  }

  void _verDetalle(Datum egreso) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EgresoDetalle(egreso: egreso),
      ),
    );
  }

  void _eliminarEgreso(Datum egreso) async {
    if (egreso.idEgreso == null) return;
    bool resultado =
        await datosEgresos.deleteEgreso(context, egreso.idEgreso!);
    if (resultado && mounted) {
      _refrescarListaEgresos();
    }
  }

  IconData _obtenerIconoCategoria(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'renta':
        return Icons.home_rounded;
      case 'comida':
        return Icons.restaurant_rounded;
      case 'transporte':
        return Icons.directions_bus_rounded;
      case 'servicios':
        return Icons.bolt_rounded;
      case 'entretenimiento':
        return Icons.movie_rounded;
      case 'salud':
        return Icons.local_hospital_rounded;
      case 'educación':
        return Icons.school_rounded;
      default:
        return Icons.shopping_bag_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Egresos"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<EgresoModel>(
        future: _futureEgresos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SpinKitRing(
                color: Color(0xFFFF9800),
                size: 50,
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        color: Colors.red, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      "Error al cargar los datos:\n${snapshot.error}",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _refrescarListaEgresos,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Reintentar"),
                    ),
                  ],
                ),
              ),
            );
          }

          final listaEgresos = snapshot.data?.data ?? [];

          if (listaEgresos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    "No hay egresos registrados aún",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9800),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _abrirEgresoForm(),
                    icon: const Icon(Icons.add),
                    label: const Text("Agregar primer egreso"),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: const Color(0xFFFF9800),
            onRefresh: () async {
              _refrescarListaEgresos();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: listaEgresos.length,
              itemBuilder: (BuildContext context, int index) {
                final datos = listaEgresos[index];

                return Card(
                  elevation: 3,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor:
                          const Color(0xFFFF9800).withValues(alpha: 0.15),
                      child: Icon(
                        _obtenerIconoCategoria(datos.categoria),
                        color: const Color(0xFFFF9800),
                      ),
                    ),
                    title: Text(
                      datos.categoria,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        Text(
                          datos.descripcion,
                          style: TextStyle(color: Colors.grey.shade400),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          datos.fecha,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Monto en verde estilo GFI
                        Text(
                          "-\$${datos.monto.toStringAsFixed(2)}",
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Menú popup igual al del profesor
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) {
                            switch (value) {
                              case 'Ver':
                                _verDetalle(datos);
                                break;
                              case 'Editar':
                                _abrirEgresoForm(egreso: datos);
                                break;
                              case 'Eliminar':
                                _eliminarEgreso(datos);
                                break;
                            }
                          },
                          itemBuilder: (BuildContext context) => [
                            const PopupMenuItem(
                              value: 'Ver',
                              child: Row(
                                children: [
                                  Icon(Icons.visibility, color: Colors.green),
                                  SizedBox(width: 10),
                                  Text("Ver más"),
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
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
        onPressed: () {
          _abrirEgresoForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
