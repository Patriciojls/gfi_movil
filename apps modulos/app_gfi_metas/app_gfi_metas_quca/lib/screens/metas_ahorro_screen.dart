import 'package:flutter/material.dart';
import '../data/models/meta_model.dart';
import '../data/repositories/meta_repository.dart';

class MetasAhorroScreen extends StatefulWidget {
  const MetasAhorroScreen({super.key});

  @override
  State<MetasAhorroScreen> createState() => _MetasAhorroScreenState();
}

class _MetasAhorroScreenState extends State<MetasAhorroScreen> {
  static const Color orange = Color(0xFFE67E22);
  static const Color darkCard = Color(0xFF1A1A1A);

  final MetaRepository _repository = MetaRepository();
  late Future<List<MetaModel>> _futureMetas;

  @override
  void initState() {
    super.initState();
    _recargarMetas();
  }

  void _recargarMetas() {
    setState(() {
      _futureMetas = _repository.obtenerMetas();
    });
  }

  void _mostrarMensaje(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: darkCard,
        content: Text(texto, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  InputDecoration _estiloCampo(String label, {IconData? icono}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      suffixIcon: icono != null ? Icon(icono, color: orange) : null,
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade700),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: orange, width: 2),
      ),
    );
  }

  Future<void> _mostrarFormulario({MetaModel? metaExistente}) async {
    final tituloCtrl = TextEditingController(text: metaExistente?.titulo ?? '');
    final actualCtrl = TextEditingController(
      text: metaExistente != null ? metaExistente.actual.toString() : '',
    );
    final totalCtrl = TextEditingController(
      text: metaExistente != null ? metaExistente.total.toString() : '',
    );
    final fechaCtrl = TextEditingController(
      text: metaExistente?.fecha ?? DateTime.now().toString().split(' ')[0],
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: Colors.grey.shade800),
        ),
        title: Text(
          metaExistente == null ? 'Nueva Meta de Ahorro' : 'Editar Meta',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tituloCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: _estiloCampo('Título de la meta'),
              ),
              TextField(
                controller: actualCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: _estiloCampo('Monto ahorrado actual (\$)'),
              ),
              TextField(
                controller: totalCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: _estiloCampo('Monto objetivo total (\$)'),
              ),
              TextField(
                controller: fechaCtrl,
                readOnly: true,
                style: const TextStyle(color: Colors.white),
                decoration: _estiloCampo(
                  'Fecha límite',
                  icono: Icons.calendar_today,
                ),
                onTap: () async {
                  final seleccionada = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2035),
                  );
                  if (seleccionada != null) {
                    fechaCtrl.text = seleccionada.toString().split(' ')[0];
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final titulo = tituloCtrl.text.trim();
              final actual = double.tryParse(actualCtrl.text.trim());
              final total = double.tryParse(totalCtrl.text.trim());
              final fecha = fechaCtrl.text.trim();

              if (titulo.isEmpty || actual == null || total == null || fecha.isEmpty) {
                _mostrarMensaje('Completa todos los campos correctamente');
                return;
              }

              final meta = MetaModel(
                id: metaExistente?.id,
                titulo: titulo,
                actual: actual,
                total: total,
                fecha: fecha,
              );

              bool exito;
              if (metaExistente == null) {
                exito = await _repository.crearMeta(meta);
              } else {
                exito = await _repository.actualizarMeta(meta);
              }

              if (!context.mounted) return;
              Navigator.pop(context);

              if (exito) {
                _mostrarMensaje(
                  metaExistente == null ? 'Meta registrada' : 'Meta actualizada',
                );
                _recargarMetas();
              } else {
                _mostrarMensaje('Error al guardar en el servidor');
              }
            },
            child: const Text(
              'Guardar',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _eliminarMeta(int id) async {
    final exito = await _repository.eliminarMeta(id);
    if (exito) {
      _mostrarMensaje('Meta eliminada');
      _recargarMetas();
    } else {
      _mostrarMensaje('No se pudo eliminar la meta');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Image.asset(
              'assets/logo_web.png',
              height: 40,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Metas de Ahorro',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: orange),
            onPressed: _recargarMetas,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              'Administra tus metas y da seguimiento a tu progreso',
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<MetaModel>>(
              future: _futureMetas,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: orange),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(
                        'Error de conexión con la API:\n${snapshot.error}',
                        style: const TextStyle(color: Colors.redAccent),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                final metas = snapshot.data ?? [];
                if (metas.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay metas registradas. Presiona + para agregar una.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: metas.length,
                  itemBuilder: (context, index) {
                    final meta = metas[index];
                    final progreso = meta.total > 0
                        ? (meta.actual / meta.total).clamp(0.0, 1.0)
                        : 0.0;

                    return Card(
                      color: darkCard,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.grey.shade800),
                      ),
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    meta.titulo,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit, color: orange),
                                  onPressed: () =>
                                      _mostrarFormulario(metaExistente: meta),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () {
                                    if (meta.id != null) _eliminarMeta(meta.id!);
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Ahorrado: \$${meta.actual.toStringAsFixed(2)} / \$${meta.total.toStringAsFixed(2)}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progreso,
                                minHeight: 8,
                                backgroundColor: Colors.grey.shade800,
                                color: orange,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Fecha límite: ${meta.fecha}',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${(progreso * 100).toStringAsFixed(1)}%',
                                  style: const TextStyle(
                                    color: orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        backgroundColor: orange,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}