import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/ingreso_model/ingreso_model.dart';
import 'package:gfi_movil/data/repositories/ingreso_repository/ingreso_repository.dart';

class IngresoForm extends StatefulWidget {
  final Datum? ingreso;

  const IngresoForm({super.key, this.ingreso});

  @override
  State<IngresoForm> createState() => _IngresoFormState();
}

class _IngresoFormState extends State<IngresoForm> {
  final _formIngresos = GlobalKey<FormState>();
  final IngresoRepository repo = IngresoRepository();

  late TextEditingController fechaController;
  late TextEditingController descripcionController;
  late TextEditingController montoController;

  String? seleccionCategoria;
  bool _isLoading = false;

  final List<String> categorias = ['Salario', 'Freelance', 'Ventas', 'Otros'];

  @override
  void initState() {
    super.initState();
    fechaController = TextEditingController(text: widget.ingreso?.fecha ?? "");
    descripcionController =
        TextEditingController(text: widget.ingreso?.descripcion ?? "");
    montoController = TextEditingController(text: widget.ingreso?.monto.toString() ?? "");

    // Si viene una categoría y existe en la lista, preseleccionarla
    if (widget.ingreso != null && widget.ingreso!.categoria.isNotEmpty) {
      if (categorias.contains(widget.ingreso!.categoria)) {
        seleccionCategoria = widget.ingreso!.categoria;
      } else {
        // En caso de que venga con otra categoría la añadimos para evitar error en el Dropdown
        categorias.add(widget.ingreso!.categoria);
        seleccionCategoria = widget.ingreso!.categoria;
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

  Future<void> _guardarIngreso() async {
    if (!_formIngresos.currentState!.validate()) {
      return;
    }

    final Datum nuevoIngreso = Datum(
      idIngreso: widget.ingreso?.idIngreso,
      fecha: fechaController.text.trim(),
      categoria: seleccionCategoria ?? "",
      descripcion: descripcionController.text.trim(),
      monto: double.tryParse(montoController.text.trim()) ?? 0,
    );

    setState(() {
      _isLoading = true;
    });

    try {
      final bool success = await repo.guardarDatos(context, nuevoIngreso);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      //print("Error al guardar ingreso: $e");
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
    final bool esEdicion = widget.ingreso != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? "Editar Ingreso" : "Nuevo Ingreso"),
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
                key: _formIngresos,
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
                      onPressed: _guardarIngreso,
                      icon: const Icon(Icons.save),
                      label: Text(
                        esEdicion ? "Actualizar Ingreso" : "Guardar Ingreso",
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
