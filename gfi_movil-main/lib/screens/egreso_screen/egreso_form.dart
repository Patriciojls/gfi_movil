import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/egreso_model/egreso_model.dart';
import 'package:gfi_movil/data/repositories/egreso_repository/egreso_repository.dart';

class EgresoForm extends StatefulWidget {
  final Datum? egreso;

  const EgresoForm({super.key, this.egreso});

  @override
  State<EgresoForm> createState() => _EgresoFormState();
}

class _EgresoFormState extends State<EgresoForm> {
  final _formEgresos = GlobalKey<FormState>();
  final EgresoRepository repo = EgresoRepository();

  late TextEditingController fechaController;
  late TextEditingController descripcionController;
  late TextEditingController montoController;

  String? seleccionCategoria;
  bool _isLoading = false;

  final List<String> categorias = ['Renta', 'Comida', 'Transporte', 'Servicios', 'Entretenimiento', 'Salud', 'Educación', 'Otros'];

  @override
  void initState() {
    super.initState();
    fechaController = TextEditingController(text: widget.egreso?.fecha ?? "");
    descripcionController =
        TextEditingController(text: widget.egreso?.descripcion ?? "");
    montoController = TextEditingController(text: widget.egreso?.monto.toString() ?? "");

    // Si viene una categoría y existe en la lista, preseleccionarla
    if (widget.egreso != null && widget.egreso!.categoria.isNotEmpty) {
      if (categorias.contains(widget.egreso!.categoria)) {
        seleccionCategoria = widget.egreso!.categoria;
      } else {
        // En caso de que venga con otra categoría la añadimos para evitar error en el Dropdown
        categorias.add(widget.egreso!.categoria);
        seleccionCategoria = widget.egreso!.categoria;
      }
    }
  }

  @override
  void dispose() {
    fechaController.dispose();
    descripcionController.dispose();
    montoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    DateTime fechaInicial = DateTime.now();
    if (fechaController.text.isNotEmpty) {
      final partes = fechaController.text.split('-');
      if (partes.length == 3) {
        final anio = int.tryParse(partes[0]);
        final mes = int.tryParse(partes[1]);
        final dia = int.tryParse(partes[2]);
        if (anio != null && mes != null && dia != null) {
          fechaInicial = DateTime(anio, mes, dia);
        }
      }
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: fechaInicial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        final anio = picked.year.toString();
        final mes = picked.month.toString().padLeft(2, '0');
        final dia = picked.day.toString().padLeft(2, '0');
        fechaController.text = "$anio-$mes-$dia";
      });
    }
  }

  Future<void> _guardarEgreso() async {
    if (!_formEgresos.currentState!.validate()) {
      return;
    }

    final Datum nuevoEgreso = Datum(
      idEgreso: widget.egreso?.idEgreso,
      fecha: fechaController.text.trim(),
      categoria: seleccionCategoria ?? "",
      descripcion: descripcionController.text.trim(),
      monto: double.tryParse(montoController.text.trim()) ?? 0,
    );

    setState(() {
      _isLoading = true;
    });

    try {
      final bool success = await repo.guardarDatos(context, nuevoEgreso);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      //print("Error al guardar egreso: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool esEdicion = widget.egreso != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? "Editar Egreso" : "Nuevo Egreso"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(
              child: SpinKitWave(
                color: Color(0xFFFF9800),
                size: 50.0,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formEgresos,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Campo Descripción
                    TextFormField(
                      controller: descripcionController,
                      decoration: InputDecoration(
                        labelText: "Descripción",
                        prefixIcon: const Icon(Icons.description,
                            color: Color(0xFFFF9800)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "La descripción es obligatoria";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Campo Categoría Dropdown
                    DropdownButtonFormField<String>(
                      initialValue: seleccionCategoria,
                      decoration: InputDecoration(
                        labelText: "Categoría",
                        prefixIcon: const Icon(Icons.category,
                            color: Color(0xFFFF9800)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: categorias.map((String cat) {
                        return DropdownMenuItem<String>(
                          value: cat,
                          child: Text(cat),
                        );
                      }).toList(),
                      onChanged: (String? nuevoValor) {
                        setState(() {
                          seleccionCategoria = nuevoValor;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Seleccione una categoría";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Campo Monto
                    TextFormField(
                      controller: montoController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: "Monto",
                        prefixIcon: const Icon(Icons.attach_money,
                            color: Color(0xFFFF9800)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "El monto es obligatorio";
                        }
                        if (double.tryParse(value.trim()) == null) {
                          return "Ingrese un valor numérico válido";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Campo Fecha
                    TextFormField(
                      controller: fechaController,
                      readOnly: true,
                      onTap: _seleccionarFecha,
                      decoration: InputDecoration(
                        labelText: "Fecha (YYYY-MM-DD)",
                        prefixIcon: const Icon(Icons.calendar_today,
                            color: Color(0xFFFF9800)),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.edit_calendar),
                          onPressed: _seleccionarFecha,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "La fecha es obligatoria";
                        }
                        final regex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
                        if (!regex.hasMatch(value.trim())) {
                          return "Formato inválido (debe ser YYYY-MM-DD)";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Botón Guardar
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF9800),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: _guardarEgreso,
                      icon: const Icon(Icons.save),
                      label: Text(
                        esEdicion ? "Actualizar Egreso" : "Guardar Egreso",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
