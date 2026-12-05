import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gfi_movil/data/models/deuda_model/deuda_model.dart';
import 'package:gfi_movil/data/repositories/deuda_repository/deuda_repository.dart';

class DeudaForm extends StatefulWidget {
  final Datum? deuda;

  const DeudaForm({super.key, this.deuda});

  @override
  State<DeudaForm> createState() => _DeudaFormState();
}

class _DeudaFormState extends State<DeudaForm> {
  final _formDeudas = GlobalKey<FormState>();
  final DeudaRepository deudaRepo = DeudaRepository();

  late TextEditingController nombreController;
  late TextEditingController montoTotalController;
  late TextEditingController saldoController;
  late TextEditingController tasaController;
  late TextEditingController pagoMensualController;
  late TextEditingController fechaController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Si llega una deuda es edición: los campos se llenan con sus datos
    nombreController = TextEditingController(text: widget.deuda?.nombreDeuda ?? "");
    montoTotalController = TextEditingController(text: widget.deuda?.montoTotal.toString() ?? "");
    saldoController = TextEditingController(text: widget.deuda?.saldoPendiente.toString() ?? "");
    tasaController = TextEditingController(text: widget.deuda?.tasaInteresAnual.toString() ?? "");
    pagoMensualController = TextEditingController(text: widget.deuda?.pagoMensual.toString() ?? "");
    fechaController = TextEditingController(text: widget.deuda?.fechaProximoPago ?? "");
  }

  @override
  void dispose() {
    nombreController.dispose();
    montoTotalController.dispose();
    saldoController.dispose();
    tasaController.dispose();
    pagoMensualController.dispose();
    fechaController.dispose();
    super.dispose();
  }

  // Abre el calendario y guarda la fecha con formato AAAA-MM-DD
  Future<void> _seleccionarFecha() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(fechaController.text) ?? DateTime.now(),
      firstDate: DateTime(2000),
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

  Future<void> _guardarDeuda() async {
    if (!_formDeudas.currentState!.validate()) {
      return;
    }

    final saldo = double.parse(saldoController.text.trim());
    final pagoMensual = double.parse(pagoMensualController.text.trim());

    // Crear el objeto con los datos capturados.
    // Los meses restantes se calculan: saldo / pago mensual (redondeado hacia arriba)
    Datum deuda = Datum(
      idDeuda: widget.deuda?.idDeuda,
      nombreDeuda: nombreController.text.trim(),
      montoTotal: double.parse(montoTotalController.text.trim()),
      saldoPendiente: saldo,
      tasaInteresAnual: double.parse(tasaController.text.trim()),
      pagoMensual: pagoMensual,
      mesesRestantes: pagoMensual > 0 ? (saldo / pagoMensual).ceil() : 0,
      fechaProximoPago: fechaController.text.trim(),
    );

    setState(() {
      _isLoading = true;
    });

    bool success = await deudaRepo.guardarDatos(context, deuda);

    if (!mounted) return;

    if (success) {
      // Regresar a DeudaScreen y enviar confirmación
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Validación de los campos numéricos (deben ser números mayores o iguales a 0)
  String? _validarNumero(String? value, String campo) {
    if (value == null || value.trim().isEmpty) {
      return "$campo es obligatorio";
    }
    final numero = double.tryParse(value.trim());
    if (numero == null || numero < 0) {
      return "$campo debe ser un número mayor o igual a 0";
    }
    return null;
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
    final bool esEdicion = widget.deuda != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? "Editar deuda" : "Nueva deuda"),
        backgroundColor: const Color(0xFFFF9800),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formDeudas,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextFormField(
                controller: nombreController,
                decoration: _decoracion("Nombre de la deuda", Icons.badge),
                validator: (value) => value == null || value.trim().isEmpty ? "El nombre es obligatorio" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: montoTotalController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoracion("Monto total", Icons.attach_money),
                validator: (value) => _validarNumero(value, "El monto total"),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: saldoController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoracion("Saldo pendiente", Icons.account_balance_wallet),
                validator: (value) {
                  final error = _validarNumero(value, "El saldo");
                  if (error != null) return error;
                  // El saldo no puede ser mayor que lo que se debía en total
                  final total = double.tryParse(montoTotalController.text.trim()) ?? 0;
                  if (double.parse(value!.trim()) > total) {
                    return "El saldo no puede ser mayor al monto total";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: tasaController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoracion("Tasa de interés anual (%)", Icons.percent),
                validator: (value) => _validarNumero(value, "La tasa"),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: pagoMensualController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decoracion("Pago mensual", Icons.payments),
                validator: (value) => _validarNumero(value, "El pago mensual"),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: fechaController,
                readOnly: true,
                onTap: _seleccionarFecha,
                decoration: _decoracion("Fecha del próximo pago", Icons.calendar_today),
                validator: (value) => value == null || value.isEmpty ? "Seleccione la fecha" : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _guardarDeuda,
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
