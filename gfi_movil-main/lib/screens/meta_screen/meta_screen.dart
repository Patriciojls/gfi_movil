import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/meta_model/meta_model.dart';
import 'package:gfi_movil/data/repositories/meta_repository/meta_repository.dart';
import 'package:gfi_movil/screens/meta_screen/meta_form.dart';

class MetaScreen extends StatefulWidget {
  const MetaScreen({super.key});

  @override
  State<MetaScreen> createState() => _MetaScreenState();
}

class _MetaScreenState extends State<MetaScreen> {
  // Definir instancias del modelo y repository
  final MetaRepository datosMetas = MetaRepository();
  late Future<MetaModel> _futureMetas;

  // Aquí inicia el manejo de estados
  @override
  void initState() {
    super.initState();
    _refrescarListaMetas();
  }

  void _refrescarListaMetas() {
    setState(() {
      _futureMetas = datosMetas.getAllMetas();
    });
  }

  // Método que abrirá el formulario para insertar y/o modificar una meta
  Future<void> _abrirMetaForm({Datum? meta}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MetaForm(meta: meta),
      ),
    );

    // Actualizar la lista si se creó o modificó un registro
    if (result == true && mounted) {
      _refrescarListaMetas();
    }
  }

  // Suma dinero ahorrado a la meta y la actualiza en la API (PUT)
  Future<void> _abonarMeta(Datum meta) async {
    final abonoController = TextEditingController();

    final abono = await showDialog<double>(
      context: context,
      builder: (contextoDialogo) => AlertDialog(
        title: const Text("Agregar ahorro"),
        content: TextField(
          controller: abonoController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: "Monto a agregar",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contextoDialogo, null),
            child: const Text("Cancelar"),
          ),
          TextButton(
            onPressed: () {
              final monto = double.tryParse(abonoController.text.trim());
              if (monto != null && monto > 0) {
                Navigator.pop(contextoDialogo, monto);
              }
            },
            child: const Text("Guardar", style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );

    if (abono == null || !mounted) return;

    final metaActualizada = Datum(
      idMeta: meta.idMeta,
      titulo: meta.titulo,
      actual: meta.actual + abono,
      total: meta.total,
      fecha: meta.fecha,
    );

    bool resultado = await datosMetas.guardarDatos(context, metaActualizada);
    if (resultado && mounted) {
      _refrescarListaMetas();
    }
  }

  // Método que realizará la eliminación de la meta
  void _eliminarMeta(Datum meta) async {
    if (meta.idMeta == null) return;
    bool resultado = await datosMetas.deleteMeta(context, meta.idMeta!);
    if (resultado && mounted) {
      _refrescarListaMetas();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Metas de ahorro"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<MetaModel>(
        future: _futureMetas,
        builder: (context, snapshot) {
          // Cuando se carguen los datos del snapshot
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SpinKitDualRing(
                color: Color(0xFFFF9800),
                size: 50,
              ),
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
                      onPressed: _refrescarListaMetas,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Reintentar"),
                    ),
                  ],
                ),
              ),
            );
          }

          // Variable que controla todo el contenido de la API usando snapshot
          final dataMetas = snapshot.data?.data ?? [];

          if (dataMetas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    "No tienes metas de ahorro",
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9800),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _abrirMetaForm(),
                    icon: const Icon(Icons.add),
                    label: const Text("Agregar meta"),
                  ),
                ],
              ),
            );
          }

          // Diseño de la interfaz que consume los datos de la API
          return RefreshIndicator(
            color: const Color(0xFFFF9800),
            onRefresh: () async {
              _refrescarListaMetas();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: dataMetas.length,
              itemBuilder: (BuildContext context, int index) {
                final datos = dataMetas[index];

                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFFFF9800).withValues(alpha: 0.15),
                      child: const Icon(Icons.savings, color: Color(0xFFFF9800)),
                    ),
                    title: Text(
                      datos.titulo,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text("Ahorrado: \$${datos.actual.toStringAsFixed(2)} de \$${datos.total.toStringAsFixed(2)}"),
                        const SizedBox(height: 6),
                        // Barra con el avance de la meta
                        LinearProgressIndicator(
                          value: datos.progreso,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(4),
                          color: const Color(0xFFFF9800),
                          backgroundColor: Colors.grey.shade800,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${(datos.progreso * 100).toStringAsFixed(0)}% · Fecha límite: ${datos.fecha}",
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (value) {
                        switch (value) {
                          case 'Ver':
                            _abonarMeta(datos);
                            break;
                          case 'Editar':
                            _abrirMetaForm(meta: datos);
                            break;
                          case 'Eliminar':
                            _eliminarMeta(datos);
                            break;
                        }
                      },
                      itemBuilder: (BuildContext context) => [
                        const PopupMenuItem(
                          value: 'Ver',
                          child: Row(
                            children: [
                              Icon(Icons.add_card, color: Colors.green),
                              SizedBox(width: 10),
                              Text("Agregar ahorro"),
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
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
        onPressed: () {
          _abrirMetaForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
