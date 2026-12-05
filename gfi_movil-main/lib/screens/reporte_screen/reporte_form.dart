import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/reporte_model/reporte_model.dart';
import 'package:gfi_movil/data/repositories/reporte_repository/reporte_repository.dart';

class ReporteForm extends StatefulWidget {
  final Datum? reporte;

  const ReporteForm({super.key, this.reporte});

  @override
  State<ReporteForm> createState() => _ReporteFormState();
}

class _ReporteFormState extends State<ReporteForm> {
  final _formReportes = GlobalKey<FormState>();
  final ReporteRepository reporteRepo = ReporteRepository();

  late TextEditingController tituloController;
  late TextEditingController fechaInicioController;
  late TextEditingController fechaFinController;
  late TextEditingController observacionesController;
  bool _isLoading = false;

  // Variables que controlan los valores de las listas desplegables
  // (son los mismos valores que acepta la API)
  String? seleccionTipo;
  String? seleccionGrafica;

  @override
  void initState() {
    super.initState();
    tituloController = TextEditingController(text: widget.reporte?.titulo ?? "");
    fechaInicioController = TextEditingController(text: widget.reporte?.fechaInicio ?? "");
    fechaFinController = TextEditingController(text: widget.reporte?.fechaFin ?? "");
    observacionesController = TextEditingController(text: widget.reporte?.observaciones ?? "");
    seleccionTipo = widget.reporte?.tipo;
    seleccionGrafica = widget.reporte?.tipoGrafica;
  }

  @override
  void dispose() {
    tituloController.dispose();
    fechaInicioController.dispose();
    fechaFinController.dispose();
    observacionesController.dispose();
    super.dispose();
  }

  // Abre el calendario y escribe la fecha (AAAA-MM-DD) en el campo indicado
  Future<void> _seleccionarFecha(TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(controller.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        final mes = picked.month.toString().padLeft(2, '0');
        final dia = picked.day.toString().padLeft(2, '0');
        controller.text = "${picked.year}-$mes-$dia";
      });
    }
  }

  Future<void> _guardarReporte() async {
    if (!_formReportes.currentState!.validate()) {
      return;
    }

    // Crear el objeto con los datos capturados
    Datum reporte = Datum(
      idReporte: widget.reporte?.idReporte,
      titulo: tituloController.text.trim(),
      tipo: seleccionTipo ?? "balance",
      fechaInicio: fechaInicioController.text.trim(),
      fechaFin: fechaFinController.text.trim(),
      tipoGrafica: seleccionGrafica ?? "barras",
      observaciones: observacionesController.text.trim(),
    );

    setState(() {
      _isLoading = true;
    });

    bool success = await reporteRepo.guardarDatos(context, reporte);

    if (!mounted) return;

    if (success) {
      // Regresar a ReporteScreen y enviar confirmación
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
    final bool esEdicion = widget.reporte != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? "Editar reporte" : "Nuevo reporte"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formReportes,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: tituloController,
                decoration: _decoracion("Título del reporte", Icons.title),
                validator: (value) => value == null || value.trim().isEmpty ? "El título es obligatorio" : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: seleccionTipo,
                decoration: _decoracion("Tipo de reporte", Icons.category),
                hint: const Text("Seleccione el tipo"),
                items: const [
                  DropdownMenuItem(value: "ingresos", child: Text("Ingresos")),
                  DropdownMenuItem(value: "egresos", child: Text("Egresos")),
                  DropdownMenuItem(value: "balance", child: Text("Balance")),
                ],
                onChanged: (value) {
                  setState(() {
                    seleccionTipo = value;
                  });
                },
                validator: (value) => value == null ? "El tipo es obligatorio" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: fechaInicioController,
                readOnly: true,
                onTap: () => _seleccionarFecha(fechaInicioController),
                decoration: _decoracion("Fecha de inicio", Icons.calendar_today),
                validator: (value) => value == null || value.isEmpty ? "Seleccione la fecha de inicio" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: fechaFinController,
                readOnly: true,
                onTap: () => _seleccionarFecha(fechaFinController),
                decoration: _decoracion("Fecha de fin", Icons.event),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Seleccione la fecha de fin";
                  }
                  // La fecha de inicio no puede ser posterior a la de fin (la API también lo valida)
                  final inicio = DateTime.tryParse(fechaInicioController.text);
                  final fin = DateTime.tryParse(value);
                  if (inicio != null && fin != null && inicio.isAfter(fin)) {
                    return "La fecha de fin debe ser posterior a la de inicio";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: seleccionGrafica,
                decoration: _decoracion("Tipo de gráfica", Icons.pie_chart),
                hint: const Text("Seleccione la gráfica"),
                items: const [
                  DropdownMenuItem(value: "barras", child: Text("Barras")),
                  DropdownMenuItem(value: "circular", child: Text("Circular")),
                ],
                onChanged: (value) {
                  setState(() {
                    seleccionGrafica = value;
                  });
                },
                validator: (value) => value == null ? "El tipo de gráfica es obligatorio" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: observacionesController,
                maxLines: 3,
                maxLength: 255,
                decoration: _decoracion("Observaciones (opcional)", Icons.notes),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading ? null : _guardarReporte,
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
