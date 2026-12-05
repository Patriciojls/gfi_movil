import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/deuda_model/deuda_model.dart';
import 'package:gfi_movil/data/repositories/deuda_repository/deuda_repository.dart';
import 'package:gfi_movil/screens/deuda_screen/deuda_detalle.dart';
import 'package:gfi_movil/screens/deuda_screen/deuda_form.dart';

class DeudaScreen extends StatefulWidget {
  const DeudaScreen({super.key});

  @override
  State<DeudaScreen> createState() => _DeudaScreenState();
}

class _DeudaScreenState extends State<DeudaScreen> {
  // Definir instancias del modelo y repository
  final DeudaRepository datosDeudas = DeudaRepository();
  late Future<DeudaModel> _futureDeudas;

  // Aquí inicia el manejo de estados
  @override
  void initState() {
    super.initState();
    _refrescarListaDeudas();
  }

  void _refrescarListaDeudas() {
    setState(() {
      _futureDeudas = datosDeudas.getAllDeudas();
    });
  }

  // Método que abrirá el formulario para insertar y/o modificar una deuda
  Future<void> _abrirDeudaForm({Datum? deuda}) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeudaForm(deuda: deuda),
      ),
    );

    // Actualizar la lista si se creó o modificó un registro
    if (result == true && mounted) {
      _refrescarListaDeudas();
    }
  }

  // Abre el detalle; ahí se pueden registrar abonos
  Future<void> _verDetalle(Datum deuda) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DeudaDetalle(deuda: deuda),
      ),
    );

    if (result == true && mounted) {
      _refrescarListaDeudas();
    }
  }

  // Método que realizará la eliminación de la deuda
  void _eliminarDeuda(Datum deuda) async {
    if (deuda.idDeuda == null) return;
    bool resultado = await datosDeudas.deleteDeuda(context, deuda.idDeuda!);
    if (resultado && mounted) {
      _refrescarListaDeudas();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mis Deudas"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<DeudaModel>(
        future: _futureDeudas,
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
                      onPressed: _refrescarListaDeudas,
                      icon: const Icon(Icons.refresh),
                      label: const Text("Reintentar"),
                    ),
                  ],
                ),
              ),
            );
          }

          // Variable que controla todo el contenido de la API usando snapshot
          final dataDeudas = snapshot.data?.data ?? [];

          if (dataDeudas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text(
                    "No tienes deudas registradas",
                    style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9800),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _abrirDeudaForm(),
                    icon: const Icon(Icons.add),
                    label: const Text("Agregar deuda"),
                  ),
                ],
              ),
            );
          }

          // Diseño de la interfaz que consume los datos de la API
          return RefreshIndicator(
            color: const Color(0xFFFF9800),
            onRefresh: () async {
              _refrescarListaDeudas();
            },
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: dataDeudas.length,
              itemBuilder: (BuildContext context, int index) {
                final datos = dataDeudas[index];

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
                      child: const Icon(Icons.request_quote, color: Color(0xFFFF9800)),
                    ),
                    title: Text(
                      datos.nombreDeuda,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text("Saldo: \$${datos.saldoPendiente.toStringAsFixed(2)} de \$${datos.montoTotal.toStringAsFixed(2)}"),
                        const SizedBox(height: 6),
                        // Barra con el porcentaje que ya se pagó
                        LinearProgressIndicator(
                          value: datos.porcentajePagado,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(4),
                          color: Colors.green,
                          backgroundColor: Colors.grey.shade800,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Próximo pago: ${datos.fechaProximoPago}",
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (value) {
                        switch (value) {
                          case 'Ver':
                            _verDetalle(datos);
                            break;
                          case 'Editar':
                            _abrirDeudaForm(deuda: datos);
                            break;
                          case 'Eliminar':
                            _eliminarDeuda(datos);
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
                              Text("Ver más / Abonar"),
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
          _abrirDeudaForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
