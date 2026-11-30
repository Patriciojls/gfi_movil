import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:app_actividad5_cruv/data/models/ingreso_model/ingreso_model.dart';
import 'package:app_actividad5_cruv/data/repositories/ingreso_repository/ingreso_repository.dart';
import 'package:app_actividad5_cruv/screens/ingreso_screen/ingreso_detalle_screen.dart';
import 'package:app_actividad5_cruv/screens/ingreso_screen/ingreso_form_screen.dart';

class IngresoScreen extends StatefulWidget {
  const IngresoScreen({super.key});

  @override
  State<IngresoScreen> createState() => _IngresoScreenState();
}

class _IngresoScreenState extends State<IngresoScreen> {
  final IngresoRepository datosIngresos = IngresoRepository();
  late Future<IngresoModel> _futureIngresos;

  @override
  void initState() {
    super.initState();
    _refrescarListaIngresos();
  }

  void _refrescarListaIngresos() {
    setState(() {
      _futureIngresos = datosIngresos.getAllIngresos();
    });
  }

  Future<void> _abrirIngresoForm({Ingreso? ingreso}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IngresoForm(ingreso: ingreso),
      ),
    );

    if (result == true && mounted) {
      _refrescarListaIngresos();
    }
  }

  void _verDetalle(Ingreso ingreso) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => IngresoDetalle(ingreso: ingreso),
      ),
    );
  }

  void _eliminarIngreso(Ingreso ingreso) async {
    if (ingreso.idIngreso == null) return;
    bool resultado =
        await datosIngresos.deleteIngreso(context, ingreso.idIngreso!);
    if (resultado && mounted) {
      _refrescarListaIngresos();
    }
  }

  IconData _obtenerIconoCategoria(String categoria) {
    switch (categoria.toLowerCase()) {
      case 'salario':
        return Icons.work_rounded;
      case 'freelance':
        return Icons.laptop_mac_rounded;
      case 'ventas':
        return Icons.storefront_rounded;
      default:
        return Icons.attach_money_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Ingresos"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<IngresoModel>(
        future: _futureIngresos,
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
                      onPressed: _refrescarListaIngresos,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Reintentar"),
                    ),
                  ],
                ),
              ),
            );
          }

          final listaIngresos = snapshot.data?.data ?? [];

          if (listaIngresos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined,
                      size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    "No hay ingresos registrados aún",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9800),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _abrirIngresoForm(),
                    icon: const Icon(Icons.add),
                    label: const Text("Agregar primer ingreso"),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: const Color(0xFFFF9800),
            onRefresh: () async {
              _refrescarListaIngresos();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: listaIngresos.length,
              itemBuilder: (BuildContext context, int index) {
                final datos = listaIngresos[index];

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
                          style: TextStyle(color: Colors.grey.shade700),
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
                          "+\$${datos.monto}",
                          style: const TextStyle(
                            color: Colors.green,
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
                                _abrirIngresoForm(ingreso: datos);
                                break;
                              case 'Eliminar':
                                _eliminarIngreso(datos);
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
          _abrirIngresoForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
