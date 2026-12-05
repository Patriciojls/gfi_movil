import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/meta_model/meta_model.dart';
import 'package:gfi_movil/data/repositories/meta_repository/meta_repository.dart';

class MetaForm extends StatefulWidget {
  final Datum? meta;

  const MetaForm({super.key, this.meta});

  @override
  State<MetaForm> createState() => _MetaFormState();
}

class _MetaFormState extends State<MetaForm> {
  final _formMetas = GlobalKey<FormState>();
  final MetaRepository metaRepo = MetaRepository();

  late TextEditingController tituloController;
  late TextEditingController actualController;
  late TextEditingController totalController;
  late TextEditingController fechaController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    tituloController = TextEditingController(text: widget.meta?.titulo ?? "");
    actualController = TextEditingController(text: widget.meta?.actual.toString() ?? "0");
    totalController = TextEditingController(text: widget.meta?.total.toString() ?? "");
    fechaController = TextEditingController(text: widget.meta?.fecha ?? "");
  }

  @override
  void dispose() {
    tituloController.dispose();
    actualController.dispose();
    totalController.dispose();
    fechaController.dispose();
    super.dispose();
  }

  // Abre el calendario y guarda la fecha límite con formato AAAA-MM-DD
  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(fechaController.text) ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        final mes = picked.month.toString().padLeft(2, '0');
        final dia = picked.day.toString().padLeft(2, '0');
        fechaController.text = "${picked.year}-$mes-$dia";
      });
    }
  }

  Future<void> _guardarMeta() async {
    if (!_formMetas.currentState!.validate()) {
      return;
    }

    // Crear el objeto con los datos capturados
    Datum meta = Datum(
      idMeta: widget.meta?.idMeta,
      titulo: tituloController.text.trim(),
      actual: double.parse(actualController.text.trim()),
      total: double.parse(totalController.text.trim()),
      fecha: fechaController.text.trim(),
    );

    setState(() {
      _isLoading = true;
    });

    bool success = await metaRepo.guardarDatos(context, meta);

    if (!mounted) return;

    if (success) {
      // Regresar a MetaScreen y enviar confirmación
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  InputDecoration _decoracion(String label, IconData icono) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icono, color: const Color(0xFFFF9800)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool esEdicion = widget.meta != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? "Editar meta" : "Nueva meta de ahorro"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formMetas,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: tituloController,
                decoration: _decoracion("Título de la meta", Icons.flag),
                validator: (value) => value == null || value.trim().isEmpty ? "El título es obligatorio" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: actualController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoracion("Monto ahorrado actual", Icons.savings),
                validator: (value) {
                  final numero = double.tryParse(value?.trim() ?? "");
                  if (numero == null || numero < 0) {
                    return "Debe ser un número mayor o igual a 0";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: totalController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoracion("Monto objetivo", Icons.attach_money),
                validator: (value) {
                  final numero = double.tryParse(value?.trim() ?? "");
                  if (numero == null || numero <= 0) {
                    return "El objetivo debe ser un número mayor a 0";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: fechaController,
                readOnly: true,
                onTap: _seleccionarFecha,
                decoration: _decoracion("Fecha límite", Icons.calendar_today),
                validator: (value) => value == null || value.isEmpty ? "Seleccione la fecha límite" : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _guardarMeta,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF9800),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: _isLoading
                    ? const SpinKitWave(size: 25, color: Colors.white)
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(esEdicion ? Icons.save : Icons.add_rounded),
                          const SizedBox(width: 10),
                          Text(esEdicion ? "Actualizar" : "Crear"),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
